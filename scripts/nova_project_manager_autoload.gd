extends Node
const PROJECTS_SAVE_PATH: String = "user://projects.sav"

var manager := NovaProjectManager.new()
var path_project: String = ""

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
