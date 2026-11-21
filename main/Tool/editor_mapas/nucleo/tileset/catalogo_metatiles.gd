class_name CatalogoMetatiles
extends RefCounted
## Id de metatile ↔ celdas de un TileSet de metatiles (los de tools/emerald/convert_emerald_tileset.py).
##
## Cada metatile N tiene una imagen de abajo (fuente «bottom», o «anim_bottom» si está animada) y,
## si no está vacía, una de arriba («top» o «anim_top»). En las fuentes fijas está en la columna
## N % 8, fila N / 8; en las animadas, una fila por metatile. La custom data «metatile» manda
## (las animadas solo se saben por ella). Reparto en las capas del mapa, como DrawMetatile y
## cells_for_blocks del convertidor:
##   NORMAL  -> abajo en Middle, arriba en Top
##   COVERED -> abajo en Bottom, arriba en Middle
##   SPLIT   -> abajo en Bottom, arriba en Top
## Lo crea LectorTileset.catalogo(). Contrato: CONTRATOS.md, 4.2.

const NORMAL := 0
const COVERED := 1
const SPLIT := 2
const CAPAS: PackedStringArray = ["Bottom", "Middle", "Top"]
const PRIMARIOS := 0x200          # ids < 0x200: tileset primario
## Celda vacía (igual que CapaDoc.VACIA).
const VACIA := Vector4i(-1, -1, -1, -1)
## Metatiles por fila en las fuentes fijas (COLS del convertidor).
const COLUMNAS := 8

var lector: LectorTileset

var _abajo: Dictionary = {}       # id -> Vector4i
var _arriba: Dictionary = {}      # id -> Vector4i
var _inverso: Dictionary = {}     # Vector3i(fuente, x, y) -> [id, es_abajo]
var _ids: PackedInt32Array = PackedInt32Array()


static func crear(de: LectorTileset) -> CatalogoMetatiles:
	var c := CatalogoMetatiles.new()
	c.lector = de
	c._indexar()
	return c


func ids() -> PackedInt32Array:
	return _ids


func existe(id: int) -> bool:
	return _abajo.has(id) or _arriba.has(id)


func es_primario(id: int) -> bool:
	return id >= 0 and id < PRIMARIOS


## Celda de la imagen de abajo (VACIA si no hay).
func abajo(id: int) -> Vector4i:
	return _abajo.get(id, VACIA)


## Celda de la imagen de arriba (VACIA si el metatile no tiene).
func arriba(id: int) -> Vector4i:
	return _arriba.get(id, VACIA)


## NORMAL / COVERED / SPLIT (custom data «layer_type»).
func tipo_capa(id: int) -> int:
	var v: Variant = _dato(id, "layer_type")
	if v == null:
		v = _json_metatile(id).get("layer_type", NORMAL)
	return int(v) if v != null else NORMAL


## Custom data «behavior» del tile de abajo (RpgConst.MB_*); 0 si no hay.
func comportamiento(id: int) -> int:
	return _entero(id, "behavior", 0)


## Colisión sugerida (la más frecuente en los layouts de Esmeralda).
func colision(id: int) -> int:
	return _entero(id, "collision", 0)


## Elevación sugerida.
func elevacion(id: int) -> int:
	return _entero(id, "elevation", 0)


## Custom data «label» o, si no, la del tileset.json (metatiles o puertas); "" si no hay.
func etiqueta(id: int) -> String:
	var v: Variant = _dato(id, "label")
	if v is String and not (v as String).is_empty():
		return v
	var m := _json_metatile(id)
	if m.get("label", "") is String and not String(m.get("label", "")).is_empty():
		return m["label"]
	var puertas: Variant = lector.json.get("doors", {})
	if puertas is Dictionary and (puertas as Dictionary).has(str(id)):
		var p: Variant = puertas[str(id)]
		if p is Dictionary:
			return String(p.get("label", ""))
	return ""


## {"Bottom": Vector4i, "Middle": Vector4i, "Top": Vector4i} (VACIA en la que no se usa).
func celdas(id: int) -> Dictionary:
	var res := {"Bottom": VACIA, "Middle": VACIA, "Top": VACIA}
	if not existe(id):
		return res
	var capas := _capas_de(tipo_capa(id))
	res[capas[0]] = abajo(id)
	if _arriba.has(id):
		res[capas[1]] = arriba(id)
	return res


