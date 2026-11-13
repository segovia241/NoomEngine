extends HBoxContainer
class_name ProjectRunner

## Botón Run / Stop del proyecto que se está editando.
## Lanza el ejecutable de Godot con `--path <proyecto>`. Guarda antes lo
## pendiente (grupo "nova_savable"). Click derecho: elegir el ejecutable.

const SETTINGS_PATH: String = "user://settings.cfg"
const SETTINGS_SECTION: String = "run"
const SETTINGS_KEY: String = "godot_path"
const EXECUTABLE_NAMES: Array[String] = ["godot", "godot4", "Godot", "godot.exe", "Godot.exe"]

## Argumentos extra para el proyecto (útil para pruebas).
var extra_args: PackedStringArray = PackedStringArray()

var button: Button
var file_dialog: FileDialog
var message_dialog: AcceptDialog
var process_id: int = -1


func _ready() -> void:
	button = Button.new()
	button.text = "Run"
	button.custom_minimum_size = Vector2(96, 0)
	button.focus_mode = Control.FOCUS_NONE
	button.tooltip_text = "Ejecutar el proyecto (F5)\nClick derecho: elegir el ejecutable de Godot"
	button.gui_input.connect(_on_button_gui_input)
	button.pressed.connect(_on_pressed)
	add_child(button)

	message_dialog = AcceptDialog.new()
	add_child(message_dialog)

	set_process(false)


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey

	if key != null and key.pressed and not key.echo and key.keycode == KEY_F5 and is_visible_in_tree():
		_on_pressed()
		get_viewport().set_input_as_handled()


func is_running() -> bool:
	return process_id > 0 and OS.is_process_running(process_id)


func _process(_delta: float) -> void:
	if not is_running():
		process_id = -1
		_set_running(false)


func _on_button_gui_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouseButton

	if mouse != null and mouse.pressed and mouse.button_index == MOUSE_BUTTON_RIGHT:
		_choose_executable()


func _on_pressed() -> void:
	if is_running():
		OS.kill(process_id)
		process_id = -1
		_set_running(false)
		return

	run_project()


func run_project() -> void:
	if NovaProject.path_project.is_empty():
		_show_message("No hay un proyecto abierto.")
		return

	if not _has_main_scene():
		_show_message(
			"El proyecto no tiene escena principal.\n"
			+ "Defínela en Project Settings > Application > Run > Main Scene "
			+ "(run/main_scene en project.godot) y vuelve a ejecutar."
		)
		return

	var executable: String = find_executable()

	if executable.is_empty():
		_choose_executable(true)
		return

	# Guarda lo pendiente (p. ej. el layout abierto) antes de ejecutar
	get_tree().call_group("nova_savable", "save_if_dirty")

	var args := PackedStringArray(["--path", NovaProject.path_project])
	args.append_array(extra_args)

	process_id = OS.create_process(executable, args)

	if process_id <= 0:
		_show_message("No se pudo ejecutar:\n%s" % executable)
		return

	_set_running(true)


func _has_main_scene() -> bool:
	var text: String = FileAccess.get_file_as_string(NovaProject.path_project.path_join("project.godot"))
	return text.contains("run/main_scene=")


func _set_running(running: bool) -> void:
	button.text = "Stop" if running else "Run"
	set_process(running)


# ---------------------------------------------------------------------------
# Ejecutable de Godot
# ---------------------------------------------------------------------------

func find_executable() -> String:
	var saved: String = _load_saved_path()

	if not saved.is_empty() and FileAccess.file_exists(saved):
		return saved

	if OS.has_feature("editor"):
		return OS.get_executable_path()

	var separator: String = ";" if OS.get_name() == "Windows" else ":"

	for folder in OS.get_environment("PATH").split(separator, false):
		for executable_name in EXECUTABLE_NAMES:
			var candidate: String = folder.path_join(executable_name)

			if FileAccess.file_exists(candidate):
				return candidate

	return ""


func _load_saved_path() -> String:
	var config := ConfigFile.new()

	if config.load(SETTINGS_PATH) != OK:
		return ""

	return config.get_value(SETTINGS_SECTION, SETTINGS_KEY, "")


func _save_path(path: String) -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value(SETTINGS_SECTION, SETTINGS_KEY, path)
	config.save(SETTINGS_PATH)


func _choose_executable(run_after: bool = false) -> void:
	if file_dialog == null:
		file_dialog = FileDialog.new()
		file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
		file_dialog.access = FileDialog.ACCESS_FILESYSTEM
		file_dialog.use_native_dialog = true
		file_dialog.title = "Seleccionar el ejecutable de Godot"
		add_child(file_dialog)

		file_dialog.file_selected.connect(
			func(path: String) -> void:
				_save_path(path)

				if file_dialog.has_meta("run_after"):
					run_project()
		)

	file_dialog.set_meta("run_after", run_after)

	if not run_after:
		file_dialog.remove_meta("run_after")

	file_dialog.popup_centered(Vector2i(900, 600))


func _show_message(text: String) -> void:
	message_dialog.dialog_text = text
	message_dialog.popup_centered()
