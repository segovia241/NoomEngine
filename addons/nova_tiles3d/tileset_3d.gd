class_name Tileset3D
extends RefCounted
## Un tileset 3D (docs/EDITOR_MAPAS_3D_TILES.md, «Formato»): `data/tiles3d/<nombre>.json` con la lista
## de tiles y sus PNG en `carpeta` (graphics/tiles3d/<nombre>/). Lo leen el juego (CapaTiles3D) y el
## editor de Nova (que no importa los recursos del proyecto: con `raiz_abs` carga los PNG del disco).
##
## Tile (Dictionary del JSON):
##   id, nombre, clase ("suelo", "agua", "objeto"), tipo (tipo de casilla de B2W2, como la capa de
##   terreno: clase en los 16 bits bajos, flags en los altos: colisión 0x1, agua 0x2, encuentro 0x4);
##   suelo / agua: tapa (PNG; con `fotogramas` > 1 una tira horizontal, a `fps`), capas [[png, altura]],
##     borde (atlas de piezas, `piezas` 47 o 16), une_con [ids sin borde entre ellos], pared, cornisa;
##   objeto: forma ("cruz", "plano", "bloque"), sprite (PNG), alto (unidades), bloquea, tapa y pared
##     (el bloque), tipo (0 = el del suelo).

const CARPETA_DATOS := "data/tiles3d"
const CARPETA_GRAFICOS := "graphics/tiles3d"

const CLASE_SUELO := "suelo"
const CLASE_AGUA := "agua"
const CLASE_OBJETO := "objeto"
const FORMAS := ["cruz", "plano", "bloque", "modelo"]

## Tipos de casilla de B2W2 con nombre (los de Ciudad Hiún, como TerrenoEditableBW2.MATERIALES).
const TIPO_SUELO := 0x800000
const TIPO_HIERBA_ALTA := 0x240004
const TIPO_ARENA := 0x80000b
const TIPO_AGUA := 0x56003d
const TIPO_BLOQUEA := 0x810001
const TIPOS := [
	["Suelo", TIPO_SUELO],
	["Hierba alta (encuentros)", TIPO_HIERBA_ALTA],
	["Arena", TIPO_ARENA],
	["Agua (surf)", TIPO_AGUA],
	["Bloquea", TIPO_BLOQUEA],
]
const FLAG_COLISION := 0x1
const FLAG_AGUA := 0x2

## res:// del JSON y de la carpeta de los PNG.
var ruta := ""
var carpeta := ""
var nombre := ""
## Texels por unidad de la DS (1 como B2W2: un PNG de 16 cubre una casilla).
var texels := 1.0
## Pared, cornisa y escalón por defecto (los tiles sin los suyos).
var pared := ""
var cornisa := ""
var escalon := ""
## El pie de las paredes altas (la cuesta de roca de abajo) y la pared baja (la cuesta de los escalones
## de 16): MallaTiles3D, modos FUERA y DENTRO. Sin ellas se usa la pared.
var pie := ""
var pared_baja := ""
## id -> Dictionary del tile, en el orden del JSON (`orden`).
var tiles: Dictionary = {}
var orden: Array[int] = []
## Carpeta del proyecto en el disco (Nova): los PNG se cargan con Image.load_from_file. Vacío en el
## juego (con load()).
var raiz_abs := ""
var error := ""

static var _cache: Dictionary = {}   # ruta absoluta o res:// -> [fecha, Texture2D]


## Lee el tileset `ruta_res` (res://data/tiles3d/x.json). Con `raiz` (Nova), del disco del proyecto.
static func cargar(ruta_res: String, raiz: String = "") -> Tileset3D:
	var t := Tileset3D.new()
	t.ruta = ruta_res
	t.raiz_abs = raiz
	var texto := FileAccess.get_file_as_string(t.a_abs(ruta_res))
	var d: Variant = JSON.parse_string(texto) if not texto.is_empty() else null
	if not d is Dictionary:
		t.error = "No se pudo leer el tileset %s" % ruta_res
		return t
	t.desde(d)
	return t


