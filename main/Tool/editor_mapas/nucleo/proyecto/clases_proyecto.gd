class_name ClasesProyecto
extends RefCounted
## La cadena de `extends` de los .gd del proyecto (por ruta o por class_name), con caché por fecha.
## Sirve para saber si la raíz de una escena es un mapa (RpgMap o algo que lo extiende) y si un
## nodo con script propio es un ObjectEvent. Lee el texto de los .gd; no los carga.

## Clases del motor que el editor reconoce, de la más concreta a la más general.
const DEL_MOTOR: Array[StringName] = [&"PlayerAvatar", &"ObjectEvent", &"RpgWarp", &"RpgCoordEvent",
	&"RpgBgEvent", &"RpgHealLocation", &"RpgMap"]
## Carpeta de los scripts del motor (addons/nova_rpg/<clase en snake_case>.gd).
const CARPETA_MOTOR := "res://addons/nova_rpg/"
const _MAX_CADENA := 64

## El proyecto dueño (referencia débil por dentro: ProyectoMapas.clases apunta aquí y un ciclo de
## RefCounted no se liberaría nunca).
var proyecto: ProyectoMapas:
	get:
		return _proyecto.get_ref() as ProyectoMapas if _proyecto != null else null
	set(valor):
		_proyecto = weakref(valor) if valor != null else null

var _proyecto: WeakRef = null
var _info: Dictionary = {}           # ruta_res → {"fecha": int, "clase": StringName, "extends": String}
var _por_nombre: Dictionary = {}     # class_name → ruta_res
var _indexado: bool = false


func _init(proyecto: ProyectoMapas) -> void:
	self.proyecto = proyecto


## El class_name del archivo o &"".
func class_name_de(ruta_script: String) -> StringName:
	return _datos(ruta_script).get("clase", &"")


## ruta_res del script del que extiende, o "" si extiende una clase nativa (o no se encuentra).
func padre_de(ruta_script: String) -> String:
	var ext: String = _datos(ruta_script).get("extends", "")
	if ext.is_empty():
		return ""
	if ext.begins_with("\""):
		return _resolver_ruta(ext.substr(1, ext.length() - 2), ruta_script)
	var nombre := ext.get_slice(".", 0)   # «extends Clase.Interna» → el archivo de Clase
	return _ruta_de_clase(StringName(nombre))


## La primera de DEL_MOTOR en la cadena de extends (también por la ruta de addons/nova_rpg/…), o &"".
func clase_motor(ruta_script: String) -> StringName:
	var ruta := ruta_script
	for _i in _MAX_CADENA:
		if ruta.is_empty():
			return &""
		var motor := _clase_motor_de_archivo(ruta)
		if motor != &"":
			return motor
		var padre := padre_de(ruta)
		if padre.is_empty():
			# Extiende algo que no está en el proyecto: puede ser una clase del motor por nombre
			# (si el proyecto no tiene addons/nova_rpg) o una nativa.
			var ext: String = _datos(ruta).get("extends", "")
			if not ext.begins_with("\"") and StringName(ext) in DEL_MOTOR:
				return StringName(ext)
			return &""
		ruta = padre
	return &""


## true si el script es esa clase o la extiende (por class_name, por ruta o, al final de la
## cadena, por la jerarquía de clases nativas: extiende(x, &"Node2D")).
func extiende(ruta_script: String, clase: StringName) -> bool:
	var ruta := ruta_script
	for _i in _MAX_CADENA:
		if ruta.is_empty():
			return false
		if class_name_de(ruta) == clase or _clase_motor_de_archivo(ruta) == clase:
			return true
		var padre := padre_de(ruta)
		if padre.is_empty():
			var ext: String = _datos(ruta).get("extends", "")
			if ext.is_empty():
				# Sin extends, un script es RefCounted (si existe).
				return FileAccess.file_exists(_abs(ruta)) and ClassDB.is_parent_class(&"RefCounted", clase)
			if ext.begins_with("\""):
				return false
			if StringName(ext) == clase:
				return true
			if ClassDB.class_exists(ext):
				return ClassDB.is_parent_class(ext, clase)
			return false
		ruta = padre
	return false


func vaciar_cache() -> void:
	_info.clear()
	_por_nombre.clear()
	_indexado = false


# --- Privado --------------------------------------------------------------------------------

func _abs(ruta_res: String) -> String:
	var p := proyecto
	return p.a_abs(ruta_res) if p != null else ProjectSettings.globalize_path(ruta_res)


func _clase_motor_de_archivo(ruta_res: String) -> StringName:
	var cn := class_name_de(ruta_res)
	if cn in DEL_MOTOR:
		return cn
	if ruta_res.begins_with(CARPETA_MOTOR):
		var base := ruta_res.get_file().get_basename()
		for c in DEL_MOTOR:
			if String(c).to_snake_case() == base:
				return c
	return &""


