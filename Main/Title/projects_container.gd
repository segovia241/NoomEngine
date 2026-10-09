extends Control
@onready var projects_container: HBoxContainer = $"."
const BTN_OPTION_SELECT_PROJECT: PackedScene = preload("uid://cg2me7rushevi")
signal project_selected(path:String)

func _ready() -> void:
	load_saved_projects()


func load_saved_projects() -> void:
	if not FileAccess.file_exists(NovaProject.PROJECTS_SAVE_PATH):
		return

	var file := FileAccess.open(NovaProject.PROJECTS_SAVE_PATH, FileAccess.READ)

	if file == null:
		return

	var index := 0

	while not file.eof_reached():
		var path := file.get_line().strip_edges()

		if path.is_empty():
			continue

		if not FileAccess.file_exists(path.path_join("project.godot")):
			continue

		add_project_option(path)
		index += 1

	file.close()

func add_project_option(project_path: String) -> btn_project_title:
	var option := BTN_OPTION_SELECT_PROJECT.instantiate() as btn_project_title

	if option == null:
		return null
		
	projects_container.add_child(option)
	option.project_selected.connect(_on_project_selected)
	option.load_project(project_path)

	return option


func clear_project_options() -> void:
	for option in projects_container.get_children():
		if is_instance_valid(option):
			option.queue_free()


func build_project_options(project_paths: Array[String]) -> Array[btn_project_title]:
	clear_project_options()

	var result: Array[btn_project_title] = []

	for i in project_paths.size():
		var option := add_project_option(project_paths[i])

		if option != null:
			result.append(option)

	return result


func _on_project_selected(path: String) -> void:
	emit_signal("project_selected",path)
