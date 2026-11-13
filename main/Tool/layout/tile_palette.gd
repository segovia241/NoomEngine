extends Control
class_name TilePalette

## Muestra el atlas de un TileSet y permite elegir un tile o un rectángulo
## de tiles (arrastrando). Emite offsets relativos a la esquina superior izquierda.

## tiles: Array[Dictionary] con { "offset": Vector2i, "coords": Vector2i }
signal selection_changed(tiles: Array)

var texture: Texture2D
var tile_size: Vector2i = Vector2i(16, 16)
var zoom: float = 2.0

var _drag_start: Vector2i = Vector2i.ZERO
var _drag_end: Vector2i = Vector2i.ZERO
var _dragging: bool = false
var _has_selection: bool = false


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_STOP


func set_atlas(atlas_texture: Texture2D, atlas_tile_size: Vector2i) -> void:
	texture = atlas_texture
	tile_size = atlas_tile_size
	_has_selection = false

	if texture == null:
		custom_minimum_size = Vector2.ZERO
		queue_redraw()
		return

	custom_minimum_size = Vector2(texture.get_size()) * zoom
	_drag_start = Vector2i.ZERO
	_drag_end = Vector2i.ZERO
	_has_selection = true
	queue_redraw()
	_emit_selection()


func set_zoom(value: float) -> void:
	zoom = value

	if texture != null:
		custom_minimum_size = Vector2(texture.get_size()) * zoom

	queue_redraw()


## Selecciona un tile concreto (p. ej. desde el cuentagotas).
func select_cell(coords: Vector2i) -> void:
	if texture == null:
		return

	_drag_start = _cell_at(Vector2(coords * tile_size) * zoom + Vector2(1, 1))
	_drag_end = _drag_start
	_has_selection = true
	queue_redraw()
	_emit_selection()


func _gui_input(event: InputEvent) -> void:
	if texture == null:
		return

	var button := event as InputEventMouseButton

	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		if button.pressed:
			_dragging = true
			_has_selection = true
			_drag_start = _cell_at(button.position)
			_drag_end = _drag_start
		else:
			_dragging = false
			_emit_selection()

		queue_redraw()
		accept_event()
		return

	var motion := event as InputEventMouseMotion

	if motion != null and _dragging:
		_drag_end = _cell_at(motion.position)
		queue_redraw()
		accept_event()


func _cell_at(pos: Vector2) -> Vector2i:
	var columns: int = maxi(1, int(texture.get_width() / tile_size.x))
	var rows: int = maxi(1, int(texture.get_height() / tile_size.y))
	var cell := Vector2i(
		floori(pos.x / (tile_size.x * zoom)),
		floori(pos.y / (tile_size.y * zoom))
	)

	return Vector2i(clampi(cell.x, 0, columns - 1), clampi(cell.y, 0, rows - 1))


func _selection_rect() -> Rect2i:
	var top_left := Vector2i(mini(_drag_start.x, _drag_end.x), mini(_drag_start.y, _drag_end.y))
	var bottom_right := Vector2i(maxi(_drag_start.x, _drag_end.x), maxi(_drag_start.y, _drag_end.y))

	return Rect2i(top_left, bottom_right - top_left + Vector2i.ONE)


func _emit_selection() -> void:
	if not _has_selection or texture == null:
		return

	var rect := _selection_rect()
	var tiles: Array = []

	for y in rect.size.y:
		for x in rect.size.x:
			tiles.append({
				"offset": Vector2i(x, y),
				"coords": rect.position + Vector2i(x, y)
			})

	selection_changed.emit(tiles)


func _draw() -> void:
	if texture == null:
		return

	var full := Vector2(texture.get_size()) * zoom
	draw_rect(Rect2(Vector2.ZERO, full), Color(0.1, 0.1, 0.1, 1.0))
	draw_texture_rect(texture, Rect2(Vector2.ZERO, full), false)

	var step := Vector2(tile_size) * zoom
	var grid_color := Color(1, 1, 1, 0.12)

	var x: float = 0.0
	while x <= full.x:
		draw_line(Vector2(x, 0), Vector2(x, full.y), grid_color)
		x += step.x

	var y: float = 0.0
	while y <= full.y:
		draw_line(Vector2(0, y), Vector2(full.x, y), grid_color)
		y += step.y

	if _has_selection:
		var rect := _selection_rect()
		var pixel_rect := Rect2(Vector2(rect.position) * step, Vector2(rect.size) * step)
		draw_rect(pixel_rect, Color(1, 0.85, 0.2, 0.25), true)
		draw_rect(pixel_rect, Color(1, 0.85, 0.2, 1.0), false, 2.0)