## Al revés: de las celdas de una casilla ({"Bottom": Vector4i, …}, faltan = VACIA) al id, o -1.
## Mira primero las celdas que son la imagen de abajo de un metatile y luego las de arriba.
func id_de(celdas_casilla: Dictionary) -> int:
	for buscar_abajo: bool in [true, false]:
		for capa: String in CAPAS:
			var celda: Vector4i = celdas_casilla.get(capa, VACIA)
			var info: Variant = _inverso.get(Vector3i(celda.x, celda.y, celda.z))
			if info != null and info[1] == buscar_abajo:
				return info[0]
	return -1


## Id del metatile al que pertenece una celda (de abajo o de arriba), o -1.
func id_de_celda(celda: Vector4i) -> int:
	if celda.x < 0:
		return -1
	var info: Variant = _inverso.get(Vector3i(celda.x, celda.y, celda.z))
	return info[0] if info != null else -1


# ---------------------------------------------------------------------------------------------

## [capa de la imagen de abajo, capa de la de arriba]
static func _capas_de(tipo: int) -> PackedStringArray:
	match tipo:
		COVERED:
			return PackedStringArray(["Bottom", "Middle"])
		SPLIT:
			return PackedStringArray(["Bottom", "Top"])
	return PackedStringArray(["Middle", "Top"])


func _indexar() -> void:
	var roles := _roles_fuentes()
	var hay_metatile := lector.tile_set.get_custom_data_layer_by_name("metatile") >= 0
	# Primero las fijas y luego las animadas: si un metatile estuviera en las dos, se queda la
	# animada (es la que pinta el convertidor).
	for animadas: bool in [false, true]:
		for fuente in lector.fuentes():
			if not roles.has(fuente) or roles[fuente]["animada"] != animadas:
				continue
			var es_abajo: bool = roles[fuente]["abajo"]
			for coords in lector.tiles(fuente):
				var celda := Vector4i(fuente, coords.x, coords.y, 0)
				var id := -1
				if hay_metatile:
					id = int(lector.custom_data(celda, "metatile"))
				# En las fijas, un 0 que no está en (0, 0) es «no lo escribe»: manda la posición.
				if not animadas and (id <= 0 or not hay_metatile):
					id = coords.y * COLUMNAS + coords.x
				if id < 0:
					continue
				var destino: Dictionary = _abajo if es_abajo else _arriba
				if destino.has(id):
					var viejo: Vector4i = destino[id]
					_inverso.erase(Vector3i(viejo.x, viejo.y, viejo.z))
				destino[id] = celda
				_inverso[Vector3i(celda.x, celda.y, celda.z)] = [id, es_abajo]
	var todos: Dictionary = {}
	for id: int in _abajo:
		todos[id] = true
	for id: int in _arriba:
		todos[id] = true
	_ids = PackedInt32Array(todos.keys())
	_ids.sort()


## {fuente: {"abajo": bool, "animada": bool}} según el nombre del PNG (o tileset.json «sources»).
func _roles_fuentes() -> Dictionary:
	var nombres: Dictionary = {}     # fuente -> nombre
	for fuente in lector.fuentes():
		nombres[fuente] = lector.nombre_fuente(fuente)
	var de_json: Variant = lector.json.get("sources", {})
	if de_json is Dictionary:
		for nombre: String in de_json:
			var f := int(de_json[nombre])
			if nombres.has(f):
				nombres[f] = nombre
	var roles: Dictionary = {}
	for fuente: int in nombres:
		var n: String = String(nombres[fuente]).to_lower()
		if n in ["bottom", "top", "anim_bottom", "anim_top"]:
			roles[fuente] = {"abajo": n.ends_with("bottom"), "animada": n.begins_with("anim")}
	return roles


## Custom data de la imagen de abajo (o la de arriba si no hay abajo); null si no la tiene.
func _dato(id: int, nombre: String) -> Variant:
	for celda: Vector4i in [abajo(id), arriba(id)]:
		if celda == VACIA:
			continue
		return lector.custom_data(celda, nombre)
	return null


func _entero(id: int, nombre: String, defecto: int) -> int:
	var v: Variant = _dato(id, nombre)
	if v == null:
		v = _json_metatile(id).get(nombre)
	return int(v) if v != null else defecto


func _json_metatile(id: int) -> Dictionary:
	var m: Variant = lector.json.get("metatiles", {})
	if m is Dictionary:
		var d: Variant = (m as Dictionary).get(str(id))
		if d is Dictionary:
			return d
	return {}
