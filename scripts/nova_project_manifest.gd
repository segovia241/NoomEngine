class_name NovaProjectManifest
extends RefCounted


const FILE_NAME: String = "nova.project.json"
const FORMAT_NAME: String = "nova_project"
const FORMAT_VERSION: int = 1


static func create(project_path: String, project_name: String) -> Error:
	var data: Dictionary = {
		"format": FORMAT_NAME,
		"version": FORMAT_VERSION,
		"project_name": project_name,
		"engine": "godot",
		"created_with": "NOVA Framework"
	}

	var file_path: String = project_path.path_join(FILE_NAME)
	var file := FileAccess.open(file_path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()

	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return OK


static func is_valid_project(project_path: String) -> bool:
	var godot_project_path := project_path.path_join("project.godot")
	var nova_project_path := project_path.path_join(FILE_NAME)

	if not FileAccess.file_exists(godot_project_path):
		return false
	if not FileAccess.file_exists(nova_project_path):
		return false

	var file := FileAccess.open(nova_project_path, FileAccess.READ)
	if file == null:
		return false

	var json_text := file.get_as_text()
	file.close()

	var data = JSON.parse_string(json_text)
	if typeof(data) != TYPE_DICTIONARY:
		return false
	if data.get("format", "") != FORMAT_NAME:
		return false
	return true


static func read(project_path: String) -> Dictionary:
	var file_path := project_path.path_join(FILE_NAME)
	if not FileAccess.file_exists(file_path):
		return {}

	var file := FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		return {}

	var json_text := file.get_as_text()
	file.close()

	var data = JSON.parse_string(json_text)
	if typeof(data) != TYPE_DICTIONARY:
		return {}
	return data
