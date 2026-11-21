class_name ProyectoMapas
extends RefCounted
## El proyecto abierto en el editor de mapas: rutas (res:// del proyecto ↔ disco), lista de mapas
## (cada .tscn cuya raíz tenga un script que sea RpgMap o lo extienda), el índice de grupos y
## secciones (data/mapas/indice.json), listas para los desplegables y la migración de los
## map_entity / layout_entity antiguos. No usa NovaProject ni el árbol: trabaja con rutas.

signal mapas_cambiados                 # tras descubrir(), crear, duplicar, borrar o mover de grupo
signal indice_cambiado

## Carpetas que no se recorren al descubrir.
const EXCLUIDAS: PackedStringArray = [".godot", "addons", ".sandbox", ".git", ".import"]
const RUTA_INDICE := "res://data/mapas/indice.json"
const _Lectura := preload("res://main/Tool/editor_mapas/nucleo/proyecto/lectura_rapida.gd")

var raiz_abs: String = ""              # carpeta del proyecto (la de project.godot)
var error: String = ""
var indice: IndiceMapas
var clases: ClasesProyecto
var mapas: Array[EntradaMapa] = []     # tras descubrir()

var _raices: Dictionary = {}           # ruta_res → {"fecha": int, "raiz": Dictionary} (leer_raiz)
var _texturas: Dictionary = {}         # ruta_res → {"fecha": int, "textura": Texture2D}
var _por_ruta: Dictionary = {}         # ruta_res → EntradaMapa


## Lee el índice y descubre; nunca null (si falla, error relleno).
static func abrir(raiz_abs: String) -> ProyectoMapas:
	var p := ProyectoMapas.new()
	var raiz := raiz_abs.replace("\\", "/").simplify_path()
	if raiz.length() > 1 and raiz.ends_with("/"):
		raiz = raiz.left(-1)
	p.raiz_abs = raiz
	p.clases = ClasesProyecto.new(p)
	p.indice = IndiceMapas.leer(p.a_abs(RUTA_INDICE))
	p.indice.cambiado.connect(p._al_cambiar_indice)
	if not DirAccess.dir_exists_absolute(raiz):
		p.error = "No existe la carpeta del proyecto: %s" % raiz
		return p
	if not FileAccess.file_exists(raiz.path_join("project.godot")):
		p.error = "No hay project.godot en %s" % raiz
		return p
	p.descubrir()
	if not p.indice.error.is_empty():
		p.error = p.indice.error
	return p


# --- Rutas ----------------------------------------------------------------------------------

func a_abs(ruta_res: String) -> String:
	if ruta_res.begins_with("res://"):
		return raiz_abs.path_join(ruta_res.substr(6)).simplify_path()
	return ruta_res


## «» si está fuera del proyecto.
func a_res(ruta_abs: String) -> String:
	var r := ruta_abs.replace("\\", "/").simplify_path()
	if r == raiz_abs:
		return "res://"
	if r.begins_with(raiz_abs + "/"):
		return "res://" + r.substr(raiz_abs.length() + 1)
	return ""


func existe(ruta_res: String) -> bool:
	var r := a_abs(ruta_res)
	return FileAccess.file_exists(r) or DirAccess.dir_exists_absolute(r)


## «» si no existe.
func leer_texto(ruta_res: String) -> String:
	var r := a_abs(ruta_res)
	if not FileAccess.file_exists(r):
		return ""
	return FileAccess.get_file_as_string(r)


## Image.load_from_file, con caché por fecha; null si no hay.
func textura(ruta_res: String) -> Texture2D:
	var r := a_abs(ruta_res)
	if not FileAccess.file_exists(r):
		_texturas.erase(ruta_res)
		return null
	var fecha := FileAccess.get_modified_time(r)
	var g: Dictionary = _texturas.get(ruta_res, {})
	if not g.is_empty() and g["fecha"] == fecha:
		return g["textura"]
	var img := Image.load_from_file(r)
	if img == null or img.is_empty():
		_texturas.erase(ruta_res)
		return null
	var tex := ImageTexture.create_from_image(img)
	_texturas[ruta_res] = {"fecha": fecha, "textura": tex}
	return tex


