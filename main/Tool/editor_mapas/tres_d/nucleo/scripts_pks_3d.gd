class_name ScriptsPks3D
extends RefCounted
## Los scripts .pks de los mapas 3D en el editor (docs/EDITOR_MAPAS_3D_TILES.md, «Scripts»): qué .pks hay
## en el proyecto, sus etiquetas (script <Nombre>), el del mapa (scripts/maps3d/<zona>.pks), crear una
## etiqueta nueva con un mensaje de ejemplo y comprobar que compila (PksCompiler, el mismo del juego).

const CARPETA := "scripts"
const CARPETA_MAPAS3D := "scripts/maps3d"

static var error := ""


## Los .pks del proyecto (res://), ordenados.
static func archivos(raiz_abs: String) -> PackedStringArray:
	var out := PackedStringArray()
	_buscar(raiz_abs, CARPETA, out)
	out.sort()
	return out


static func _buscar(raiz_abs: String, rel: String, out: PackedStringArray) -> void:
	var dir := raiz_abs.path_join(rel)
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".pks"):
			out.append("res://" + rel.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		_buscar(raiz_abs, rel.path_join(d), out)


## El .pks del mapa 3D `zona` (exista o no).
static func del_mapa(zona: String) -> String:
	return "res://%s/%s.pks" % [CARPETA_MAPAS3D, zona]


static func a_abs(raiz_abs: String, ruta: String) -> String:
	return raiz_abs.path_join(ruta.trim_prefix("res://"))


static func leer(raiz_abs: String, ruta: String) -> String:
	var r := a_abs(raiz_abs, ruta)
	return FileAccess.get_file_as_string(r) if FileAccess.file_exists(r) else ""


## Las etiquetas (los «script <Nombre>») de un .pks.
static func etiquetas(raiz_abs: String, ruta: String) -> PackedStringArray:
	return etiquetas_de(leer(raiz_abs, ruta))


static func etiquetas_de(texto: String) -> PackedStringArray:
	var out := PackedStringArray()
	var re := RegEx.create_from_string("(?m)^\\s*script(?:\\([a-z]+\\))?\\s+([A-Za-z_][A-Za-z0-9_]*)")
	for m in re.search_all(texto):
		out.append(m.get_string(1))
	return out


## ¿Compila? ("" si sí; si no, el error de PksCompiler).
static func comprobar(texto: String) -> String:
	var r := PksCompiler.compile(texto)
	return "" if bool(r.get("ok", false)) else String(r.get("error", "error"))


## Guarda el texto de un .pks (lo crea con su carpeta). Devuelve el error de compilación ("" si compila;
## se guarda igual, para no perder lo escrito).
static func guardar(raiz_abs: String, ruta: String, texto: String) -> String:
	var r := a_abs(raiz_abs, ruta)
	DirAccess.make_dir_recursive_absolute(r.get_base_dir())
	var f := FileAccess.open(r, FileAccess.WRITE)
	if f == null:
		error = "No se pudo escribir %s" % ruta
		return error
	f.store_string(texto)
	f.close()
	error = comprobar(texto)
	return error


## Añade al .pks una etiqueta nueva con un ejemplo según `tipo` («npc», «cartel», «casilla») y devuelve su
## nombre (libre, a partir de `base`).
static func nueva_etiqueta(raiz_abs: String, ruta: String, base: String, tipo := "npc") -> String:
	var texto := leer(raiz_abs, ruta)
	var ya := etiquetas_de(texto)
	var limpio := base.validate_node_name().replace(" ", "_")
	var nombre := limpio
	var i := 2
	while ya.has(nombre):
		nombre = "%s_%d" % [limpio, i]
		i += 1
	var cuerpo := ""
	match tipo:
		"cartel":
			cuerpo = '    msgbox("Lo que pone el cartel.", MSGBOX_SIGN)\n    end\n'
		"casilla":
			cuerpo = '    lock\n    msgbox("Algo pasa en esta casilla.")\n    release\n    end\n'
		_:
			cuerpo = '    msgbox("¡Hola, {PLAYER}!", MSGBOX_NPC)\n    end\n'
	if texto.is_empty():
		texto = "// Scripts del mapa 3D (docs/SCRIPTING.md). Cada NPC, cartel o casilla usa una etiqueta.\n"
	texto = texto.trim_suffix("\n") + "\n\nscript %s {\n%s}\n" % [nombre, cuerpo]
	guardar(raiz_abs, ruta, texto)
	return nombre
