extends Control
## La rejilla de la paleta (B1, B2 de Porymap: metatileselector.cpp). Dos formas:
##   - metatiles: el primario y, tras una fila de separación, el secundario, 8 por fila, cada uno
##     en la posición de su id (como Porymap);
##   - atlas: los tiles de una fuente de un TileSet por capas, en sus coordenadas de atlas.
## Pulsar elige uno; arrastrar, un rectángulo (sin cruzar del primario al secundario). Pasar el
## ratón señala uno. Ctrl + rueda pide zoom. Sin class_name: la arma PaletaMetatiles.

const ImagenesTileset := preload("res://main/Tool/editor_mapas/ui/paleta/imagenes_tileset.gd")

## Rectángulo elegido (en casillas de la rejilla). `terminado` = se soltó el botón.
signal rect_elegido(rect: Rect2i, terminado: bool)
## Casilla bajo el ratón (Vector2i(-1, -1) al salir).
signal senalada(casilla: Vector2i)
## Ctrl + rueda: +1 acercar, -1 alejar.
signal zoom_pedido(paso: int)

const COLUMNAS := 8
const SIN := Vector2i(-1, -1)

var imagenes: ImagenesTileset
var es_metatiles: bool = true
var fuente: int = -1                  # atlas: la fuente que se ve
var zoom: float = 2.0
var tam_rejilla: Vector2i = Vector2i.ZERO   # en casillas
var fila_secundario: int = -1         # metatiles: primera fila del secundario (-1 = no hay)

var _textura: ImageTexture
var _elementos: Dictionary = {}       # Vector2i -> id (int) o celda (Vector4i)
var _posiciones: Dictionary = {}      # id o celda -> Vector2i
var _inicio: Vector2i = SIN
var _fin: Vector2i = SIN
var _arrastrando: bool = false
var _hover: Vector2i = SIN
var _resaltados: Dictionary = {}      # Vector2i -> true (búsqueda); vacío = sin búsqueda


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE


## Metatiles del catálogo de `im` (primario, separación, secundario).
func poner_metatiles(im: ImagenesTileset) -> void:
	_limpiar()
	imagenes = im
	es_metatiles = true
	fuente = -1
	if im == null or im.catalogo == null:
		_rehacer()
		return
	var cat := im.catalogo
	var max_prim := -1
	var max_sec := -1
	for id in cat.ids():
		if cat.es_primario(id):
			max_prim = maxi(max_prim, id)
		else:
			max_sec = maxi(max_sec, id - CatalogoMetatiles.PRIMARIOS)
	var filas_prim := max_prim / COLUMNAS + 1 if max_prim >= 0 else 0
	fila_secundario = -1
	if max_sec >= 0:
		fila_secundario = filas_prim + 1 if filas_prim > 0 else 0
	for id in cat.ids():
		var p := posicion_de_id(id)
		if p != SIN:
			_elementos[p] = id
			_posiciones[id] = p
	var filas := filas_prim
	if fila_secundario >= 0:
		filas = fila_secundario + max_sec / COLUMNAS + 1
	tam_rejilla = Vector2i(COLUMNAS, filas)
	_rehacer()


## Los tiles de una fuente del TileSet, en sus coordenadas de atlas.
func poner_atlas(im: ImagenesTileset, fuente_atlas: int) -> void:
	_limpiar()
	imagenes = im
	es_metatiles = false
	fuente = fuente_atlas
	fila_secundario = -1
	if im == null or im.lector == null:
		_rehacer()
		return
	var maximo := Vector2i(-1, -1)
	for c in im.lector.tiles(fuente_atlas):
		var celda := Vector4i(fuente_atlas, c.x, c.y, 0)
		_elementos[c] = celda
		_posiciones[celda] = c
		maximo = maximo.max(c)
	tam_rejilla = maximo + Vector2i.ONE if maximo.x >= 0 else Vector2i.ZERO
	_rehacer()


## Posición en la rejilla del metatile `id` (SIN si no cabe: secundario sin sección).
func posicion_de_id(id: int) -> Vector2i:
	if id < 0:
		return SIN
	if id < CatalogoMetatiles.PRIMARIOS:
		return Vector2i(id % COLUMNAS, id / COLUMNAS)
	if fila_secundario < 0:
		return SIN
	var k := id - CatalogoMetatiles.PRIMARIOS
	return Vector2i(k % COLUMNAS, fila_secundario + k / COLUMNAS)