## = LectorTileset.leer(ruta_res, self) (con caché por ruta y fecha).
func tileset(ruta_res: String) -> LectorTileset:
	return LectorTileset.leer(ruta_res, self)


# --- Mapas ----------------------------------------------------------------------------------

## Recorre el proyecto y toma cada .tscn cuya raíz tenga un script que sea RpgMap o lo extienda
## (cadena de extends con ClasesProyecto). Rápido: solo la raíz de cada escena, caché por fecha.
## Las escenas heredadas (raíz con instance=) son mapas si su escena base lo es.
func descubrir() -> void:
	var escenas := PackedStringArray()
	_recorrer(raiz_abs, escenas)
	escenas.sort()
	var vistas := {}
	for ruta in escenas:
		vistas[ruta] = true
	for ruta in _raices.keys():
		if not vistas.has(ruta):
			_raices.erase(ruta)
	var nuevas: Array[EntradaMapa] = []
	var por_ruta := {}
	for ruta in escenas:
		var info := _mapa_de_escena(ruta, 0)
		if info.is_empty():
			continue
		var e: EntradaMapa = _por_ruta.get(ruta, null)
		if e == null:
			e = EntradaMapa.new()
		e.ruta_res = ruta
		e.archivo = ruta.get_file().get_basename()
		e.nombre = info["nombre"]
		e.script_raiz = info["script"]
		e.clase_raiz = clases.class_name_de(e.script_raiz)
		e.fecha_mod = info["fecha"]
		e.grupo = indice.grupo_de(ruta)
		e.seccion = indice.seccion_de(ruta)
		nuevas.append(e)
		por_ruta[ruta] = e
	mapas = nuevas
	_por_ruta = por_ruta
	mapas_cambiados.emit()


## La entrada de ese mapa, o null.
func entrada(ruta_res: String) -> EntradaMapa:
	return _por_ruta.get(ruta_res, null)


func es_mapa(ruta_res: String) -> bool:
	if _por_ruta.has(ruta_res):
		return true
	return ruta_res.get_extension() == "tscn" and not _mapa_de_escena(ruta_res, 0).is_empty()


# --- Listas para desplegables ---------------------------------------------------------------

## ruta_res de los .tres con [gd_resource type="TileSet"].
func tilesets() -> PackedStringArray:
	return _filtrar(_archivos("tres", ""), func(r: String) -> bool:
		return _Lectura.atributos(_Lectura.primera_linea(a_abs(r))).get("type", "") == "TileSet")


## ruta_res de los .pks.
func scripts_pks() -> PackedStringArray:
	return _archivos("pks", "")


## .tres de EncounterTable (data/encounters/).
func tablas_encuentros() -> PackedStringArray:
	return _de_clase(_archivos("tres", "res://data/encounters"), "EncounterTable")


## location_name de data/locations/*.tres.
func secciones_disponibles() -> PackedStringArray:
	var res := PackedStringArray()
	for r in _archivos("tres", "res://data/locations"):
		var props: Dictionary = _Lectura.leer_recurso(a_abs(r)).get("resource", {})
		var nombre := _Lectura.sin_comillas(props.get("location_name", ""))
		if not nombre.is_empty() and not res.has(nombre):
			res.append(nombre)
	return res


## .tres de RpgMusicTrack (data/music/).
func pistas_musica() -> PackedStringArray:
	return _de_clase(_archivos("tres", "res://data/music"), "RpgMusicTrack")


## .tres de RpgObjectGraphics (data/characters/).
func graficos_personajes() -> PackedStringArray:
	return _de_clase(_archivos("tres", "res://data/characters"), "RpgObjectGraphics")


