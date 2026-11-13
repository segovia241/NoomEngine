extends RefCounted
class_name TileSetCache


static var tile_sets: Dictionary = {}
static var textures: Dictionary = {}


static func get_tile_set(tile_set_path: String) -> TileSet:
	var absolute_path: String = NovaProject.to_absolute_path(tile_set_path)

	if not FileAccess.file_exists(absolute_path):
		return null

	var modified_time: int = FileAccess.get_modified_time(absolute_path)

	if tile_sets.has(absolute_path):
		var cache_data: Dictionary = tile_sets[absolute_path]

		if cache_data["modified_time"] == modified_time:
			return cache_data["resource"]

	var tile_set: TileSet = _create_tile_set_from_file(tile_set_path)

	if tile_set == null:
		return null

	tile_sets[absolute_path] = {
		"modified_time": modified_time,
		"resource": tile_set
	}

	return tile_set


static func get_texture(texture_path: String) -> Texture2D:
	var absolute_path: String = NovaProject.to_absolute_path(texture_path)

	if not FileAccess.file_exists(absolute_path):
		return null

	var modified_time: int = FileAccess.get_modified_time(absolute_path)

	if textures.has(absolute_path):
		var cache_data: Dictionary = textures[absolute_path]

		if cache_data["modified_time"] == modified_time:
			return cache_data["resource"]

	var image := Image.load_from_file(absolute_path)

	if image == null:
		return null

	var texture := ImageTexture.create_from_image(image)

	textures[absolute_path] = {
		"modified_time": modified_time,
		"resource": texture
	}

	return texture


static func clear() -> void:
	tile_sets.clear()
	textures.clear()


static func clear_tile_sets() -> void:
	tile_sets.clear()


static func clear_textures() -> void:
	textures.clear()


static func _create_tile_set_from_file(tile_set_path: String) -> TileSet:
	var absolute_path: String = NovaProject.to_absolute_path(tile_set_path)

	if not FileAccess.file_exists(absolute_path):
		return null

	var file := FileAccess.open(absolute_path, FileAccess.READ)

	if file == null:
		return null

	var texture_paths: Dictionary = {}
	var atlas_sources: Dictionary = {}
	var source_links: Dictionary = {}

	var tile_size := Vector2i(16, 16)

	var current_atlas_id: String = ""
	var inside_atlas_source: bool = false

	while not file.eof_reached():
		var line: String = file.get_line().strip_edges()

		if line.begins_with("[ext_resource") and 'type="Texture2D"' in line:
			var texture_id: String = _get_attribute(line, "id")
			var texture_path: String = _get_attribute(line, "path")

			if not texture_id.is_empty() and not texture_path.is_empty():
				texture_paths[texture_id] = texture_path

		elif line.begins_with("[sub_resource") and 'type="TileSetAtlasSource"' in line:
			current_atlas_id = _get_attribute(line, "id")
			inside_atlas_source = true

			atlas_sources[current_atlas_id] = {
				"texture_id": "",
				"texture_region_size": Vector2i(16, 16)
			}

		elif line.begins_with("[sub_resource"):
			current_atlas_id = ""
			inside_atlas_source = false

		elif line == "[resource]":
			current_atlas_id = ""
			inside_atlas_source = false

		elif inside_atlas_source and not current_atlas_id.is_empty():
			if line.begins_with("texture = ExtResource("):
				atlas_sources[current_atlas_id]["texture_id"] = _get_ext_resource_id(line)

			elif line.begins_with("texture_region_size = Vector2i("):
				atlas_sources[current_atlas_id]["texture_region_size"] = _parse_vector2i(line)

		elif line.begins_with("tile_size = Vector2i("):
			tile_size = _parse_vector2i(line)

		elif line.begins_with("sources/"):
			var source_id_text: String = line.get_slice("/", 1).get_slice(" ", 0)

			if not source_id_text.is_valid_int():
				continue

			var subresource_id: String = _get_sub_resource_id(line)

			if subresource_id.is_empty():
				continue

			source_links[source_id_text.to_int()] = subresource_id

	file.close()

	var tile_set := TileSet.new()
	tile_set.tile_size = tile_size

	for source_id: int in source_links:
		var atlas_id: String = source_links[source_id]

		if not atlas_sources.has(atlas_id):
			continue

		var atlas_data: Dictionary = atlas_sources[atlas_id]

		var texture_id: String = atlas_data.get("texture_id", "")
		var texture_region_size: Vector2i = atlas_data.get(
			"texture_region_size",
			Vector2i(16, 16)
		)

		if texture_id.is_empty():
			continue

		if not texture_paths.has(texture_id):
			continue

		var texture_path: String = texture_paths[texture_id]
		var texture: Texture2D = get_texture(texture_path)

		if texture == null:
			continue

		var atlas := TileSetAtlasSource.new()
		atlas.texture = texture
		atlas.texture_region_size = texture_region_size

		tile_set.add_source(atlas, source_id)

		_create_atlas_tiles(
			atlas,
			texture.get_size(),
			texture_region_size
		)

	return tile_set


static func _create_atlas_tiles(
	atlas: TileSetAtlasSource,
	texture_size: Vector2i,
	tile_size: Vector2i
) -> void:
	if tile_size.x <= 0 or tile_size.y <= 0:
		return

	var columns: int = floori(float(texture_size.x) / float(tile_size.x))
	var rows: int = floori(float(texture_size.y) / float(tile_size.y))

	for y in range(rows):
		for x in range(columns):
			var coords := Vector2i(x, y)

			if atlas.get_tile_at_coords(coords) != Vector2i(-1, -1):
				continue

			atlas.create_tile(coords)


static func _get_attribute(line: String, attribute: String) -> String:
	var search: String = " " + attribute + '="'
	var start: int = line.find(search)

	if start == -1:
		return ""

	start += search.length()

	var end: int = line.find('"', start)

	if end == -1:
		return ""

	return line.substr(start, end - start)


static func _get_ext_resource_id(line: String) -> String:
	var start: int = line.find('ExtResource("')

	if start == -1:
		return ""

	start += 'ExtResource("'.length()

	var end: int = line.find('"', start)

	if end == -1:
		return ""

	return line.substr(start, end - start)


static func _get_sub_resource_id(line: String) -> String:
	var start: int = line.find('SubResource("')

	if start == -1:
		return ""

	start += 'SubResource("'.length()

	var end: int = line.find('"', start)

	if end == -1:
		return ""

	return line.substr(start, end - start)


static func _parse_vector2i(line: String) -> Vector2i:
	var start: int = line.find("Vector2i(")

	if start == -1:
		return Vector2i.ZERO

	start += "Vector2i(".length()

	var end: int = line.find(")", start)

	if end == -1:
		return Vector2i.ZERO

	var content: String = line.substr(start, end - start)
	var values := content.split(",")

	if values.size() < 2:
		return Vector2i.ZERO

	return Vector2i(
		values[0].strip_edges().to_int(),
		values[1].strip_edges().to_int()
	)
