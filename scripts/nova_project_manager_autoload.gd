extends Node
const PROJECTS_SAVE_PATH: String = "user://projects.sav"
const PROJECTS_TMP_PATH: String = "user://tmp"
const PROJECTS_TMP_TILESETS_PATH: String = "user://tmp/tilesets"

var manager := NovaProjectManager.new()
var path_project: String = ""


const PATH_MAP: String = "maps"
const PATH_REGION: String = "regions"
const PATH_GROUP: String = "groups"
const PATH_LAYOUT: String = "layouts"
const PATH_LAYOUT_SCENE: String = "scenes/layouts"
const PATH_LOCATION: String = "locations"
const PATH_TILESET: String = "tilesets"
const PATH_TILESET_GRAPHICS: String = "graphics/tilesets"

func get_path_data() -> String:
	if path_project.is_empty():
		return ""

	return path_project.path_join("data")

func load_resources_from_folder(relative_path: String) -> Array[Resource]:
	var result: Array[Resource] = []
	var folder_path := get_path_data().path_join(relative_path)

	var dir := DirAccess.open(folder_path)

	if dir == null:
		return result

	for file_name in dir.get_files():
		var file_path := folder_path.path_join(file_name)

		if ResourceLoader.exists(file_path):
			var resource := ResourceLoader.load(file_path)

			if resource != null:
				result.append(resource)

	return result


func load_project_texture(resource_path: String) -> Texture2D:

	if path_project.is_empty():
		return null

	if resource_path.is_empty():
		return null

	var relative_path := resource_path

	if relative_path.begins_with("res://"):
		relative_path = relative_path.trim_prefix(
			"res://"
		)

	var absolute_path := path_project.path_join(
		relative_path
	)

	if not FileAccess.file_exists(
		absolute_path
	):
		return null

	var image := Image.load_from_file(
		absolute_path
	)

	if image == null:
		return null

	return ImageTexture.create_from_image(
		image
	)

func _resource_exists(file_name: String, folder: String) -> bool:
	var file_path: String = get_path_data() \
		.path_join(folder) \
		.path_join(file_name + ".tres")

	return FileAccess.file_exists(file_path)

func map_exists(file_name: String) -> bool:
	return _resource_exists(file_name, PATH_MAP)


func group_exists(file_name: String) -> bool:
	return _resource_exists(file_name, PATH_GROUP)


func layout_exists(file_name: String) -> bool:
	return _resource_exists(file_name, PATH_LAYOUT)


func location_exists(file_name: String) -> bool:
	return _resource_exists(file_name, PATH_LOCATION)

func get_path_map() -> String:
	return get_path_data().path_join(PATH_MAP)

func get_path_region() -> String:
	return get_path_data().path_join(PATH_REGION)


func get_path_group() -> String:
	return get_path_data().path_join(PATH_GROUP)


func get_path_layout() -> String:
	return get_path_data().path_join(PATH_LAYOUT)


func get_path_layout_scene() -> String:
	return get_path_data().path_join(PATH_LAYOUT_SCENE)


func get_path_tileset() -> String:
	return get_path_data().path_join(PATH_TILESET)


func get_path_tileset_graphics() -> String:
	return path_project.path_join(PATH_TILESET_GRAPHICS)


func get_path_location() -> String:
	return get_path_data().path_join(PATH_LOCATION)

func layout_scene_folder_exists(folder_name: String) -> bool:
	if path_project.is_empty() or folder_name.is_empty():
		return false

	var folder_path: String = get_path_layout_scene().path_join(folder_name)

	return DirAccess.dir_exists_absolute(folder_path)


func to_resource_path(absolute_path: String) -> String:
	if path_project.is_empty() or absolute_path.is_empty():
		return ""

	var project_root: String = path_project.replace("\\", "/").simplify_path().trim_suffix("/")
	var normalized_path: String = absolute_path.replace("\\", "/").simplify_path()

	if not normalized_path.begins_with(project_root + "/"):
		return ""

	var relative_path: String = normalized_path.trim_prefix(project_root + "/")

	return "res://" + relative_path

func to_absolute_path(resource_path: String) -> String:
	if path_project.is_empty() or resource_path.is_empty():
		return ""

	if not resource_path.begins_with("res://"):
		return ""

	var relative_path: String = resource_path.trim_prefix("res://")
	var project_root: String = path_project.replace("\\", "/").simplify_path()

	var absolute_path: String = project_root.path_join(relative_path).simplify_path()

	if not absolute_path.begins_with(project_root.trim_suffix("/") + "/"):
		return ""

	return absolute_path