# --- Migración ------------------------------------------------------------------------------

## Migración (una vez): lee data/maps/*.tres (map_entity: map_name, group, location, layout) y
## data/layouts/*.tres (layout_entity: scene_path) y propone grupo y sección en el índice para
## los mapas que aún no están. No borra nada. Devuelve cuántos mapas colocó. Si coloca alguno,
## guarda el índice.
##
## Cada map_entity se asocia a su escena por layout.scene_path; si no tiene layout (o su escena
## no es un mapa), por el nombre: map_name igual al archivo de la escena o al nodo raíz.
func migrar_entidades_antiguas() -> int:
	if mapas.is_empty():
		descubrir()
	var colocados := 0
	var vistos := {}
	for ruta_tres in _archivos_en("res://data/maps", "tres"):
		var rec := _Lectura.leer_recurso(a_abs(ruta_tres))
		if not _es_entidad(rec, "map_entity"):
			continue
		var props: Dictionary = rec["resource"]
		var map_name := _Lectura.sin_comillas(props.get("map_name", ""))
		var grupo := _texto_de_ref(rec, ruta_tres, props.get("group", ""), "group_name")
		var seccion := _texto_de_ref(rec, ruta_tres, props.get("location", ""), "location_name")
		var escena := _texto_de_ref(rec, ruta_tres, props.get("layout", ""), "scene_path")
		var destino := ""
		if not escena.is_empty() and es_mapa(escena):
			destino = escena
		else:
			destino = _mapa_por_nombre(map_name)
		if destino.is_empty() or vistos.has(destino):
			continue
		vistos[destino] = true
		if not indice.grupo_de(destino).is_empty():
			continue   # ya está en el índice: no se toca
		var colocado := false
		if not grupo.is_empty():
			indice.poner_en_grupo(destino, grupo)
			colocado = true
		if not seccion.is_empty() and indice.seccion_de(destino).is_empty():
			indice.poner_seccion(destino, seccion)
			colocado = true
		if colocado:
			colocados += 1
	if colocados > 0 and indice.guardar() != OK:
		error = indice.error
	return colocados


# --- Privado --------------------------------------------------------------------------------

func _al_cambiar_indice() -> void:
	for e in mapas:
		e.grupo = indice.grupo_de(e.ruta_res)
		e.seccion = indice.seccion_de(e.ruta_res)
	indice_cambiado.emit()


func _recorrer(carpeta_abs: String, salida: PackedStringArray, extension: String = "tscn") -> void:
	var d := DirAccess.open(carpeta_abs)
	if d == null:
		return
	if FileAccess.file_exists(carpeta_abs.path_join(".gdignore")):
		return
	d.include_hidden = false
	for sub in d.get_directories():
		if sub.begins_with(".") or sub in EXCLUIDAS:
			continue
		_recorrer(carpeta_abs.path_join(sub), salida, extension)
	for f in d.get_files():
		if f.get_extension().to_lower() == extension:
			salida.append(a_res(carpeta_abs.path_join(f)))


## {"nombre", "script", "fecha"} si la escena es un mapa; {} si no.
func _mapa_de_escena(ruta_res: String, profundidad: int) -> Dictionary:
	if profundidad > 16:
		return {}
	var raiz := _raiz(ruta_res)
	if raiz.is_empty():
		return {}
	var script: String = raiz.get("script", "")
	if script.is_empty() and not str(raiz.get("instancia", "")).is_empty():
		var base := _mapa_de_escena(raiz["instancia"], profundidad + 1)
		if base.is_empty():
			return {}
		script = base["script"]
	if script.is_empty() or not clases.extiende(script, &"RpgMap"):
		return {}
	return {"nombre": raiz.get("nombre", ""), "script": script, "fecha": raiz.get("fecha", 0)}


