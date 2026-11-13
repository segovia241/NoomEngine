extends RefCounted
class_name LayoutSceneReader



func read_scene(scene_path: String) -> Dictionary:
	var tile_set_paths: Dictionary = {}
	var layers_data: Array[NovaLayerData] = []

	var path_absolute: String = NovaProject.to_absolute_path(scene_path)

	if not FileAccess.file_exists(path_absolute):
		return {
			"tile_set_paths": tile_set_paths,
			"layers_data": layers_data
		}

	var file := FileAccess.open(path_absolute, FileAccess.READ)

	if file == null:
		return {
			"tile_set_paths": tile_set_paths,
			"layers_data": layers_data
		}

	var current_layer: NovaLayerData = null
	var layer_index: int = 0

	while not file.eof_reached():
		var line: String = file.get_line().strip_edges()

		if line.begins_with("[ext_resource") and 'type="TileSet"' in line:
			var tile_set_id: String = _get_attribute(line, "id")
			var tile_set_path: String = _get_attribute(line, "path")

			if not tile_set_id.is_empty() and not tile_set_path.is_empty():
				tile_set_paths[tile_set_id] = tile_set_path

		if line.begins_with("[node"):
			if current_layer != null:
				layers_data.append(current_layer)
				current_layer = null

			if 'type="TileMapLayer"' in line:
				current_layer = NovaLayerData.new()
				current_layer.name_layer = _get_attribute(line, "name")
				current_layer.saved_name = current_layer.name_layer
				current_layer.index = layer_index
				current_layer.unique_id = _get_numeric_attribute(line, "unique_id")

				layer_index += 1

			continue

		if current_layer == null:
			continue

		if line.begins_with("tile_set = ExtResource("):
			current_layer.tile_set_id = _get_ext_resource_id(line)

		elif line.begins_with("tile_map_data = PackedByteArray("):
			current_layer.tile_map_data = _parse_packed_byte_array(line)

	if current_layer != null:
		layers_data.append(current_layer)

	file.close()

	for layer_data: NovaLayerData in layers_data:
		layer_data.tile_set_path = tile_set_paths.get(layer_data.tile_set_id, "")

	return {
		"tile_set_paths": tile_set_paths,
		"layers_data": layers_data
	}


func _get_attribute(line: String, attribute: String) -> String:
	var search: String = " " + attribute + '="'
	var start: int = line.find(search)

	if start == -1:
		return ""

	start += search.length()

	var end: int = line.find('"', start)

	if end == -1:
		return ""

	return line.substr(start, end - start)


func _get_ext_resource_id(line: String) -> String:
	var start: int = line.find('ExtResource("')

	if start == -1:
		return ""

	start += 'ExtResource("'.length()

	var end: int = line.find('"', start)

	if end == -1:
		return ""

	return line.substr(start, end - start)


func _parse_packed_byte_array(line: String) -> PackedByteArray:
	var result := PackedByteArray()

	var start: int = line.find("PackedByteArray(")

	if start == -1:
		return result

	start += "PackedByteArray(".length()

	var end: int = line.rfind(")")

	if end == -1:
		return result

	var content: String = line.substr(
		start,
		end - start
	).strip_edges()

	if content.is_empty():
		return result

	if content.begins_with('"') and content.ends_with('"'):
		var base64_data: String = content.trim_prefix('"').trim_suffix('"')
		return Marshalls.base64_to_raw(base64_data)

	var values := content.split(",")

	for value in values:
		var cleaned_value: String = value.strip_edges()

		if cleaned_value.is_empty():
			continue

		result.append(cleaned_value.to_int())

	return result

func _get_numeric_attribute(line: String, attribute: String) -> int:
	var search: String = " " + attribute + "="
	var start: int = line.find(search)

	if start == -1:
		return 0

	start += search.length()

	var end: int = line.find(" ", start)

	if end == -1:
		end = line.find("]", start)

	if end == -1:
		return 0

	var value: String = line.substr(start, end - start)

	return value.to_int()
