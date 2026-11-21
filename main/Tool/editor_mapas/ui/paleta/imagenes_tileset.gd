extends RefCounted
## Imágenes (a escala 1) de los metatiles y celdas de un LectorTileset, con caché. Las usan la
## rejilla de la paleta y la vista de la selección. Sin class_name: solo la usa ui/paleta
## (preload).
##
## Un metatile es su imagen de abajo con la de arriba encima (el primer fotograma si está
## animado), como lo pinta el juego con Bottom/Middle/Top.

var lector: LectorTileset
var catalogo: CatalogoMetatiles       # null si el tileset no es de metatiles

var _fuentes: Dictionary = {}         # fuente -> Image (RGBA8) o null
var _metatiles: Dictionary = {}       # id -> Image
var _celdas: Dictionary = {}          # Vector4i -> Image


static func de(l: LectorTileset) -> RefCounted:
	var im: RefCounted = load("res://main/Tool/editor_mapas/ui/paleta/imagenes_tileset.gd").new()
	im.lector = l
	im.catalogo = l.catalogo() if l != null else null
	return im


func tam() -> Vector2i:
	return lector.tam_tile if lector != null else Vector2i(16, 16)


## Imagen tam() × tam() del metatile (transparente si no existe).
func metatile(id: int) -> Image:
	if _metatiles.has(id):
		return _metatiles[id]
	var img := _vacia()
	if catalogo != null and catalogo.existe(id):
		pintar_celda(img, catalogo.abajo(id), Vector2i.ZERO)
		pintar_celda(img, catalogo.arriba(id), Vector2i.ZERO)
	_metatiles[id] = img
	return img


## Imagen de una celda (fuente, atlas, alternativa) de tam() × tam() (transparente si no existe).
func celda(c: Vector4i) -> Image:
	if _celdas.has(c):
		return _celdas[c]
	var img := _vacia()
	pintar_celda(img, c, Vector2i.ZERO)
	_celdas[c] = img
	return img


## Mezcla la celda en `destino` con su esquina en `en` (píxeles). Solo la parte de tam().
func pintar_celda(destino: Image, c: Vector4i, en: Vector2i) -> void:
	if lector == null or c.x < 0:
		return
	var origen := _imagen_fuente(c.x)
	if origen == null:
		return
	var r := lector.region(c.x, Vector2i(c.y, c.z))
	if r.size == Vector2i.ZERO:
		return
	r.size = r.size.min(tam())
	destino.blend_rect(origen, r, en)


func _vacia() -> Image:
	var t := tam()
	return Image.create_empty(t.x, t.y, false, Image.FORMAT_RGBA8)


func _imagen_fuente(fuente: int) -> Image:
	if _fuentes.has(fuente):
		return _fuentes[fuente]
	var img: Image = null
	var tex := lector.textura(fuente)
	if tex != null:
		img = tex.get_image()
		if img != null:
			img = img.duplicate()
			if img.is_compressed():
				img.decompress()
			img.convert(Image.FORMAT_RGBA8)
	_fuentes[fuente] = img
	return img
