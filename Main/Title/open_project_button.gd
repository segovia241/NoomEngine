extends Button
@onready var open_project_dialog: FileDialog = %OpenProjectButtonFileDialog
signal project_selected

func open_project() -> void:
	print("Open Project")
	open_project_dialog.popup_centered()


func _on_project_file_selected(path: String) -> void:
	NovaProject.path_project = ""
	var project_file :String = path.path_join("project.godot")

	if FileAccess.file_exists(project_file):

		NovaProject.path_project = path
		project_selected_emit()

func project_selected_emit() -> void:
	emit_signal("project_selected")
	pass
