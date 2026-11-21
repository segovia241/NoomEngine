extends Control
## Vista previa de la selección actual (B2 de Porymap: currentselectedmetatilespixmapitem.cpp):
## los bloques, las celdas o el permiso que se van a pintar, en su rectángulo. Sin class_name: la
## arma PaletaMetatiles.

const ImagenesTileset := preload("res://main/Tool/editor_mapas/ui/paleta/imagenes_tileset.gd")

## Tamaño máximo en pantalla; si la selección es más grande se reduce.
const MAXIMO := Vector2(192, 128)
const ZOOM := 2.0

var seleccion: SeleccionMetatiles
var _textura: ImageTexture


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(32, 32)


## `im`: las imágenes del tileset que toca (el de metatiles, el de la capa o el de permisos).
func poner(sel: SeleccionMetatiles, im: ImagenesTileset) -> void:
	seleccion = sel
	_textura = null
	if sel != null and im != null and sel.tam.x > 0 and sel.tam.y > 0:
		var t := im.tam()
		var img := Image.create_empty(sel.tam.x * t.x, sel.tam.y * t.y, false, Image.FORMAT_RGBA8)
		for y in sel.tam.y:
			for x in sel.tam.x:
				var i := y * sel.tam.x + x
				var parte: Image = null
				match sel.tipo:
					SeleccionMetatiles.Tipo.BLOQUES:
						if i < sel.bloques.size() and sel.bloques[i] != null:
							parte = im.metatile(sel.bloques[i].metatile)
					SeleccionMetatiles.Tipo.CELDAS:
						if i < sel.celdas.size():
							parte = im.celda(sel.celdas[i])
					SeleccionMetatiles.Tipo.PERMISOS:
						var f := im.lector.fuentes() if im.lector != null else PackedInt32Array()
						var fuente := f[0] if not f.is_empty() else 0
						parte = im.celda(Vector4i(fuente, sel.permiso.x, sel.permiso.y, 0))
				if parte != null:
					img.blend_rect(parte, Rect2i(Vector2i.ZERO, t), Vector2i(x, y) * t)
		_textura = ImageTexture.create_from_image(img)
	var tam := _tam_dibujo()
	custom_minimum_size = tam.max(Vector2(32, 32))
	queue_redraw()


func _tam_dibujo() -> Vector2:
	if _textura == null:
		return Vector2.ZERO
	var tam := Vector2(_textura.get_size()) * ZOOM
	var escala := minf(1.0, minf(MAXIMO.x / tam.x, MAXIMO.y / tam.y))
	return (tam * escala).floor()


func _draw() -> void:
	if _textura == null:
		return
	var tam := _tam_dibujo()
	var r := Rect2(((size - tam) * 0.5).floor(), tam)
	draw_texture_rect(_textura, r, false)
	draw_rect(r.grow(1.0), NovaEstilo.BORDE_2, false, 1.0)