## Lo que hay en la casilla: id (metatiles), celda Vector4i (atlas) o null.
func elemento(c: Vector2i) -> Variant:
	return _elementos.get(c)


## Metatiles: el id que corresponde a una casilla aunque no exista (-1 en la separación o fuera).
func id_en(c: Vector2i) -> int:
	if not Rect2i(Vector2i.ZERO, tam_rejilla).has_point(c):
		return -1
	if fila_secundario < 0 or c.y < fila_secundario - 1:
		return c.y * COLUMNAS + c.x
	if c.y == fila_secundario - 1:
		return -1
	return CatalogoMetatiles.PRIMARIOS + (c.y - fila_secundario) * COLUMNAS + c.x


## Casilla donde está un id o una celda (SIN si no está).
func posicion_de(elem: Variant) -> Vector2i:
	return _posiciones.get(elem, SIN)


func tam_casilla() -> Vector2:
	var t := imagenes.tam() if imagenes != null else Vector2i(16, 16)
	return Vector2(t) * zoom


## De un punto local (píxeles) a la casilla de la rejilla (puede caer fuera).
func casilla_en(punto: Vector2) -> Vector2i:
	var t := tam_casilla()
	return Vector2i(floori(punto.x / t.x), floori(punto.y / t.y))


func poner_zoom(z: float) -> void:
	zoom = clampf(z, 0.5, 6.0)
	_ajustar_tamano()
	queue_redraw()


## Rectángulo elegido (Rect2i() si no hay).
func rect() -> Rect2i:
	if _inicio == SIN:
		return Rect2i()
	var a := _inicio.min(_fin)
	var b := _inicio.max(_fin)
	return Rect2i(a, b - a + Vector2i.ONE)


## Marca un rectángulo sin avisar (selección que viene de fuera). Rect2i() = ninguno.
func marcar(r: Rect2i) -> void:
	if r.size == Vector2i.ZERO:
		_inicio = SIN
		_fin = SIN
	else:
		_inicio = r.position
		_fin = r.end - Vector2i.ONE
	queue_redraw()


## Elige un rectángulo como si se arrastrara con el ratón (avisa con rect_elegido terminado).
func elegir(r: Rect2i) -> void:
	_inicio = _ajustar(r.position)
	_fin = _limitar_seccion(_inicio, _ajustar(r.end - Vector2i.ONE))
	queue_redraw()
	rect_elegido.emit(rect(), true)


## Casillas resaltadas por la búsqueda (las demás se atenúan). Vacío = sin búsqueda.
func resaltar(casillas: Array[Vector2i]) -> void:
	_resaltados.clear()
	for c in casillas:
		_resaltados[c] = true
	queue_redraw()


func hay_busqueda() -> bool:
	return not _resaltados.is_empty()


func casilla_senalada() -> Vector2i:
	return _hover


# ---------------------------------------------------------------------------------------------