## Tilesets del proyecto (res://data/tiles3d/*.json).
static func del_proyecto(raiz: String) -> PackedStringArray:
	var out := PackedStringArray()
	var dir := raiz.path_join(CARPETA_DATOS)
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".json"):
			out.append("res://%s/%s" % [CARPETA_DATOS, f])
	out.sort()
	return out


func desde(d: Dictionary) -> void:
	nombre = str(d.get("nombre", ruta.get_file().get_basename()))
	carpeta = str(d.get("carpeta", "res://%s/%s" % [CARPETA_GRAFICOS, ruta.get_file().get_basename()]))
	texels = float(d.get("texels", 1.0))
	pared = str(d.get("pared", ""))
	cornisa = str(d.get("cornisa", ""))
	escalon = str(d.get("escalon", ""))
	pie = str(d.get("pie", ""))
	pared_baja = str(d.get("pared_baja", ""))
	tiles.clear()
	orden.clear()
	for tile: Variant in d.get("tiles", []):
		if tile is Dictionary and (tile as Dictionary).has("id"):
			var id := int(tile["id"])
			tiles[id] = tile
			orden.append(id)


func a_diccionario() -> Dictionary:
	var lista := []
	for id in orden:
		lista.append(tiles[id])
	var d := {"nombre": nombre, "carpeta": carpeta, "texels": texels, "tiles": lista}
	for campo in ["pared", "cornisa", "escalon", "pie", "pared_baja"]:
		if not str(get(campo)).is_empty():
			d[campo] = get(campo)
	return d


func guardar() -> Error:
	var abs_ruta := a_abs(ruta)
	DirAccess.make_dir_recursive_absolute(abs_ruta.get_base_dir())
	var f := FileAccess.open(abs_ruta, FileAccess.WRITE)
	if f == null:
		error = "No se pudo escribir %s" % ruta
		return ERR_FILE_CANT_WRITE
	f.store_string(JSON.stringify(a_diccionario(), "\t", false))
	f.close()
	return OK


# --- Tiles -----------------------------------------------------------------------------------------

func tile(id: int) -> Dictionary:
	return tiles.get(id, {})


func tiene(id: int) -> bool:
	return tiles.has(id)


func clase(id: int) -> String:
	return str(tile(id).get("clase", CLASE_SUELO))


func es_objeto(id: int) -> bool:
	return clase(id) == CLASE_OBJETO


## Un id libre (uno más que el mayor).
func id_libre() -> int:
	var m := 0
	for id: int in tiles:
		m = maxi(m, id)
	return m + 1


func anadir(datos: Dictionary) -> int:
	var id := int(datos.get("id", 0))
	if id <= 0 or tiles.has(id):
		id = id_libre()
	datos["id"] = id
	tiles[id] = datos
	orden.append(id)
	return id


func quitar(id: int) -> void:
	tiles.erase(id)
	orden.erase(id)


## Los ids de una clase (o todos), en orden.
func ids(de_clase: String = "") -> Array[int]:
	var out: Array[int] = []
	for id in orden:
		if de_clase.is_empty() or clase(id) == de_clase:
			out.append(id)
	return out


## Tipo de casilla del tile (0 si no lo dice).
func tipo(id: int) -> int:
	var t := tile(id)
	if t.has("tipo"):
		return int(t["tipo"]) & 0xffffffff
	if es_objeto(id):
		return TIPO_BLOQUEA if bool(t.get("bloquea", false)) else 0
	return TIPO_AGUA if clase(id) == CLASE_AGUA else TIPO_SUELO


## ¿Las casillas de `a` y `b` se unen sin borde? (el mismo tile o en `une_con` de `a`).
func une(a: int, b: int) -> bool:
	if a == b:
		return true
	var une_con: Array = tile(a).get("une_con", [])
	return une_con.has(b) or une_con.has(float(b))


# --- Texturas --------------------------------------------------------------------------------------

## res:// de un PNG del tileset (sin ruta: dentro de `carpeta`).
func ruta_png(png: String) -> String:
	if png.is_empty():
		return ""
	return png if png.begins_with("res://") else carpeta.path_join(png)


func a_abs(ruta_res: String) -> String:
	if raiz_abs.is_empty():
		return ruta_res
	return raiz_abs.path_join(ruta_res.trim_prefix("res://"))


