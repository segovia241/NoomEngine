extends Control
class_name board_area_control


@onready var zoom_container: Control = %ZoomContainer
@onready var layout_board: layout_board_control = %Layout_Board
@onready var scroll_container: ScrollContainer = %ScrollContainer

var board_controls: LayoutBoardControls = LayoutBoardControls.new()
var focus_active: bool = false

func _ready() -> void:
	layout_board.set_anchors_preset(Control.PRESET_TOP_LEFT)
	layout_board.position = Vector2.ZERO
	board_controls.setup(
		self,
		scroll_container,
		zoom_container,
		layout_board
	)
	pass

func _input(event: InputEvent) -> void:
	if focus_active:
		board_controls.handle_input(event)

func _on_mouse_entered() -> void:
	focus_active = true
	pass


func _on_mouse_exited() -> void:
	focus_active = false
	pass
