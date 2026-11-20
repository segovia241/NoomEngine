extends Control
class_name NovaGameView

## Vista del juego de la pestaña «Jugar»: pinta el último fotograma recibido, escalado sin
## suavizar (nearest), manteniendo la proporción, en entero si cabe (o ajustado), y reenvía la
## entrada al juego mientras tiene el foco (clic en la vista para dárselo).
##
## Mientras tiene el foco se queda con TODAS las teclas (accept_event): los atajos de Nova (F5,
## Tab para mover el foco...) no se las comen. Al perder el foco suelta lo que hubiera pulsado,
## para que no se queden teclas atascadas en el juego.

const Protocol := preload("res://addons/nova_embed/nova_embed_protocol.gd")

## Cada evento de entrada (ya como Dictionary del protocolo) que hay que mandar al juego.
signal input_forwarded(data: Dictionary)
## Al perder el foco (PlayTool manda "release_all").
signal released()

## Escala entera (1x, 2x, 3x...) si cabe al menos 1x; si no, ajustada a la vista.
var integer_scale := true
## Texto en el centro cuando no hay imagen.
var placeholder := "Pulsa «Ejecutar» para jugar aquí."
## Reenviar la entrada (PlayTool lo activa cuando el juego está conectado).
var forwarding := false

var texture: ImageTexture
## El último fotograma como Image (lo que se está viendo).
var image: Image
var _image_size := Vector2i.ZERO
var _pressed_keys := {}   # physical/keycode -> evento de soltar ya preparado
var _mouse_mask := 0


func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_default_cursor_shape = Control.CURSOR_ARROW
	focus_exited.connect(_release_all)
	resized.connect(queue_redraw)


## Pone un fotograma (los datos de Protocol.decode_frame).
func show_frame(frame: Dictionary) -> void:
	var w: int = frame["width"]
	var h: int = frame["height"]
	var img := Image.create_from_data(w, h, false, frame["format"], frame["data"])
	image = img
	if texture == null or _image_size != Vector2i(w, h) or texture.get_format() != img.get_format():
		texture = ImageTexture.create_from_image(img)
		_image_size = Vector2i(w, h)
	else:
		texture.update(img)
	queue_redraw()


func clear() -> void:
	texture = null
	image = null
	_image_size = Vector2i.ZERO
	queue_redraw()


## Rectángulo (en coordenadas de la vista) donde se pinta el juego.
func game_rect() -> Rect2:
	if _image_size == Vector2i.ZERO:
		return Rect2()
	var img := Vector2(_image_size)
	var fit := minf(size.x / img.x, size.y / img.y)
	var s := fit
	# Entera en píxeles de la pantalla, no del lienzo de Nova (que se estira con canvas_items: 1920x1080
	# en una ventana de 1024x576 es x0.53). k = píxeles de pantalla por unidad local.
	var k := screen_factor()
	if integer_scale and fit * k >= 1.0:
		s = floorf(fit * k) / k
	var drawn := img * s
	var pos := (size - drawn) * 0.5
	pos = (pos * k).floor() / k
	return Rect2(pos, drawn)


## Píxeles de pantalla por unidad local de la vista.
func screen_factor() -> float:
	if not is_inside_tree():
		return 1.0
	var xf := get_viewport().get_final_transform() * get_global_transform_with_canvas()
	var k := xf.get_scale().x
	return k if k > 0.0 else 1.0


## Posición de la vista -> píxeles del juego.
func to_game(local: Vector2) -> Vector2:
	var r := game_rect()
	if r.size.x <= 0.0:
		return Vector2.ZERO
	return (local - r.position) * (Vector2(_image_size) / r.size)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.025))
	if texture != null:
		draw_texture_rect(texture, game_rect(), false)
	else:
		var font := get_theme_default_font()
		var fs := 18
		var text_size := font.get_string_size(placeholder, HORIZONTAL_ALIGNMENT_CENTER, -1, fs)
		draw_string(font, (size - text_size) * 0.5 + Vector2(0, text_size.y * 0.75), placeholder,
			HORIZONTAL_ALIGNMENT_CENTER, -1, fs, Color(1, 1, 1, 0.45))
	if has_focus() and forwarding:
		draw_rect(Rect2(Vector2.ONE, size - Vector2.ONE * 2), Color(0.35, 0.65, 1.0, 0.8), false, 2.0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_FOCUS_ENTER or what == NOTIFICATION_FOCUS_EXIT:
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and not has_focus():
		grab_focus()
	if not forwarding:
		return
	# Los eventos de ratón emulados desde el táctil no se mandan: el juego emula los suyos.
	if event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	var d := {}
	if event is InputEventKey:
		if not has_focus():
			return
		d = Protocol.event_to_dict(event)
		var code: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		if event.pressed:
			var up := d.duplicate()
			up["pressed"] = false
			up["echo"] = false
			_pressed_keys[code] = up
		else:
			_pressed_keys.erase(code)
	elif event is InputEventMouseButton:
		d = Protocol.event_to_dict(event, to_game(event.position))
		_mouse_mask = event.button_mask
	elif event is InputEventMouseMotion:
		var scale_factor := Vector2(_image_size) / game_rect().size if game_rect().size.x > 0 else Vector2.ONE
		d = Protocol.event_to_dict(event, to_game(event.position), event.relative * scale_factor)
		_mouse_mask = event.button_mask
	elif event is InputEventScreenTouch or event is InputEventScreenDrag:
		var scale_factor := Vector2(_image_size) / game_rect().size if game_rect().size.x > 0 else Vector2.ONE
		var rel: Vector2 = event.relative * scale_factor if event is InputEventScreenDrag else Vector2.ZERO
		d = Protocol.event_to_dict(event, to_game(event.position), rel)
	# Los mandos no se reenvían: el juego los lee directamente del sistema (irían repetidos).
	if d.is_empty():
		return
	input_forwarded.emit(d)
	accept_event()


## Suelta en el juego lo que siguiera pulsado (al perder el foco o al parar).
func _release_all() -> void:
	if forwarding:
		for code in _pressed_keys:
			input_forwarded.emit(_pressed_keys[code])
		for button in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
			if _mouse_mask & (1 << (button - 1)):
				input_forwarded.emit({"t": "mb", "pos": to_game(get_local_mouse_position()), "button": button,
					"pressed": false, "mask": 0})
		released.emit()
	_pressed_keys.clear()
	_mouse_mask = 0
