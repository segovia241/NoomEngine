extends Control

@onready var main_content: Control = $MainContent
@onready var loading: Control = $Loading
@onready var slide_new_project: slide_control = $SlideNewProject
@onready var main_title: Control = $"."

func _ready() -> void:
	if not FileAccess.file_exists(NovaProject.PROJECTS_SAVE_PATH):
		print("No hay proyectos guardados.")
		return

	var file := FileAccess.open(NovaProject.PROJECTS_SAVE_PATH, FileAccess.READ)

	if file == null:
		push_error("No se pudo leer projects.sav")
		return

	while not file.eof_reached():
		var path := file.get_line().strip_edges()

		if not path.is_empty():
			print(path)

	file.close()

func show_charging() -> void:
	loading.show()

func show_main() -> void:
	loading.hide()

func new_project_create(path: String) -> void:
	NovaProject.path_project = ""

	var project_file: String = path.path_join("project.godot")

	if FileAccess.file_exists(project_file):
		NovaProject.path_project = path
		open_tools()

func open_tools() -> void:
	if NovaProject.path_project.is_empty():
		show_main()
		return

	get_tree().change_scene_to_file("uid://dvi4y4ppelfg6")