func _raiz(ruta_res: String) -> Dictionary:
	var r := a_abs(ruta_res)
	if not FileAccess.file_exists(r):
		_raices.erase(ruta_res)
		return {}
	var fecha := FileAccess.get_modified_time(r)
	var g: Dictionary = _raices.get(ruta_res, {})
	if not g.is_empty() and g["fecha"] == fecha:
		return g["raiz"]
	var raiz := TscnDocumento.leer_raiz(r)
	if not raiz.is_empty():
		raiz["fecha"] = fecha
	_raices[ruta_res] = {"fecha": fecha, "raiz": raiz}
	return raiz


## Archivos con esa extensión en todo el proyecto (sin las carpetas EXCLUIDAS) o bajo una carpeta.
func _archivos(extension: String, bajo: String) -> PackedStringArray:
	var res := PackedStringArray()
	_recorrer(raiz_abs if bajo.is_empty() else a_abs(bajo), res, extension)
	res.sort()
	return res


## Solo los de esa carpeta (sin subcarpetas).
func _archivos_en(carpeta_res: String, extension: String) -> PackedStringArray:
	var res := PackedStringArray()
	var c := a_abs(carpeta_res)
	if not DirAccess.dir_exists_absolute(c):
		return res
	for f in DirAccess.get_files_at(c):
		if f.get_extension().to_lower() == extension:
			res.append(carpeta_res.path_join(f))
	res.sort()
	return res


func _filtrar(lista: PackedStringArray, cond: Callable) -> PackedStringArray:
	var res := PackedStringArray()
	for r in lista:
		if cond.call(r):
			res.append(r)
	return res


func _de_clase(lista: PackedStringArray, clase: String) -> PackedStringArray:
	return _filtrar(lista, func(r: String) -> bool:
		var cab := _Lectura.atributos(_Lectura.primera_linea(a_abs(r)))
		return cab.get("script_class", "") == clase)


## ¿Es un .tres de ese recurso antiguo (por script_class o por el nombre del script)?
func _es_entidad(rec: Dictionary, clase: String) -> bool:
	if rec.is_empty():
		return false
	if rec["cabecera"].get("script_class", "") == clase:
		return true
	var ref := _Lectura.referencia(rec["resource"].get("script", ""))
	if ref.size() == 2 and ref[0] == "ExtResource":
		var ruta: String = rec["ext"].get(ref[1], {}).get("path", "")
		return ruta.get_file() == clase + ".gd"
	return false


## El texto de una propiedad de un recurso al que apunta `valor` (ExtResource a otro .tres o
## SubResource del mismo archivo). Si el recurso apuntado es un layout_entity sin esa propiedad, «».
func _texto_de_ref(rec: Dictionary, ruta_tres: String, valor: String, propiedad: String) -> String:
	var ref := _Lectura.referencia(valor)
	if ref.size() != 2:
		return ""
	var props: Dictionary = {}
	if ref[0] == "SubResource":
		props = rec["sub"].get(ref[1], {})
	else:
		var ruta: String = rec["ext"].get(ref[1], {}).get("path", "")
		if ruta.is_empty():
			return ""
		if not ruta.begins_with("res://"):
			ruta = ruta_tres.get_base_dir().path_join(ruta).simplify_path()
		props = _Lectura.leer_recurso(a_abs(ruta)).get("resource", {})
	return _Lectura.sin_comillas(props.get(propiedad, ""))


## El mapa cuyo archivo o nodo raíz se llama como map_name (sin distinguir mayúsculas ni
## «_»/espacios), o «».
func _mapa_por_nombre(map_name: String) -> String:
	var buscado := _normalizar(map_name)
	if buscado.is_empty():
		return ""
	for e in mapas:
		if _normalizar(e.archivo) == buscado or _normalizar(e.nombre) == buscado:
			return e.ruta_res
	return ""


static func _normalizar(t: String) -> String:
	return t.to_lower().replace("_", "").replace(" ", "").replace("-", "")
