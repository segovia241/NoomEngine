extends Control
## Selector de colisión y elevación (C1 de Porymap: movementpermissionsselector.cpp): dos
## columnas (pasable, bloqueado) por 16 filas de elevación, con la imagen del TileSet de permisos
## (`permissions.tres`: atlas = (colisión, elevación)) y el nombre de cada elevación a la
## izquierda. Pulsar elige; pasar el ratón señala. Sin class_name: lo arma PaletaMetatiles.

const ImagenesTileset := preload("res://main/Tool/editor_mapas/ui/paleta/imagenes_tileset.gd")

signal permiso_elegido(colision: int, elevacion: int)
## (colisión, elevación) bajo el ratón; Vector2i(-1, -1) al salir.
signal senalado(permiso: Vector2i)

const COLISIONES := 2
const ELEVACIONES := 16
const ANCHO_NOMBRES := 112.0
const ALTO_CABECERA := 22.0
const SIN := Vector2i(-1, -1)

var imagenes: ImagenesTileset          # del TileSet de permisos (o null: colores lisos)
var zoom: float = 2.0
var permiso: Vector2i = Vector2i(0, 3)

var _hover: Vector2i = SIN
var _texturas: Dictionary = {}       # Vector2i -> Texture2D


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_STOP
	_ajustar_tamano()


## Nombre de una elevación (como Porymap: 0 transición, 1 agua, 15 multinivel).
static func nombre_elevacion(e: int) -> String:
	match e:
		0:
			return "Transición"
		1:
			return "Agua (surf)"
		3:
			return "Suelo"
		15:
			return "Multinivel"
	return "Altura %d" % e


static func nombre_colision(c: int) -> String:
	return "Pasable" if c == 0 else "Bloqueado"


## Texto de un permiso: «Bloqueado · elevación 3 (Suelo)».
static func texto_permiso(p: Vector2i) -> String:
	return "%s · elevación %d (%s)" % [nombre_colision(p.x), p.y, nombre_elevacion(p.y)]


func poner_imagenes(im: ImagenesTileset) -> void:
	imagenes = im
	_texturas.clear()
	_ajustar_tamano()
	queue_redraw()


func poner_zoom(z: float) -> void:
	zoom = clampf(z, 1.0, 4.0)
	_ajustar_tamano()
	queue_redraw()


## Marca un permiso sin avisar.
func marcar(p: Vector2i) -> void:
	permiso = p.clamp(Vector2i.ZERO, Vector2i(COLISIONES - 1, ELEVACIONES - 1))
	queue_redraw()


## Elige un permiso como un clic (avisa).
func elegir(p: Vector2i) -> void:
	marcar(p)
	permiso_elegido.emit(permiso.x, permiso.y)


func tam_casilla() -> float:
	return (imagenes.tam().y if imagenes != null else 16) * zoom


## (colisión, elevación) en un punto local, o SIN.
func permiso_en(punto: Vector2) -> Vector2i:
	var t := tam_casilla()
	var c := floori((punto.x - ANCHO_NOMBRES) / t)
	var e := floori((punto.y - ALTO_CABECERA) / t)
	if punto.x < ANCHO_NOMBRES or punto.y < ALTO_CABECERA or c >= COLISIONES or e >= ELEVACIONES:
		return SIN
	return Vector2i(c, e)


func _gui_input(event: InputEvent) -> void:
	var boton := event as InputEventMouseButton
	if boton != null and boton.pressed and boton.button_index == MOUSE_BUTTON_LEFT:
		var p := permiso_en(boton.position)
		if p != SIN:
			elegir(p)
		accept_event()
		return
	var mov := event as InputEventMouseMotion
	if mov != null:
		var p := permiso_en(mov.position)
		if p != _hover:
			_hover = p
			queue_redraw()
			senalado.emit(p)


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and _hover != SIN:
		_hover = SIN
		queue_redraw()
		senalado.emit(SIN)


func _draw() -> void:
	var t := tam_casilla()
	var fuente := get_theme_default_font()
	var letra := NovaEstilo.TAM_TEXTO_PEQUENO
	if fuente != null:
		for c in COLISIONES:
			var texto := "Pasa" if c == 0 else "Bloq."
			var ancho := fuente.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, letra).x
			draw_string(fuente, Vector2(ANCHO_NOMBRES + c * t + (t - ancho) * 0.5, ALTO_CABECERA - 6),
				texto, HORIZONTAL_ALIGNMENT_LEFT, -1, letra, NovaEstilo.TEXTO_2)
	for e in ELEVACIONES:
		var y := ALTO_CABECERA + e * t
		if fuente != null:
			var color := NovaEstilo.TEXTO if e == permiso.y else NovaEstilo.TEXTO_3
			draw_string(fuente, Vector2(0, y + t * 0.5 + letra * 0.35), "%X  %s" % [e, nombre_elevacion(e)],
				HORIZONTAL_ALIGNMENT_LEFT, ANCHO_NOMBRES - 6, letra, color)
		for c in COLISIONES:
			var r := Rect2(ANCHO_NOMBRES + c * t, y, t, t)
			var tex := _textura(Vector2i(c, e))
			if tex != null:
				draw_texture_rect(tex, r, false)
			else:
				draw_rect(r, Color(NovaEstilo.ERROR if c == 1 else NovaEstilo.EXITO, 0.35 + e * 0.03))
			draw_rect(r, NovaEstilo.BORDE_2, false, 1.0)
	if _hover != SIN:
		draw_rect(_rect(_hover), Color(NovaEstilo.TEXTO, 0.8), false, 1.0)
	draw_rect(_rect(permiso).grow(-1.0), NovaEstilo.ACENTO_CLARO, false, 2.0)


func _rect(p: Vector2i) -> Rect2:
	var t := tam_casilla()
	return Rect2(ANCHO_NOMBRES + p.x * t, ALTO_CABECERA + p.y * t, t, t)


func _textura(p: Vector2i) -> Texture2D:
	if imagenes == null or imagenes.lector == null:
		return null
	if not _texturas.has(p):
		var celda := Vector4i(0, p.x, p.y, 0)
		var fuentes := imagenes.lector.fuentes()
		if not fuentes.is_empty():
			celda.x = fuentes[0]
		_texturas[p] = ImageTexture.create_from_image(imagenes.celda(celda))
	return _texturas[p]


func _ajustar_tamano() -> void:
	var t := tam_casilla()
	custom_minimum_size = Vector2(ANCHO_NOMBRES + COLISIONES * t, ALTO_CABECERA + ELEVACIONES * t)
