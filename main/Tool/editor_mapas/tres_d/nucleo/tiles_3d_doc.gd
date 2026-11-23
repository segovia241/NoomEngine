class_name Tiles3DDoc
extends RefCounted
## Los tiles 3D de un mapa en el editor: el nodo «Tiles3D» de la escena (CapaTiles3D del addon
## nova_tiles3d), leído y escrito con TscnDocumento como RejillaTiles3D (el mismo código que el juego).
## Formato: docs/EDITOR_MAPAS_3D_TILES.md, «Mapa».

const NODO := CapaTiles3D.NODO
const SCRIPT := CapaTiles3D.SCRIPT
## El tileset de los mapas nuevos si el proyecto lo tiene (tools/rpg/build_tiles3d_basico.gd).
const TILESET_DEFECTO := "res://data/tiles3d/basico.json"


## Los tiles de la escena del documento (una rejilla vacía, con el tileset por defecto, si no hay nodo).
static func leer(doc: Mapa3DDoc) -> RejillaTiles3D:
	var s := doc.tscn.nodo(NODO)
	var datos := PackedInt32Array()
	var col := PackedInt32Array()
	var ruta := ""
	if s != null:
		var d: Variant = s.valor("celdas")
		if d is PackedInt32Array:
			datos = d
		var c: Variant = s.valor("colisiones")
		if c is PackedInt32Array:
			col = c
		var t: Variant = s.valor("tileset")
		if t is String:
			ruta = t
	var r := RejillaTiles3D.desde_datos(datos, col)
	if ruta.is_empty():
		ruta = tileset_por_defecto(doc.raiz_abs)
	if not ruta.is_empty():
		r.tileset = tileset(doc.raiz_abs, ruta)
	return r


## El tileset de los mapas nuevos: el Básico si está, si no el primero del proyecto ("" si no hay).
static func tileset_por_defecto(raiz_abs: String) -> String:
	var todos := Tileset3D.del_proyecto(raiz_abs)
	if todos.has(TILESET_DEFECTO):
		return TILESET_DEFECTO
	return todos[0] if not todos.is_empty() else ""


## Los tilesets abiertos (uno por ruta, para que el editor y la paleta compartan el mismo; se vuelve a
## leer si cambió el JSON).
static var _abiertos: Dictionary = {}


static func tileset(raiz_abs: String, ruta: String) -> Tileset3D:
	var abs_ruta := raiz_abs.path_join(ruta.trim_prefix("res://"))
	var fecha := FileAccess.get_modified_time(abs_ruta) if FileAccess.file_exists(abs_ruta) else 0
	var clave := abs_ruta
	var c: Array = _abiertos.get(clave, [])
	if not c.is_empty() and int(c[0]) == fecha:
		return c[1]
	var ts := Tileset3D.cargar(ruta, raiz_abs)
	_abiertos[clave] = [fecha, ts]
	return ts


static func olvidar_tilesets() -> void:
	_abiertos.clear()


## Escribe los tiles en la escena (sin casillas ni colisiones, quita el nodo).
static func escribir(doc: Mapa3DDoc, r: RejillaTiles3D) -> void:
	var s := doc.tscn.nodo(NODO)
	if r.vacia():
		if s != null:
			doc.tscn.quitar_nodo(NODO)
			doc.tscn.limpiar_huerfanos()
		return
	if s == null:
		var id := doc.tscn.anadir_ext("Script", SCRIPT)
		s = doc.tscn.anadir_nodo(NODO, "Node3D", ".", [])
		s.poner_crudo("script", 'ExtResource("%s")' % id)
	if r.tileset != null:
		s.poner("tileset", r.tileset.ruta)
	s.poner_crudo("celdas", TscnValor.escribir(r.datos()))
	var col := r.datos_colisiones()
	if col.is_empty():
		s.quitar("colisiones")
	else:
		s.poner_crudo("colisiones", TscnValor.escribir(col))
