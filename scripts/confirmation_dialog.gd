extends ConfirmationDialog

signal project_created(path: String, project_name: String)

@onready var name_input: LineEdit = $VBoxContainer/NameInput
@onready var path_input: LineEdit = $VBoxContainer/HBoxPath/PathInput
@onready var browse_button: Button = $VBoxContainer/HBoxPath/BrowseButton
@onready var error_label: Label = $VBoxContainer/ErrorLabel
@onready var file_dialog: FileDialog = $FileDialog


func _ready() -> void:
	title = "Nuevo Proyecto"
	ok_button_text = "Crear"
	cancel_button_text = "Cancelar"
	dialog_hide_on_ok = false
	error_label.text = ""

	confirmed.connect(_on_confirmed)
	browse_button.pressed.connect(_on_browse_pressed)


func _on_browse_pressed() -> void:
	if not path_input.text.is_empty():
		file_dialog.current_dir = path_input.text
	file_dialog.popup_centered_ratio(0.6)


func _on_dir_selected(dir: String) -> void:
	print(dir)
	path_input.text = dir

func _on_confirmed() -> void:
	error_label.text = ""

	var project_name := name_input.text.strip_edges()
	var parent_path := path_input.text.strip_edges()

	if project_name.is_empty():
		error_label.text = "Escribe un nombre."
		return   # no cierra, se queda abierto

	if parent_path.is_empty():
		error_label.text = "Selecciona una carpeta."
		return   # no cierra

	var error: int = NovaProject.manager.create_project(parent_path, project_name)

	if error != OK:
		error_label.text = _error_to_string(error)
		return   # no cierra, muestra el error

	project_created.emit(
		NovaProject.manager.project_path,
		NovaProject.manager.project_name
	)
	hide()   # solo aquí cerramos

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
