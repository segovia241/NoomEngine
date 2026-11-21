class_name CapaDoc
extends RefCounted
## Una TileMapLayer de la escena del mapa: su sección del .tscn y la capa viva donde se pinta.
## Se identifica por RUTA de nodo («Middle», «Border/Middle», «Permissions»), nunca por nombre.
## Contrato: main/Tool/editor_mapas/CONTRATOS.md, 3.2.
##
## Las celdas viven en la TileMapLayer (rápida, la que dibuja el lienzo). El texto solo se toca al
## guardar (MapaDoc.guardar), y solo si las celdas son distintas de las leídas: una capa que vuelve
## a su contenido (deshacer) conserva su texto original byte a byte.

const VACIA := Vector4i(-1, -1, -1, -1)
## Versión del formato de tile_map_data (TileMapLayer, Godot 4.3+).
const _FORMATO := 0
const _BYTES_CELDA := 12

var ruta: String = ""                 # «Middle», «Border/Top», «Permissions»
var nombre: String = ""
var seccion: TscnSeccion
var capa: TileMapLayer                # la viva: la dibuja el lienzo (sin árbol hasta que el lienzo la añade)
var tileset_ruta: String = ""         # ruta_res del TileSet (ext_resource de tile_set)
var tileset: LectorTileset            # o null si no se pudo leer (entonces error en el MapaDoc y la capa no se edita)
var es_permisos: bool = false
var es_borde: bool = false
var instanciada: bool = false         # viene de una escena instanciada: solo lectura

## Celdas tal como están en el archivo (al abrir o tras guardar) y su orden en tile_map_data.
## _orden también guarda el sitio de las que se borraron después: si vuelven (deshacer tras guardar),
## vuelven a su sitio y el texto queda como antes byte a byte.
var _leidas: Dictionary = {}          # {Vector2i: Vector4i}
var _orden: Array[Vector2i] = []


## Crea la capa a partir de su sección (sin tileset: lo pone MapaDoc). Público pero solo para MapaDoc.
static func desde_seccion(sec: TscnSeccion) -> CapaDoc:
	var c := CapaDoc.new()
	c.seccion = sec
	c.ruta = sec.ruta()
	c.nombre = sec.nombre()
	c.capa = TileMapLayer.new()
	c.capa.name = c.nombre
	var datos_leidos := datos_de_crudo(sec.crudo("tile_map_data"))
	var celdas := leer_datos(datos_leidos)
	for p: Vector2i in _orden_de(datos_leidos):
		if celdas.has(p) and not c._leidas.has(p):
			c._orden.append(p)
			c._leidas[p] = celdas[p]
	for p: Vector2i in c._orden:
		c.poner(p, c._leidas[p])
	return c


func _notification(what: int) -> void:
	# La TileMapLayer es un Node: si nadie la metió en un árbol, la libera la capa.
	if what == NOTIFICATION_PREDELETE and is_instance_valid(capa) and not capa.is_inside_tree():
		capa.free()


func celda(c: Vector2i) -> Vector4i:
	var src := capa.get_cell_source_id(c)
	if src < 0:
		return VACIA
	var a := capa.get_cell_atlas_coords(c)
	return Vector4i(src, a.x, a.y, capa.get_cell_alternative_tile(c))


func poner(c: Vector2i, v: Vector4i) -> void:
	if v.x < 0:
		capa.erase_cell(c)
	else:
		capa.set_cell(c, v.x, Vector2i(v.y, v.z), v.w)


func usadas() -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	r.assign(capa.get_used_cells())
	return r


func rect_usado() -> Rect2i:
	return capa.get_used_rect()


func cambiada() -> bool:
	var usadas_ahora := capa.get_used_cells()
	if usadas_ahora.size() != _leidas.size():
		return true
	for p: Vector2i in usadas_ahora:
		if not _leidas.has(p) or _leidas[p] != celda(p):
			return true
	return false


## tile_map_data de lo actual. Conserva el orden del archivo (las celdas que siguen, en su sitio;
## las nuevas, al final por filas) para que el cambio en el texto sea el mínimo.
func datos() -> PackedByteArray:
	var orden: Array[Vector2i] = []
	var puestas: Dictionary = {}
	for p: Vector2i in _orden:
		if capa.get_cell_source_id(p) >= 0:
			orden.append(p)
			puestas[p] = true
	var nuevas: Array[Vector2i] = []
	for p: Vector2i in capa.get_used_cells():
		if not puestas.has(p):
			nuevas.append(p)
	nuevas.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	orden.append_array(nuevas)
	var out := PackedByteArray()
	out.resize(2 + orden.size() * _BYTES_CELDA)
	out.encode_u16(0, _FORMATO)
	var i := 2
	for p: Vector2i in orden:
		var v := celda(p)
		out.encode_s16(i, p.x)
		out.encode_s16(i + 2, p.y)
		out.encode_u16(i + 4, v.x)
		out.encode_u16(i + 6, v.y)
		out.encode_u16(i + 8, v.z)
		out.encode_u16(i + 10, v.w)
		i += _BYTES_CELDA
	return out


## {Vector2i: Vector4i} de un tile_map_data (formato 0 de Godot: u16 versión y, por celda,
## x, y (s16), fuente, atlas x, atlas y, alternativa (u16)). Las celdas borradas (fuente -1) no salen.
static func leer_datos(datos_leidos: PackedByteArray) -> Dictionary:
	var r: Dictionary = {}
	if datos_leidos.size() < 2:
		return r
	var i := 2
	while i + _BYTES_CELDA <= datos_leidos.size():
		var src := datos_leidos.decode_s16(i + 4)
		if src >= 0:
			r[Vector2i(datos_leidos.decode_s16(i), datos_leidos.decode_s16(i + 2))] = Vector4i(
				src, datos_leidos.decode_u16(i + 6), datos_leidos.decode_u16(i + 8), datos_leidos.decode_u16(i + 10))
		i += _BYTES_CELDA
	return r


## Texto de tile_map_data → bytes. Lo escribe MapaDoc.guardar con texto_datos (base64, como Godot).
static func datos_de_crudo(crudo: String) -> PackedByteArray:
	var t := crudo.strip_edges()
	if t.is_empty():
		return PackedByteArray()
	if t.begins_with("PackedByteArray(\"") and t.ends_with("\")"):
		return Marshalls.base64_to_raw(t.substr(17, t.length() - 19))
	var v: Variant = TscnValor.leer(t)    # PackedByteArray(0, 0, ...) en números
	return v if v is PackedByteArray else PackedByteArray()


static func texto_datos(bytes: PackedByteArray) -> String:
	return "PackedByteArray(\"%s\")" % Marshalls.raw_to_base64(bytes)


## Tras guardar: lo actual pasa a ser «lo leído». Lo llama MapaDoc.guardar. El orden conserva el
## sitio de las celdas borradas y añade al final las nuevas (en el orden en que se escribieron).
func marcar_guardada() -> void:
	var bytes := datos()
	var vistas: Dictionary = {}
	for p: Vector2i in _orden:
		vistas[p] = true
	for p: Vector2i in _orden_de(bytes):
		if not vistas.has(p):
			_orden.append(p)
			vistas[p] = true
	_leidas = leer_datos(bytes)


static func _orden_de(datos_leidos: PackedByteArray) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	var i := 2
	while i + _BYTES_CELDA <= datos_leidos.size():
		if datos_leidos.decode_s16(i + 4) >= 0:
			r.append(Vector2i(datos_leidos.decode_s16(i), datos_leidos.decode_s16(i + 2)))
		i += _BYTES_CELDA
	return r
