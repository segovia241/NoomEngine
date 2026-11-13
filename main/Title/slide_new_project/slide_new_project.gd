extends slide_control


@export var slide_speed: float = 3000.0

@onready var overlay: ColorRect = $Control/ColorRect
@onready var slide: HBoxContainer = $Control/HBoxContainer
@onready var exit_area: Control = $Control/HBoxContainer/Control
@onready var control: Control = $"."
@onready var txt_title: LineEdit = $Control/HBoxContainer/Panel/MarginContainer/VBoxContainer/title2/txtTitle
signal new_project_pressed_signal
signal show_main_title
signal project_created(path:String)
@onready var button_new_project: Button = $Control/HBoxContainer/Panel/MarginContainer/VBoxContainer/title4/Button
@onready var file_dialog: FileDialog = $FileDialog


var open_position: Vector2
var closed_position: Vector2
var is_open: bool = true
var tween: Tween


func _ready() -> void:
	open_position = slide.position
	closed_position = open_position + Vector2(slide.size.x, 0)
	control.hide()
	hide_slide()
	

func _on_exit_area_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			hide_slide()


func show_slide() -> void:
	if is_open:
		return
	control.show()
	overlay.show()
	is_open = true
	animate_slide(open_position)


func hide_slide() -> void:
	if not is_open:
		return

	is_open = false
	overlay.hide()
	animate_slide(closed_position, true)


func toggle_slide() -> void:
	if is_open:
		hide_slide()
	else:
		show_slide()

func animate_slide(target_position: Vector2, hide_after: bool = false) -> void:
	if tween:
		tween.kill()

	var distance := slide.position.distance_to(target_position)
	var duration := distance / slide_speed

	tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)

	if hide_after:
		tween.set_ease(Tween.EASE_IN)
	else:
		tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(
		slide,
		"position",
		target_position,
		duration
	)
	
	
	if hide_after:
		tween.tween_callback(control.hide)

func open() -> void:
	clean_form()
	show_slide()

func close() -> void:
	hide_slide()

func new_project_pressed() -> void:
	var title := txt_title.get_text().strip_edges()

	if !validate_text_title(title):
		return

	emit_signal("new_project_pressed_signal")
	file_dialog.popup_centered()

func validate_text_title(arg: String) -> bool:
	var text := arg.strip_edges()
	
	if text.length() < 1:
		button_new_project.disabled = true
		return false

	button_new_project.disabled = false
	return true

func show_main_title_emit() -> void:
	emit_signal("show_main_title")

func project_created_emit(path: String) -> void:
	var project_name: String = txt_title.get_text().strip_edges()
	project_name = _sanitize_folder_name(project_name)

	if project_name.is_empty():
		project_name = "new_project"

	var error: int = NovaProject.manager.create_project(path, project_name)

	if error != OK:
		print(_error_to_string(error))
		show_main_title_emit()
		return

	emit_signal("project_created", path.path_join(project_name))


func _sanitize_folder_name(value: String) -> String:
	var result: String = value.strip_edges()

	# Caracteres no válidos o problemáticos para nombres de carpeta,
	# especialmente en Windows.
	var invalid_chars: Array[String] = [
		"/",
		"\\",
		":",
		"*",
		"?",
		"\"",
		"<",
		">",
		"|"
	]

	for character: String in invalid_chars:
		result = result.replace(character, "_")

	# Evitar puntos o espacios al final del nombre.
	while result.ends_with(".") or result.ends_with(" "):
		result = result.left(result.length() - 1)

	# Opcional: convertir espacios en guiones bajos.
	result = result.replace(" ", "_")

	return result

func clean_form() -> void:
	txt_title.set_text("")
	validate_text_title(txt_title.get_text())











#Logica Creacion Project:_


func _error_to_string(error: int) -> String:
	match error:
		ERR_ALREADY_EXISTS:
			return "Ya existe una carpeta con ese nombre."
		ERR_INVALID_PARAMETER:
			return "Nombre inválido."
		ERR_FILE_CANT_WRITE, ERR_FILE_CANT_OPEN:
			return "No se pudo escribir. ¿Permisos?"
		_:
			return "Error (%d)." % error
