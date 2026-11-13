
extends Panel
class_name option_selection_layer

signal layer_selected(index: int)
signal delete_pressed(index: int)
signal rename_requested(index: int)
signal view_pressed(index: int)
signal lock_pressed(index: int)
signal up_pressed(index: int)
signal down_pressed(index: int)
signal move_pressed(index: int)

@onready var title_layer_option: Label = %TitleLayerOption

@onready var btn_delete: TextureRect = %BtnDelete
@onready var btn_view: TextureRect = %BtnView
@onready var btn_lock: TextureRect = %BtnLock
@onready var btn_up: TextureRect = %BtnUp
@onready var btn_down: TextureRect = %BtnDown
@onready var btn_move: TextureRect = %BtnMove

@export var index:int = 0;

@export var view_is_pressed: bool = false
@export var lock_is_pressed: bool = false
@export var up_is_pressed: bool = false
@export var down_is_pressed: bool = false
@export var move_is_pressed: bool = false
var layer_data_nova:NovaLayerData


const COLOR_NORMAL: Color = Color.WHITE
const COLOR_FOCUS: Color = Color(0.7, 0.7, 0.7, 1.0)


func _ready() -> void:
	btn_view.self_modulate = COLOR_FOCUS if view_is_pressed else COLOR_NORMAL
	btn_lock.self_modulate = COLOR_FOCUS if lock_is_pressed else COLOR_NORMAL
	btn_up.self_modulate = COLOR_FOCUS if up_is_pressed else COLOR_NORMAL
	btn_down.self_modulate = COLOR_FOCUS if down_is_pressed else COLOR_NORMAL
	btn_move.self_modulate = COLOR_FOCUS if move_is_pressed else COLOR_NORMAL


func _gui_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouseButton

	if mouse != null and mouse.button_index == MOUSE_BUTTON_LEFT and mouse.pressed:
		layer_selected.emit(index)

		# Doble click sobre la capa: renombrar
		if mouse.double_click:
			rename_requested.emit(index)


func set_selected(value: bool) -> void:
	self_modulate = Color(1.5, 1.2, 1.2, 1.0) if value else Color.WHITE


func _render_option(tilemap_layer: NovaLayerData) -> void:
	title_layer_option.text = tilemap_layer.name_layer
	tooltip_text = tilemap_layer.name_layer + "\n(doble click para renombrar)"
	index = tilemap_layer.index
	layer_data_nova = tilemap_layer
	lock_is_pressed = tilemap_layer.locked
	btn_lock.self_modulate = COLOR_FOCUS if lock_is_pressed else COLOR_NORMAL

	if layer_data_nova.tile_map_layer:
		view_is_pressed = not layer_data_nova.tile_map_layer.visible
		set_view_pressed(view_is_pressed)

func _on_btn_delete_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			delete_pressed.emit(index)


func _on_btn_delete_mouse_entered() -> void:
	btn_delete.self_modulate = Color(1.0, 0.45, 0.45, 1.0)


func _on_btn_delete_mouse_exited() -> void:
	btn_delete.self_modulate = COLOR_NORMAL


func _on_btn_view_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			view_is_pressed = not view_is_pressed

			layer_data_nova.tile_map_layer.visible = not view_is_pressed

			set_view_pressed(view_is_pressed)
			view_pressed.emit(index)

func _on_btn_lock_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			set_lock_pressed(not lock_is_pressed)
			if layer_data_nova != null:
				layer_data_nova.locked = lock_is_pressed
			lock_pressed.emit(index)


func _on_btn_up_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			up_pressed.emit(index)


func _on_btn_down_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			down_pressed.emit(index)


func _on_btn_move_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			move_pressed.emit(index)


func _on_btn_view_mouse_entered() -> void:
	if view_is_pressed:
		return
	btn_view.self_modulate = COLOR_FOCUS


func _on_btn_view_mouse_exited() -> void:
	if view_is_pressed:
		return
	btn_view.self_modulate = COLOR_NORMAL


func _on_btn_lock_mouse_entered() -> void:
	if lock_is_pressed:
		return
	btn_lock.self_modulate = COLOR_FOCUS


func _on_btn_lock_mouse_exited() -> void:
	if lock_is_pressed:
		return
	btn_lock.self_modulate = COLOR_NORMAL


func _on_btn_up_mouse_entered() -> void:
	if up_is_pressed:
		return
	btn_up.self_modulate = COLOR_FOCUS


func _on_btn_up_mouse_exited() -> void:
	if up_is_pressed:
		return
	btn_up.self_modulate = COLOR_NORMAL


func _on_btn_down_mouse_entered() -> void:
	if down_is_pressed:
		return
	btn_down.self_modulate = COLOR_FOCUS


func _on_btn_down_mouse_exited() -> void:
	if down_is_pressed:
		return
	btn_down.self_modulate = COLOR_NORMAL


func _on_btn_move_mouse_entered() -> void:
	if move_is_pressed:
		return
	btn_move.self_modulate = COLOR_FOCUS


func _on_btn_move_mouse_exited() -> void:
	if move_is_pressed:
		return
	btn_move.self_modulate = COLOR_NORMAL


func set_view_pressed(pressed: bool) -> void:
	view_is_pressed = pressed
	btn_view.self_modulate = COLOR_FOCUS if pressed else COLOR_NORMAL


func set_lock_pressed(pressed: bool) -> void:
	lock_is_pressed = pressed
	btn_lock.self_modulate = COLOR_FOCUS if pressed else COLOR_NORMAL


func set_up_pressed(pressed: bool) -> void:
	up_is_pressed = pressed
	btn_up.self_modulate = COLOR_FOCUS if pressed else COLOR_NORMAL


func set_down_pressed(pressed: bool) -> void:
	down_is_pressed = pressed
	btn_down.self_modulate = COLOR_FOCUS if pressed else COLOR_NORMAL


func set_move_pressed(pressed: bool) -> void:
	move_is_pressed = pressed
	btn_move.self_modulate = COLOR_FOCUS if pressed else COLOR_NORMAL
