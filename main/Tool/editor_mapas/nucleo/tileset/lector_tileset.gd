class_name LectorTileset
extends RefCounted
## Lee un TileSet (.tres) de un proyecto como texto y construye uno vivo para el lienzo.
##
## Sucesor de TileSetCache (main/Tool/layout/layout_board/tile_set_cache.gd): los `res://` del
## archivo son del proyecto, no de Nova, así que no se puede usar load(). Las texturas salen de
## ProyectoMapas.textura (Image.load_from_file) y todo lo demás del texto:
##   - todas las fuentes (`sources/<n> = SubResource(...)`) de tipo TileSetAtlasSource;
##   - sus propiedades (texture_region_size, margins, separation…) y las de cada tile
##     (`x:y/size_in_atlas`, `x:y/animation_columns`, `x:y/animation_frame_<n>/duration`,
##     `x:y/<alt>`, `x:y/<alt>/custom_data_<k>`, `x:y/<alt>/modulate`…);
##   - las propiedades del TileSet (tile_size, `custom_data_layer_<k>/name|type`, capas de
##     física, terrenos…).
## Cada clave se aplica con Object.set en el mismo orden que el archivo, que es lo que hace el
## cargador de recursos de Godot: así se entiende cualquier propiedad que entienda Godot.
##
## Los TileSet de pokeemerald (tools/emerald/convert_emerald_tileset.py) tienen 4 fuentes
## (bottom, top, anim_bottom, anim_top) y custom data behavior, metatile, layer_type, collision y
## elevation; con ellos, catalogo() da el CatalogoMetatiles. Contrato: CONTRATOS.md, 4.1.

## Caché por ruta absoluta: {ruta_abs: LectorTileset}.
static var _cache: Dictionary = {}

var ruta_res: String = ""
var error: String = ""
var fecha_mod: int = 0
var tile_set: TileSet                 # vivo, con sus texturas, para las TileMapLayer del lienzo
var tam_tile: Vector2i = Vector2i(16, 16)
var json: Dictionary = {}             # tileset.json del convertidor (junto a los PNG) si existe; si no, {}

var _ruta_abs: String = ""
## Archivos de los que depende (el .tres, las texturas y el tileset.json): {ruta_abs: fecha}.
var _fechas: Dictionary = {}
## {fuente: ruta_res de su textura} y {fuente: ruta_abs de su textura}
var _texturas_fuente: Dictionary = {}
var _texturas_abs: Dictionary = {}
var _catalogo: CatalogoMetatiles
var _catalogo_hecho: bool = false


## Con caché por ruta y fecha: dos llamadas sin cambios en disco devuelven el mismo objeto.
## Nunca devuelve null: si algo falla, el objeto lleva `error` relleno (y un TileSet vacío o con
## las fuentes que sí se pudieron leer).
static func leer(ruta_res: String, proyecto: ProyectoMapas) -> LectorTileset:
	if proyecto == null:
		push_error("LectorTileset.leer sin proyecto: " + ruta_res)
		var nulo := LectorTileset.new()
		nulo.ruta_res = ruta_res
		nulo.tile_set = TileSet.new()
		nulo.error = "No hay proyecto abierto para leer el tileset %s." % ruta_res
		return nulo
	var ruta_abs := proyecto.a_abs(ruta_res)
	if _cache.has(ruta_abs):
		var previo: LectorTileset = _cache[ruta_abs]
		if not previo.cambio_en_disco():
			return previo
		previo._soltar_catalogo()
		_cache.erase(ruta_abs)
	var lector := LectorTileset.new()
	lector.ruta_res = ruta_res
	lector._ruta_abs = ruta_abs
	lector._cargar(proyecto)
	# Lo que no existe no se guarda: si aparece después, se lee entonces.
	if lector.fecha_mod != 0:
		_cache[ruta_abs] = lector
	return lector


## Olvida todo lo leído (y suelta los catálogos: catálogo y lector se apuntan uno al otro).
static func vaciar_cache() -> void:
	for lector: LectorTileset in _cache.values():
		lector._soltar_catalogo()
	_cache.clear()


