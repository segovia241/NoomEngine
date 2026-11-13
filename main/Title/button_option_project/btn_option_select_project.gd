extends Control
class_name btn_project_title

@onready var preview_project: TextureRect = %preview_project
@onready var path_project: Label = %path_project
@onready var edit_date: Label = %edit_date
@onready var title_project: Label = %title_project
signal project_selected(path:String)

func load_project(project_path: String) -> void:
	var path := project_path.replace("\\", "/").trim_suffix("/")

	var project_name := "Unknown Project"
	var godot_file := path.path_join("project.godot")
	var nova_file := path.path_join("nova.project.json")
	var preview_file := path.path_join("preview_project.png")

	# 2. Leer nova.project.json
	if FileAccess.file_exists(nova_file):
		var file := FileAccess.open(nova_file, FileAccess.READ)

		if file:
			var json := JSON.new()
			var error := json.parse(file.get_as_text())

			if error == OK and json.data is Dictionary:
				var data: Dictionary = json.data

				project_name = str(
					data.get("project_name", project_name)
				)

	# 3. Actualizar información
	title_project.text = project_name
	path_project.text = path

	# 4. Cargar imagen del proyecto
	if FileAccess.file_exists(preview_file):
		var image := Image.new()
		var error := image.load(preview_file)

		if error == OK:
			preview_project.texture = ImageTexture.create_from_image(image)
		else:
			preview_project.texture = null
	else:
		preview_project.texture = null

	# 5. Última modificación
	var date_source := ""

	if FileAccess.file_exists(nova_file):
		date_source = nova_file
	elif FileAccess.file_exists(godot_file):
		date_source = godot_file

	if not date_source.is_empty():
		var timestamp := FileAccess.get_modified_time(date_source)
		var date := Time.get_datetime_dict_from_unix_time(timestamp)

		edit_date.text = "%02d/%02d/%04d %02d:%02d" % [
			date.day,
			date.month,
			date.year,
			date.hour,
			date.minute
		]
	else:
		edit_date.text = "Unknown date"

func project_selected_emit():
	emit_signal("project_selected",path_project.text)
