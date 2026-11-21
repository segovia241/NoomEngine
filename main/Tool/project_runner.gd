extends HBoxContainer
class_name ProjectRunner

## Botón Run / Stop del proyecto que se está editando.
## Antes de ejecutar, importa el proyecto (`--headless --import`): un proyecto recién creado
## por Nova (o con gráficos nuevos) no tiene .godot/imported y el juego arrancaría sin
## texturas. La importación va en un hilo para no congelar Nova.
## Lanza el ejecutable de Godot con `--path <proyecto>` (la escena principal, la pantalla de
## título) o con una escena concreta (run_scene). Guarda antes lo pendiente (grupo
## "nova_savable"). Click derecho: elegir el ejecutable.
## Se registra en el grupo "nova_project_runner" para que otras herramientas lo usen.
##
## La pestaña «Jugar» (PlayTool) usa otro ProjectRunner propio, sin botón ni grupo (`global =
## false`) y con `capture_output`: así comparte la importación previa, la sincronización del
## sandbox y la elección del ejecutable, y además recoge la salida del juego (stdout/stderr).

signal state_changed(running: bool)
## Salida del juego (solo con capture_output): un trozo de texto de stdout o de stderr.
signal output_received(text: String, is_error: bool)
## El juego ya está en marcha (tras importar), con su pid.
signal launched(pid: int)

const GROUP: StringName = &"nova_project_runner"
const SETTINGS_PATH: String = "user://settings.cfg"
const SETTINGS_SECTION: String = "run"
const SETTINGS_KEY: String = "godot_path"
const EXECUTABLE_NAMES: Array[String] = ["godot", "godot4", "Godot", "godot.exe", "Godot.exe"]

## Argumentos extra para el proyecto (útil para pruebas).
var extra_args: PackedStringArray = PackedStringArray()
## Importar el proyecto antes de cada ejecución.
var import_before_run: bool = true
## El runner de la barra superior: botón visible, grupo GROUP y F5. Con false, uno privado de
## otra herramienta (sin botón visible ni atajo).
var global: bool = true
## Recoger stdout y stderr del juego (output_received) en vez de dejarlos en la terminal de Nova.
var capture_output: bool = false

var button: Button
var file_dialog: FileDialog
var message_dialog: AcceptDialog
var process_id: int = -1
## Escena que se está ejecutando ("" = la principal).
var running_scene: String = ""
## Proyecto que se ejecuta ("" = el abierto en Nova).
var running_project: String = ""

var _import_thread: Thread
var _importing: bool = false
var _stdio: FileAccess
var _stderr: FileAccess


## El runner de la barra superior (o null).
static func find(tree: SceneTree) -> ProjectRunner:
	return tree.get_first_node_in_group(GROUP) as ProjectRunner


func _ready() -> void:
	if global:
		add_to_group(GROUP)
	button = Button.new()
	button.text = "Run"
	button.theme_type_variation = NovaEstilo.BOTON_PRIMARIO
	button.custom_minimum_size = Vector2(96, 0)
	button.focus_mode = Control.FOCUS_NONE
	button.tooltip_text = "Ejecutar el proyecto desde su escena principal (F5)\nClick derecho: elegir el ejecutable de Godot"
	button.gui_input.connect(_on_button_gui_input)
	button.pressed.connect(_on_pressed)
	add_child(button)
	button.visible = global

	message_dialog = AcceptDialog.new()
	add_child(message_dialog)

	set_process(false)


func _exit_tree() -> void:
	if not global:
		stop()   # el de una herramienta: el juego no sobrevive a la herramienta (ni a Nova)
	if _import_thread != null:
		_import_thread.wait_to_finish()
		_import_thread = null


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey

	if global and key != null and key.pressed and not key.echo and key.keycode == KEY_F5 and is_visible_in_tree():
		_on_pressed()
		get_viewport().set_input_as_handled()


func is_running() -> bool:
	return process_id > 0 and pid_alive(process_id)


## Si el proceso sigue vivo. OS.is_process_running hace waitpid y, si el proceso ya lo recogió
## otro (p. ej. al cerrarse las tuberías de execute_with_pipe o al matarlo desde fuera), imprime
## «The process N does not exist or is not a child» en vez de devolver false. En Linux se mira
## antes /proc/<pid>: si no está, ya ha terminado y recogido, y no se pregunta a Godot. Si está
## (vivo o zombi), OS.is_process_running lo resuelve y recoge al zombi.
static func pid_alive(pid: int) -> bool:
	if pid <= 0:
		return false
	if OS.get_name() == "Linux" and not DirAccess.dir_exists_absolute("/proc/%d" % pid):
		return false
	return OS.is_process_running(pid)


func is_busy() -> bool:
	return _importing or is_running()


func _process(_delta: float) -> void:
	if _importing:
		return
	_read_output()
	if not is_running():
		_read_output()
		_close_output()
		process_id = -1
		_set_running(false)


func _on_button_gui_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouseButton

	if mouse != null and mouse.pressed and mouse.button_index == MOUSE_BUTTON_RIGHT:
		_choose_executable()


func _on_pressed() -> void:
	if is_busy():
		stop()
		return

	run_project()