## true si el .tres, alguna de sus texturas o el tileset.json cambiaron (o aparecieron, o se
## borraron) desde que se leyó.
func cambio_en_disco() -> bool:
	if not FileAccess.file_exists(_ruta_abs):
		return fecha_mod != 0
	if FileAccess.get_modified_time(_ruta_abs) != fecha_mod:
		return true
	for ruta: String in _fechas:
		var antes: int = _fechas[ruta]
		var ahora := FileAccess.get_modified_time(ruta) if FileAccess.file_exists(ruta) else 0
		if ahora != antes:
			return true
	return false


# ---------------------------------------------------------------------------------------------
# Consultas
# ---------------------------------------------------------------------------------------------

## Ids de fuente, ordenados.
func fuentes() -> PackedInt32Array:
	var ids := PackedInt32Array()
	for i in tile_set.get_source_count():
		ids.append(tile_set.get_source_id(i))
	ids.sort()
	return ids


## «bottom», «top», «anim_bottom»… (nombre del PNG sin extensión); "" si no hay esa fuente.
func nombre_fuente(fuente: int) -> String:
	var ruta: String = _texturas_fuente.get(fuente, "")
	return ruta.get_file().get_basename()


func textura(fuente: int) -> Texture2D:
	var atlas := _atlas(fuente)
	return atlas.texture if atlas != null else null


## Coordenadas de atlas de los tiles que existen (en el orden del TileSet).
func tiles(fuente: int) -> Array[Vector2i]:
	var lista: Array[Vector2i] = []
	var atlas := _atlas(fuente)
	if atlas == null:
		return lista
	for i in atlas.get_tiles_count():
		lista.append(atlas.get_tile_id(i))
	return lista


## Rectángulo del tile (primer fotograma) en píxeles de la textura; Rect2i() si no existe.
func region(fuente: int, atlas_coords: Vector2i) -> Rect2i:
	var atlas := _atlas(fuente)
	if atlas == null or not atlas.has_tile(atlas_coords):
		return Rect2i()
	return atlas.get_tile_texture_region(atlas_coords, 0)


## Nombres de las capas de custom data, en orden de índice.
func capas_custom_data() -> PackedStringArray:
	var nombres := PackedStringArray()
	for i in tile_set.get_custom_data_layers_count():
		nombres.append(tile_set.get_custom_data_layer_name(i))
	return nombres


## Valor de la custom data `nombre` del tile de la celda (fuente, atlas.x, atlas.y, alternativa);
## null si no hay esa capa, esa fuente o ese tile. Un tile que existe y no la escribe da el valor
## por defecto (0 en las de tipo int), igual que en el juego.
func custom_data(celda: Vector4i, nombre: String) -> Variant:
	var capa := tile_set.get_custom_data_layer_by_name(nombre)
	if capa < 0:
		return null
	var datos := _datos_tile(celda)
	if datos == null:
		return null
	return datos.get_custom_data_by_layer_id(capa)


## {"columnas": int, "separacion": Vector2i, "fotogramas": PackedFloat32Array (duración de cada
## uno)} o {} si no está animado (un solo fotograma).
func animacion(fuente: int, atlas_coords: Vector2i) -> Dictionary:
	var atlas := _atlas(fuente)
	if atlas == null or not atlas.has_tile(atlas_coords):
		return {}
	var n := atlas.get_tile_animation_frames_count(atlas_coords)
	if n <= 1:
		return {}
	var duraciones := PackedFloat32Array()
	for i in n:
		duraciones.append(atlas.get_tile_animation_frame_duration(atlas_coords, i))
	return {
		"columnas": atlas.get_tile_animation_columns(atlas_coords),
		"separacion": atlas.get_tile_animation_separation(atlas_coords),
		"fotogramas": duraciones,
	}


## Tiene custom data «layer_type» (los convertidos de pokeemerald).
func es_de_metatiles() -> bool:
	return tile_set != null and tile_set.get_custom_data_layer_by_name("layer_type") >= 0


## null si no es de metatiles. Se construye la primera vez y se reutiliza.
func catalogo() -> CatalogoMetatiles:
	if not _catalogo_hecho:
		_catalogo_hecho = true
		if es_de_metatiles():
			_catalogo = CatalogoMetatiles.crear(self)
	return _catalogo