## {"fecha", "clase", "extends"} del .gd (con caché por fecha). extends: «"ruta"» con comillas,
## un nombre de clase o «».
func _datos(ruta_res: String) -> Dictionary:
	if ruta_res.is_empty():
		return {}
	var ruta_abs := _abs(ruta_res)
	if not FileAccess.file_exists(ruta_abs):
		_info.erase(ruta_res)
		return {}
	var fecha := FileAccess.get_modified_time(ruta_abs)
	var guardado: Dictionary = _info.get(ruta_res, {})
	if not guardado.is_empty() and guardado["fecha"] == fecha:
		return guardado
	var datos := _analizar(FileAccess.get_file_as_string(ruta_abs))
	datos["fecha"] = fecha
	if not guardado.is_empty() and guardado["clase"] != datos["clase"]:
		_por_nombre.erase(guardado["clase"])
	if datos["clase"] != &"":
		_por_nombre[datos["clase"]] = ruta_res
	_info[ruta_res] = datos
	return datos


## class_name y extends del nivel superior del archivo (sin sangría; ignora clases internas,
## comentarios y anotaciones como @tool).
static func _analizar(texto: String) -> Dictionary:
	var clase := &""
	var ext := ""
	for linea in texto.split("\n"):
		if linea.is_empty() or linea[0] == "\t" or linea[0] == " " or linea[0] == "#":
			continue
		var l := linea.strip_edges()
		var com := l.find("#")
		if com >= 0 and not "\"" in l.left(com):
			l = l.left(com).strip_edges()
		while l.begins_with("@"):
			# «@tool», «@icon("...")» y similares delante en la misma línea
			var fin := l.find(" ")
			if l.begins_with("@icon("):
				fin = l.find(")") + 1
			if fin <= 0:
				l = ""
				break
			l = l.substr(fin).strip_edges()
		if l.begins_with("class_name "):
			var resto := l.substr(11).strip_edges()
			var esp := resto.find(" ")
			clase = StringName(resto if esp < 0 else resto.left(esp))
			if esp >= 0:
				resto = resto.substr(esp).strip_edges()
				if resto.begins_with("extends "):
					ext = _limpiar_extends(resto.substr(8))
		elif l.begins_with("extends "):
			ext = _limpiar_extends(l.substr(8))
		elif l.begins_with("func ") or l.begins_with("var ") or l.begins_with("class "):
			break
		if clase != &"" and not ext.is_empty():
			break
	return {"clase": clase, "extends": ext}


static func _limpiar_extends(resto: String) -> String:
	var r := resto.strip_edges()
	if r.begins_with("\"") or r.begins_with("'"):
		var q := r[0]
		var fin := r.find(q, 1)
		return "\"" + (r.substr(1, fin - 1) if fin > 0 else r.substr(1)) + "\""
	var fin := 0
	while fin < r.length() and (r[fin] == "_" or r[fin] == "." or r[fin].is_valid_identifier() \
			or r[fin].is_valid_int()):
		fin += 1
	return r.left(fin)


func _resolver_ruta(ruta: String, desde: String) -> String:
	if ruta.begins_with("res://"):
		return ruta.simplify_path()
	if ruta.begins_with("uid://"):
		return ""
	return desde.get_base_dir().path_join(ruta).simplify_path()


func _ruta_de_clase(nombre: StringName) -> String:
	if _por_nombre.has(nombre) and _datos(_por_nombre[nombre]).get("clase", &"") == nombre:
		return _por_nombre[nombre]
	if not _indexado:
		_indexar()
		if _por_nombre.has(nombre):
			return _por_nombre[nombre]
	if nombre in DEL_MOTOR:
		var ruta := CARPETA_MOTOR + String(nombre).to_snake_case() + ".gd"
		if FileAccess.file_exists(_abs(ruta)):
			return ruta
	return ""


## Recorre todos los .gd del proyecto (también addons/) para saber qué class_name hay en cada uno.
func _indexar() -> void:
	_indexado = true
	var p := proyecto
	if p == null:
		return
	_recorrer(p.raiz_abs)


func _recorrer(carpeta_abs: String) -> void:
	var d := DirAccess.open(carpeta_abs)
	if d == null:
		return
	if FileAccess.file_exists(carpeta_abs.path_join(".gdignore")):
		return
	d.include_hidden = false
	for sub in d.get_directories():
		if sub.begins_with(".") or sub in ProyectoMapas.EXCLUIDAS and sub != "addons":
			continue
		_recorrer(carpeta_abs.path_join(sub))
	for f in d.get_files():
		if f.get_extension() == "gd":
			_datos(proyecto.a_res(carpeta_abs.path_join(f)))