func _gui_input(event: InputEvent) -> void:
	var boton := event as InputEventMouseButton
	if boton != null:
		if boton.ctrl_pressed and boton.pressed and boton.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			zoom_pedido.emit(1 if boton.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
			accept_event()
			return
		if boton.button_index != MOUSE_BUTTON_LEFT or tam_rejilla == Vector2i.ZERO:
			return
		if boton.pressed:
			_arrastrando = true
			_inicio = _ajustar(casilla_en(boton.position))
			_fin = _inicio
			queue_redraw()
			rect_elegido.emit(rect(), false)
		elif _arrastrando:
			_arrastrando = false
			queue_redraw()
			rect_elegido.emit(rect(), true)
		accept_event()
		return
	var mov := event as InputEventMouseMotion
	if mov != null:
		var c := casilla_en(mov.position)
		if not Rect2i(Vector2i.ZERO, tam_rejilla).has_point(c):
			c = SIN
		if c != _hover:
			_hover = c
			queue_redraw()
			senalada.emit(c)
		if _arrastrando:
			var fin := _limitar_seccion(_inicio, _ajustar(casilla_en(mov.position)))
			if fin != _fin:
				_fin = fin
				queue_redraw()
				rect_elegido.emit(rect(), false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and _hover != SIN:
		_hover = SIN
		queue_redraw()
		senalada.emit(SIN)


func _draw() -> void:
	if _textura == null:
		return
	var t := tam_casilla()
	draw_texture_rect(_textura, Rect2(Vector2.ZERO, Vector2(tam_rejilla) * t), false)
	# Separación entre primario y secundario.
	if es_metatiles and fila_secundario > 0:
		var y := (fila_secundario - 1) * t.y
		var medio := y + t.y * 0.5
		draw_line(Vector2(0, medio), Vector2(tam_rejilla.x * t.x, medio), NovaEstilo.BORDE_2, 1.0)
		var fuente_texto := get_theme_default_font()
		var tam_letra := mini(NovaEstilo.TAM_TEXTO_PEQUENO, int(t.y) - 2)
		if fuente_texto != null and tam_letra >= 8:
			var texto := "Secundario"
			var ancho := fuente_texto.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam_letra).x
			var x := (tam_rejilla.x * t.x - ancho) * 0.5
			draw_rect(Rect2(x - 4, y, ancho + 8, t.y), NovaEstilo.SUPERFICIE)
			draw_string(fuente_texto, Vector2(x, medio + tam_letra * 0.35), texto,
				HORIZONTAL_ALIGNMENT_LEFT, -1, tam_letra, NovaEstilo.TEXTO_2)
	# Búsqueda: se atenúa lo que no coincide.
	if not _resaltados.is_empty():
		var sombra := Color(NovaEstilo.HUNDIDO, 0.75)
		for c: Vector2i in _elementos:
			if not _resaltados.has(c):
				draw_rect(Rect2(Vector2(c) * t, t), sombra)
	if _hover != SIN:
		draw_rect(Rect2(Vector2(_hover) * t, t), Color(NovaEstilo.TEXTO, 0.8), false, 1.0)
	var r := rect()
	if r.size != Vector2i.ZERO:
		draw_rect(Rect2(Vector2(r.position) * t, Vector2(r.size) * t).grow(-1.0), NovaEstilo.ACENTO_CLARO, false, 2.0)


func _limpiar() -> void:
	_elementos.clear()
	_posiciones.clear()
	_resaltados.clear()
	_inicio = SIN
	_fin = SIN
	_hover = SIN
	_arrastrando = false
	tam_rejilla = Vector2i.ZERO


## Una sola imagen con toda la rejilla (se dibuja escalada con el zoom: no se rehace al hacer zoom).
func _rehacer() -> void:
	_textura = null
	if imagenes != null and tam_rejilla != Vector2i.ZERO:
		var t := imagenes.tam()
		var img := Image.create_empty(tam_rejilla.x * t.x, tam_rejilla.y * t.y, false, Image.FORMAT_RGBA8)
		for c: Vector2i in _elementos:
			var e: Variant = _elementos[c]
			var parte: Image = imagenes.metatile(e) if es_metatiles else imagenes.celda(e)
			img.blend_rect(parte, Rect2i(Vector2i.ZERO, t), c * t)
		_textura = ImageTexture.create_from_image(img)
	_ajustar_tamano()
	queue_redraw()


func _ajustar_tamano() -> void:
	custom_minimum_size = Vector2(tam_rejilla) * tam_casilla()
	size = custom_minimum_size


func _ajustar(c: Vector2i) -> Vector2i:
	if tam_rejilla == Vector2i.ZERO:
		return Vector2i.ZERO
	c = c.clamp(Vector2i.ZERO, tam_rejilla - Vector2i.ONE)
	if es_metatiles and fila_secundario > 0 and c.y == fila_secundario - 1:
		c.y = fila_secundario       # la fila de separación no se elige
	return c


## El fin del arrastre no cruza la fila de separación (un rectángulo es del primario o del
## secundario, como en Porymap).
func _limitar_seccion(inicio: Vector2i, fin: Vector2i) -> Vector2i:
	if not es_metatiles or fila_secundario <= 0:
		return fin
	var sep := fila_secundario - 1
	if inicio.y < sep:
		fin.y = mini(fin.y, sep - 1)
	elif inicio.y > sep:
		fin.y = maxi(fin.y, sep + 1)
	return fin
