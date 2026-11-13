extends Control
class_name board_area_control


@onready var zoom_container: Control = %ZoomContainer
@onready var layout_board: layout_board_control = %Layout_Board
@onready var scroll_container: ScrollContainer = %ScrollContainer

var board_controls: LayoutBoardControls = LayoutBoardControls.new()
var focus_active: bool = false
var painting: bool = false


func _ready() -> void:
	layout_board.set_anchors_preset(Control.PRESET_TOP_LEFT)
	layout_board.position = Vector2.ZERO
	board_controls.setup(
		self,
		scroll_container,
		zoom_container,
		layout_board
	)


func _input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton

	# El trazo siempre se cierra, aunque el ratón se suelte fuera del área
	if painting and button != null and not button.pressed \
	and (button.button_index == MOUSE_BUTTON_LEFT or button.button_index == MOUSE_BUTTON_RIGHT):
		painting = false
		layout_board.pointer_released(layout_board.get_local_mouse_position())
		return

	if not focus_active:
		return

	board_controls.handle_input(event)

	if button != null:
		if button.pressed and (button.button_index == MOUSE_BUTTON_LEFT or button.button_index == MOUSE_BUTTON_RIGHT):
			painting = true
			layout_board.pointer_pressed(
				layout_board.get_local_mouse_position(),
				button.button_index == MOUSE_BUTTON_RIGHT
			)

	elif event is InputEventMouseMotion:
		layout_board.pointer_moved(layout_board.get_local_mouse_position())


func _on_mouse_entered() -> void:
	focus_active = true


func _on_mouse_exited() -> void:
	focus_active = false
	layout_board.clear_hover()