## La textura de un PNG del tileset (null si no está).
func textura(png: String) -> Texture2D:
	var r := ruta_png(png)
	if r.is_empty():
		return null
	if raiz_abs.is_empty():
		if ResourceLoader.exists(r):
			return load(r) as Texture2D
		return _de_disco(ProjectSettings.globalize_path(r))
	return _de_disco(a_abs(r))


## La imagen de un PNG del tileset (para miniaturas y para el generador).
func imagen(png: String) -> Image:
	var tex := textura(png)
	return tex.get_image() if tex != null else null


static func _de_disco(ruta_abs: String) -> Texture2D:
	if not FileAccess.file_exists(ruta_abs):
		return null
	var fecha := FileAccess.get_modified_time(ruta_abs)
	var c: Array = _cache.get(ruta_abs, [])
	if not c.is_empty() and int(c[0]) == fecha:
		return c[1]
	var img := Image.load_from_file(ruta_abs)
	if img == null or img.is_empty():
		return null
	var tex := ImageTexture.create_from_image(img)
	_cache[ruta_abs] = [fecha, tex]
	return tex


static func vaciar_cache() -> void:
	_cache.clear()


## Miniatura de un tile para la paleta (`lado` píxeles): la tapa (primer fotograma) con la pieza suelta
## del borde encima, o el sprite del objeto encajado.
func miniatura(id: int, lado: int = 32) -> Image:
	var t := tile(id)
	var out := Image.create_empty(lado, lado, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	if t.is_empty():
		return out
	if es_objeto(id):
		var spr := imagen(str(t.get("sprite", t.get("pared", ""))))
		if spr != null:
			spr.convert(Image.FORMAT_RGBA8)
			var esc := minf(float(lado) / spr.get_width(), float(lado) / spr.get_height())
			var w := maxi(1, int(spr.get_width() * esc))
			var h := maxi(1, int(spr.get_height() * esc))
			spr.resize(w, h, Image.INTERPOLATE_NEAREST)
			out.blend_rect(spr, Rect2i(0, 0, w, h), Vector2i((lado - w) / 2, lado - h))
		return out
	var tapa := imagen(str(t.get("tapa", "")))
	if tapa != null:
		tapa.convert(Image.FORMAT_RGBA8)
		var fot := maxi(1, int(t.get("fotogramas", 1)))
		var celda := int(16 * texels)
		var w := mini(celda, tapa.get_width() / fot)
		var h := mini(celda, tapa.get_height())
		var tr := tapa.get_region(Rect2i(0, 0, w, h))
		tr.resize(lado, lado, Image.INTERPOLATE_NEAREST)
		out.blit_rect(tr, Rect2i(0, 0, lado, lado), Vector2i.ZERO)
	# Las capas de encima (hierba alta, flores; de las animadas, el primer fotograma).
	for capa: Variant in t.get("capas", []):
		var ci := imagen(str(capa[0])) if capa is Array else null
		if ci == null:
			continue
		ci.convert(Image.FORMAT_RGBA8)
		var fc := int(capa[2]) if (capa as Array).size() > 2 else 1
		var celda_c := int(16 * texels)
		var cr := ci.get_region(Rect2i(0, 0, mini(celda_c, ci.get_width() / maxi(1, fc)), mini(celda_c, ci.get_height())))
		cr.resize(lado, lado, Image.INTERPOLATE_NEAREST)
		out.blend_rect(cr, Rect2i(0, 0, lado, lado), Vector2i.ZERO)
	var borde := imagen(str(t.get("borde", "")))
	if borde != null:
		borde.convert(Image.FORMAT_RGBA8)
		var piezas := int(t.get("piezas", 47))
		var celda := int(16 * texels)
		var c := Autotile3D.celda(Autotile3D.pieza(0, piezas), piezas) * celda
		var pz := borde.get_region(Rect2i(c, Vector2i(celda, celda)))
		pz.resize(lado, lado, Image.INTERPOLATE_NEAREST)
		out.blend_rect(pz, Rect2i(0, 0, lado, lado), Vector2i.ZERO)
	return out