# ---------------------------------------------------------------------------------------------
# Para CatalogoMetatiles (no son del contrato; los demás paquetes usan lo de arriba)
# ---------------------------------------------------------------------------------------------

## El catálogo y el lector se apuntan uno al otro (CatalogoMetatiles.lector): al sacar el lector
## de la caché se rompe el ciclo. Si alguien sigue usándolo, catalogo() lo vuelve a hacer.
func _soltar_catalogo() -> void:
	_catalogo = null
	_catalogo_hecho = false


## TileData de la celda o null.
func _datos_tile(celda: Vector4i) -> TileData:
	var atlas := _atlas(celda.x)
	var coords := Vector2i(celda.y, celda.z)
	var alt := maxi(celda.w, 0)
	if atlas == null or not atlas.has_tile(coords) or not atlas.has_alternative_tile(coords, alt):
		return null
	return atlas.get_tile_data(coords, alt)


func _atlas(fuente: int) -> TileSetAtlasSource:
	if tile_set == null or not tile_set.has_source(fuente):
		return null
	return tile_set.get_source(fuente) as TileSetAtlasSource


# ---------------------------------------------------------------------------------------------
# Lectura
# ---------------------------------------------------------------------------------------------

func _cargar(proyecto: ProyectoMapas) -> void:
	tile_set = TileSet.new()
	if not FileAccess.file_exists(_ruta_abs):
		error = "No existe el tileset %s." % ruta_res
		return
	fecha_mod = FileAccess.get_modified_time(_ruta_abs)
	var texto := FileAccess.get_file_as_string(_ruta_abs)
	var secciones := _secciones(texto)
	if secciones.is_empty() or secciones[0]["cabecera"] != "gd_resource" \
			or secciones[0]["atributos"].get("type", "") != "TileSet":
		error = "%s no es un TileSet (falta [gd_resource type=\"TileSet\"])." % ruta_res
		return

	var errores := PackedStringArray()
	var ext: Dictionary = {}          # id -> ruta_res
	var subs: Dictionary = {}         # id -> {"tipo", "props"}
	var recurso: Array = []
	for s: Dictionary in secciones:
		match s["cabecera"]:
			"ext_resource":
				ext[s["atributos"].get("id", "")] = s["atributos"].get("path", "")
			"sub_resource":
				subs[s["atributos"].get("id", "")] = {"tipo": s["atributos"].get("type", ""), "props": s["props"]}
			"resource":
				recurso = s["props"]

	# Propiedades del TileSet en el orden del archivo: las capas (custom data, física…) van antes
	# que `sources/<n>`, así los TileData de cada fuente conservan sus valores al entrar.
	for p: Array in recurso:
		var clave: String = p[0]
		var crudo: String = p[1]
		if clave.begins_with("sources/"):
			var id_texto := clave.trim_prefix("sources/")
			var sub_id := _id_ref(crudo, "SubResource")
			if not id_texto.is_valid_int() or not subs.has(sub_id):
				errores.append("fuente %s sin sub_resource" % id_texto)
				continue
			var fuente := id_texto.to_int()
			var atlas := _crear_atlas(fuente, subs[sub_id], ext, proyecto, errores)
			if atlas != null:
				tile_set.add_source(atlas, fuente)
			continue
		var valor: Variant = _valor(crudo)
		if valor == null:
			continue
		tile_set.set(clave, valor)
	tam_tile = tile_set.tile_size

	_leer_json()
	if not errores.is_empty():
		error = "Tileset %s: %s." % [ruta_res, "; ".join(errores)]


