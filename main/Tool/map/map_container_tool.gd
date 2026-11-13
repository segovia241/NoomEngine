extends Control
const LayoutOptionMap: PackedScene = preload("uid://djv23wy14l3l3")
@onready var maps_container: VBoxContainer = %MapsContainer

func _ready() -> void:
	pass

func add_map_option(map_data: map_entity, index: int) -> option_map_button:
	var option := LayoutOptionMap.instantiate() as option_map_button

	if option == null:
		return null

	maps_container.add_child(option)

	option.index_button = index
	option.render_inf_map(map_data, index)

	return option

func clear_map_options() -> void:
	for option in maps_container.get_children():
		if is_instance_valid(option):
			option.queue_free()

func build_map_options(data_array: Array[map_entity]) -> Array[option_map_button]:
	clear_map_options()

	var result: Array[option_map_button] = []

	for i in data_array.size():
		var option := add_map_option(data_array[i], i)
		if option != null:
			result.append(option)

	return result