## Para el juego en marcha (la importación en curso no se puede cortar: al acabar no se ejecuta).
func stop() -> void:
	if _importing:
		_importing = false   # el hilo termina solo y _on_import_done no lanzará nada
		button.text = "Run"
		return
	if is_running():
		OS.kill(process_id)
	_read_output()
	_close_output()
	process_id = -1
	_set_running(false)


## Ejecuta el proyecto desde su escena principal (run/main_scene, la pantalla de título).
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

	_start("")


## Ejecuta una escena concreta del proyecto (ruta res:// o relativa al proyecto).
func run_scene(scene_path: String) -> void:
	if NovaProject.path_project.is_empty():
		_show_message("No hay un proyecto abierto.")
		return
	if not scene_path.begins_with("res://"):
		scene_path = "res://" + scene_path.trim_prefix("/")
	if not FileAccess.file_exists(NovaProject.path_project.path_join(scene_path.trim_prefix("res://"))):
		_show_message("No existe la escena:\n%s" % scene_path)
		return
	_start(scene_path)


## Ejecuta una escena ("" = la principal) de otro proyecto, como el sandbox de la plantilla.
func run_in(project: String, scene_path: String = "") -> void:
	if not FileAccess.file_exists(project.path_join("project.godot")):
		_show_message("No hay un proyecto en:\n%s" % project)
		return
	if not scene_path.is_empty() and not scene_path.begins_with("res://"):
		scene_path = "res://" + scene_path.trim_prefix("/")
	_start(scene_path, project)


func _start(scene_path: String, project: String = "") -> void:
	if is_busy():
		stop()

	running_scene = scene_path
	running_project = project
	if project.is_empty():
		project = NovaProject.path_project
	# El sandbox de la plantilla siempre con lo último de Nova.
	if project == NovaSandbox.path():
		print(NovaSandbox.describe(NovaSandbox.sync()))
	var executable: String = find_executable()

	if executable.is_empty():
		_choose_executable(true)   # al elegirlo, vuelve a _start(running_scene, running_project)
		return

	# Guarda lo pendiente (p. ej. el layout abierto) antes de ejecutar
	get_tree().call_group("nova_savable", "save_if_dirty")

	if not import_before_run:
		_launch(executable, project, scene_path)
		return

	if _import_thread != null:
		_import_thread.wait_to_finish()
	_importing = true
	button.text = "Importando…"
	set_process(true)
	state_changed.emit(true)
	_import_thread = Thread.new()
	_import_thread.start(_import_project.bind(executable, project, scene_path))


## (Hilo) importa los recursos del proyecto y vuelve al hilo principal.
func _import_project(executable: String, project: String, scene_path: String) -> void:
	var output: Array = []
	var code := OS.execute(executable, PackedStringArray(["--headless", "--import", "--path", project]), output, true)
	_on_import_done.call_deferred(code, executable, project, scene_path)


func _on_import_done(code: int, executable: String, project: String, scene_path: String) -> void:
	if _import_thread != null:
		_import_thread.wait_to_finish()
		_import_thread = null
	if not _importing:
		_set_running(false)   # se paró mientras importaba
		return
	_importing = false
	if code != 0:
		push_warning("La importación del proyecto terminó con código %d; se ejecuta igualmente." % code)
	_launch(executable, project, scene_path)


func _launch(executable: String, project: String, scene_path: String) -> void:
	var args := PackedStringArray(["--path", project])
	if not scene_path.is_empty():
		args.append(scene_path)
	args.append_array(extra_args)

	if capture_output:
		var piped := OS.execute_with_pipe(executable, args, false)
		process_id = int(piped.get("pid", -1))
		_stdio = piped.get("stdio")
		_stderr = piped.get("stderr")
	else:
		process_id = OS.create_process(executable, args)

	if process_id <= 0:
		_set_running(false)
		_show_message("No se pudo ejecutar:\n%s" % executable)
		return

	_set_running(true)
	launched.emit(process_id)


## (capture_output) Lo que el juego haya escrito desde la última vez. Las tuberías no bloquean y
## hay que vaciarlas siempre: si se llenan, el juego se queda parado al escribir.
func _read_output() -> void:
	for pipe: FileAccess in [_stdio, _stderr]:
		if pipe == null or not pipe.is_open():
			continue
		var chunk := pipe.get_buffer(65536)
		while chunk.size() > 0:
			output_received.emit(chunk.get_string_from_utf8(), pipe == _stderr)
			chunk = pipe.get_buffer(65536)


func _close_output() -> void:
	for pipe: FileAccess in [_stdio, _stderr]:
		if pipe != null and pipe.is_open():
			pipe.close()
	_stdio = null
	_stderr = null


func _has_main_scene() -> bool:
	var text: String = FileAccess.get_file_as_string(NovaProject.path_project.path_join("project.godot"))
	return text.contains("run/main_scene=")


func _set_running(running: bool) -> void:
	button.text = "Stop" if running else "Run"
	button.theme_type_variation = NovaEstilo.BOTON_PELIGRO if running else NovaEstilo.BOTON_PRIMARIO
	set_process(running)
	if not running:
		running_scene = ""
	state_changed.emit(running)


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
					_start(running_scene, running_project)
		)

	file_dialog.set_meta("run_after", run_after)

	if not run_after:
		file_dialog.remove_meta("run_after")

	file_dialog.popup_centered(Vector2i(900, 600))


func _show_message(text: String) -> void:
	message_dialog.dialog_text = text
	message_dialog.popup_centered()
