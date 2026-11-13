extends RefCounted
class_name LayoutBoardControls


var board_area: Control
var scroll_container: ScrollContainer
var zoom_container: Control
var layout_board: layout_board_control

var is_panning: bool = false
var last_mouse_position: Vector2

var scroll_speed: int = 64
var zoom_step: float = 0.25
var min_zoom: float = 0.25
var max_zoom: float = 8.0


func setup(
	area: Control,
	scroll: ScrollContainer,
	container: Control,
	board: layout_board_control
) -> void:
	board_area = area
	scroll_container = scroll
	zoom_container = container
	layout_board = board


func handle_input(event: InputEvent) -> void:
	if board_area == null:
		return

	if scroll_container == null:
		return

	if zoom_container == null:
		return

	if layout_board == null:
		return

	if event is InputEventMouseButton:
		_handle_mouse_button(event)

	elif event is InputEventMouseMotion:
		_handle_mouse_motion(event)


func _handle_mouse_button(event: InputEventMouseButton) -> void:
	if event.button_index == MOUSE_BUTTON_MIDDLE:
		is_panning = event.pressed
		last_mouse_position = event.global_position
		board_area.accept_event()
		return

	if not event.pressed:
		return

	if event.button_index != MOUSE_BUTTON_WHEEL_UP and event.button_index != MOUSE_BUTTON_WHEEL_DOWN:
		return

	var direction: int = 1

	if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		direction = -1

	if event.ctrl_pressed:
		_handle_zoom(direction)

	elif event.shift_pressed:
		_handle_horizontal_scroll(direction)

	else:
		_handle_vertical_scroll(direction)

	board_area.accept_event()


func _handle_mouse_motion(event: InputEventMouseMotion) -> void:
	if not is_panning:
		return

	var delta: Vector2 = event.global_position - last_mouse_position

	scroll_container.scroll_horizontal -= int(delta.x)
	scroll_container.scroll_vertical -= int(delta.y)

	last_mouse_position = event.global_position

	board_area.accept_event()


func _handle_vertical_scroll(direction: int) -> void:
	scroll_container.scroll_vertical -= direction * scroll_speed


func _handle_horizontal_scroll(direction: int) -> void:
	scroll_container.scroll_horizontal -= direction * scroll_speed


func _handle_zoom(direction: float) -> void:
	var current_zoom: float = layout_board.scale.x
	var new_zoom: float = current_zoom + direction * zoom_step

	new_zoom = clamp(
		new_zoom,
		min_zoom,
		max_zoom
	)

	layout_board.scale = Vector2(
		new_zoom,
		new_zoom
	)

	_update_zoom_container()


func set_zoom(value: float) -> void:
	value = clampf(value, min_zoom, max_zoom)
	layout_board.scale = Vector2(value, value)
	_update_zoom_container()


func get_zoom() -> float:
	return layout_board.scale.x


## Ajusta el zoom para que el mapa quepa en el área visible.
func fit_to_view() -> void:
	if layout_board.size.x <= 0.0 or layout_board.size.y <= 0.0:
		return

	var available: Vector2 = scroll_container.size - Vector2(24, 24)
	var factor: float = minf(
		available.x / layout_board.size.x,
		available.y / layout_board.size.y
	)

	# Redondeado hacia abajo a múltiplos de 0.25 para mantener píxeles nítidos
	set_zoom(maxf(min_zoom, floorf(factor * 4.0) / 4.0))


func _update_zoom_container() -> void:
	var visual_size: Vector2 = layout_board.size * layout_board.scale

	zoom_container.custom_minimum_size = visual_size
