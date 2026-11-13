extends Control
class_name layout_board_control
var current_scene_path: String = ""

@onready var container_node: Node2D = $SubViewportContainer/SubViewport/ContainerNode

var scene_reader := LayoutSceneReader.new()

var tile_set_paths: Dictionary = {}
var tile_sets: Dictionary = {}
var layers_data: Array[NovaLayerData] = []
signal layers_created(layers_data_created: Array[NovaLayerData])
var layout_root: Node2D

func _process(_delta: float) -> void:
	if(Input.is_action_just_pressed("input_accept")):
		save_current_layout()

func load_layout(layout_data: layout_entity) -> void:
	clear_layout()
	current_scene_path = layout_data.get_scene_path()
	var scene_data: Dictionary = scene_reader.read_scene(current_scene_path)

	tile_set_paths = scene_data["tile_set_paths"]
	layers_data = scene_data["layers_data"]

	
	_load_tile_sets()
	_create_layout()


func clear_layout() -> void:
	tile_set_paths.clear()
	tile_sets.clear()
	layers_data.clear()

	if layout_root != null:
		layout_root.queue_free()
		layout_root = null


func _load_tile_sets() -> void:
	for tile_set_id: String in tile_set_paths:
		var tile_set_path: String = tile_set_paths[tile_set_id]

		var tile_set: TileSet = TileSetCache.get_tile_set(tile_set_path)

		if tile_set == null:
			continue

		tile_sets[tile_set_id] = tile_set

func _create_layout() -> void:
	layout_root = Node2D.new()
	layout_root.name = "LayoutPreview"

	container_node.add_child(layout_root)

	for layer_data: NovaLayerData in layers_data:
		var layer := TileMapLayer.new()
		layer_data.tile_map_layer = layer
		layer.name = layer_data.name_layer

		var tile_set_id: String = layer_data.tile_set_id

		if tile_sets.has(tile_set_id):
			layer.tile_set = tile_sets[tile_set_id]

		layout_root.add_child(layer)
		layer.owner = layout_root

		var map_data: PackedByteArray = layer_data.tile_map_data

		if not map_data.is_empty():
			layer.tile_map_data = map_data
	layers_created.emit(layers_data)

func save_current_layout() -> void:
	if layout_root == null:
		return

	if current_scene_path.is_empty():
		return

	var path_absolute: String = NovaProject.to_absolute_path(current_scene_path)

	if not FileAccess.file_exists(path_absolute):
		print("Scene no encontrada: ", path_absolute)
		return

	var layer_data_by_name: Dictionary = {}

	for child in layout_root.get_children():
		if child is not TileMapLayer:
			continue

		var layer := child as TileMapLayer
		var data: PackedByteArray = layer.tile_map_data

		layer_data_by_name[layer.name] = _packed_byte_array_to_text(data)

	var file := FileAccess.open(path_absolute, FileAccess.READ)

	if file == null:
		return

	var lines: Array[String] = []

	while not file.eof_reached():
		lines.append(file.get_line())

	file.close()

	var output: Array[String] = []

	var current_layer_name: String = ""
	var current_is_tilemap: bool = false
	var tile_map_data_written: bool = false

	for line in lines:
		if line.begins_with("[node"):
			if current_is_tilemap and not tile_map_data_written:
				_append_tile_map_data(
					output,
					current_layer_name,
					layer_data_by_name
				)

			current_layer_name = ""
			current_is_tilemap = false
			tile_map_data_written = false

			if 'type="TileMapLayer"' in line:
				current_layer_name = scene_reader._get_attribute(line, "name")
				current_is_tilemap = true

			output.append(line)
			continue

		if current_is_tilemap and line.begins_with("tile_map_data = PackedByteArray("):
			if layer_data_by_name.has(current_layer_name):
				output.append(
					"tile_map_data = " +
					layer_data_by_name[current_layer_name]
				)

				tile_map_data_written = true
				continue

		output.append(line)

	if current_is_tilemap and not tile_map_data_written:
		_append_tile_map_data(
			output,
			current_layer_name,
			layer_data_by_name
		)

	file = FileAccess.open(path_absolute, FileAccess.WRITE)

	if file == null:
		return

	for i in range(output.size()):
		file.store_string(output[i])

		if i < output.size() - 1:
			file.store_string("\n")

	file.close()

	print("Layout actualizado: ", path_absolute)


func _packed_byte_array_to_text(data: PackedByteArray) -> String:
	if data.is_empty():
		return "PackedByteArray()"

	var base64_data: String = Marshalls.raw_to_base64(data)

	return 'PackedByteArray("' + base64_data + '")'


func _append_tile_map_data(
	output: Array[String],
	layer_name: String,
	layer_data_by_name: Dictionary
) -> void:
	if not layer_data_by_name.has(layer_name):
		return

	var data_text: String = layer_data_by_name[layer_name]

	if data_text == "PackedByteArray()":
		return

	output.append(
		"tile_map_data = " + data_text
	)