func _crear_atlas(fuente: int, sub: Dictionary, ext: Dictionary, proyecto: ProyectoMapas,
		errores: PackedStringArray) -> TileSetAtlasSource:
	if sub["tipo"] != "TileSetAtlasSource":
		# TileSetScenesCollectionSource y otros: no se pintan en el lienzo de metatiles.
		errores.append("la fuente %d es %s (no se lee)" % [fuente, sub["tipo"]])
		return null
	var atlas := TileSetAtlasSource.new()
	var props: Array = sub["props"]
	for p: Array in props:
		var clave: String = p[0]
		var crudo: String = p[1]
		if clave == "texture":
			var ruta_tex: String = ext.get(_id_ref(crudo, "ExtResource"), "")
			_texturas_fuente[fuente] = ruta_tex
			var abs_tex := proyecto.a_abs(ruta_tex)
			_texturas_abs[fuente] = abs_tex
			_fechas[abs_tex] = FileAccess.get_modified_time(abs_tex) if FileAccess.file_exists(abs_tex) else 0
			var tex := proyecto.textura(ruta_tex)
			if tex == null:
				errores.append("falta la textura %s de la fuente %d" % [ruta_tex, fuente])
				return null
			atlas.texture = tex
			continue
		var valor: Variant = _valor(crudo)
		if valor == null:
			continue
		atlas.set(clave, valor)
	return atlas


## tileset.json del convertidor de pokeemerald, junto a la textura de la primera fuente.
func _leer_json() -> void:
	var f := fuentes()
	if f.is_empty():
		return
	var abs_tex: String = _texturas_abs.get(f[0], "")
	if abs_tex.is_empty():
		return
	var abs_json := abs_tex.get_base_dir().path_join("tileset.json")
	_fechas[abs_json] = FileAccess.get_modified_time(abs_json) if FileAccess.file_exists(abs_json) else 0
	if not FileAccess.file_exists(abs_json):
		return
	var datos: Variant = JSON.parse_string(FileAccess.get_file_as_string(abs_json))
	if datos is Dictionary:
		json = datos


# ---------------------------------------------------------------------------------------------
# Texto del .tres
# ---------------------------------------------------------------------------------------------

## [{"cabecera": "ext_resource", "atributos": {id, path, type…}, "props": [[clave, crudo], ...]}]
static func _secciones(texto: String) -> Array:
	var lista: Array = []
	var actual: Dictionary = {}
	var lineas := texto.split("\n")
	var i := 0
	while i < lineas.size():
		var linea := lineas[i].strip_edges()
		i += 1
		if linea.is_empty() or linea.begins_with(";"):
			continue
		if linea.begins_with("[") and linea.ends_with("]") and not "=" in linea.get_slice(" ", 0):
			actual = {"cabecera": linea.substr(1).get_slice(" ", 0).trim_suffix("]"),
				"atributos": _atributos(linea), "props": []}
			lista.append(actual)
			continue
		var igual := linea.find(" = ")
		if igual < 0 or actual.is_empty():
			continue
		var clave := linea.substr(0, igual)
		var valor := linea.substr(igual + 3)
		# Valores de varias líneas (arrays, diccionarios, cadenas): hasta cerrar todo.
		while _abiertos(valor) > 0 and i < lineas.size():
			valor += "\n" + lineas[i]
			i += 1
		actual["props"].append([clave, valor])
	return lista


static func _atributos(cabecera: String) -> Dictionary:
	var res: Dictionary = {}
	var rx := RegEx.create_from_string('(\\w+)="([^"]*)"')
	for m in rx.search_all(cabecera):
		res[m.get_string(1)] = m.get_string(2)
	return res


## Paréntesis, corchetes y llaves sin cerrar (y cadena sin cerrar = 1).
static func _abiertos(valor: String) -> int:
	var n := 0
	var en_cadena := false
	var escape := false
	for c in valor:
		if en_cadena:
			if escape:
				escape = false
			elif c == "\\":
				escape = true
			elif c == "\"":
				en_cadena = false
			continue
		match c:
			"\"": en_cadena = true
			"(", "[", "{": n += 1
			")", "]", "}": n -= 1
	return 1 if en_cadena else n


static func _id_ref(crudo: String, tipo: String) -> String:
	var rx := RegEx.create_from_string(tipo + '\\(\\s*"([^"]*)"\\s*\\)')
	var m := rx.search(crudo)
	return m.get_string(1) if m != null else ""


## Valor de una propiedad; null si es una referencia a otro recurso (no se entiende aquí).
static func _valor(crudo: String) -> Variant:
	if "ExtResource(" in crudo or "SubResource(" in crudo:
		return null
	return str_to_var(crudo)
