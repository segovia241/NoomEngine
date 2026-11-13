extends ScrollContainer
class_name SelectionLayer
const OPTION_SELECTION_LAYER = preload("uid://bbonhkepemqbg")

@onready var v_box_selection_layer_container: VBoxContainer = $VBoxSelectionLayerContainer


func _render_layers(layers: Array[NovaLayerData]) -> void:
	for child in v_box_selection_layer_container.get_children():
		child.queue_free()

	for i:NovaLayerData in layers:
		var option: option_selection_layer = OPTION_SELECTION_LAYER.instantiate() as option_selection_layer

		v_box_selection_layer_container.add_child(option)
		option._render_option(i)
