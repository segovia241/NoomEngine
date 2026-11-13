extends ScrollContainer
class_name SelectionLayer
signal layer_selected(index: int)
signal layer_delete_requested(index: int)
signal layer_rename_requested(index: int)
signal layer_move_requested(index: int, direction: int)
const OPTION_SELECTION_LAYER = preload("uid://bbonhkepemqbg")

@onready var v_box_selection_layer_container: VBoxContainer = $VBoxSelectionLayerContainer


var options: Array[option_selection_layer] = []


func set_selected_index(selected: int) -> void:
	for option in options:
		option.set_selected(option.index == selected)


func _render_layers(layers: Array[NovaLayerData]) -> void:
	options.clear()
	for child in v_box_selection_layer_container.get_children():
		child.queue_free()

	for i:NovaLayerData in layers:
		var option: option_selection_layer = OPTION_SELECTION_LAYER.instantiate() as option_selection_layer

		v_box_selection_layer_container.add_child(option)
		option._render_option(i)
		option.layer_selected.connect(func(idx: int) -> void: layer_selected.emit(idx))
		options.append(option)
		option.delete_pressed.connect(func(idx: int) -> void: layer_delete_requested.emit(idx))
		option.rename_requested.connect(func(idx: int) -> void: layer_rename_requested.emit(idx))
		option.up_pressed.connect(func(idx: int) -> void: layer_move_requested.emit(idx, -1))
		option.down_pressed.connect(func(idx: int) -> void: layer_move_requested.emit(idx, 1))
