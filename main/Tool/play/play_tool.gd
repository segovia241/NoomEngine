extends Control
class_name PlayTool

## Pestaña «Jugar»: el juego entero dentro de la ventana de Nova (docs/JUGAR_EN_NOVA.md).
##
## Godot 4 no deja meter la ventana de otro proceso dentro de la nuestra desde GDScript (la pestaña
## Game del editor usa DisplayServer.embed_process, que no está expuesto), y otro proyecto no se
## puede cargar en este proceso (cada uno tiene su res://). Así que el juego se lanza aparte, con su
## ventana escondida, y se comunica por TCP local:
##   - Nova abre un TCPServer en 127.0.0.1 (puerto libre) y lanza el juego con
##     `-- --nova-embed=<puerto>:<token>` usando un ProjectRunner propio (`global = false`): la misma
##     importación previa, sincronización del sandbox y ejecutable que el botón Run;
##   - el autoload NovaEmbed del juego (addons/nova_embed) se conecta, manda cada fotograma y recibe
##     la entrada y las órdenes (nova_embed_protocol.gd);
##   - aquí se pinta en una NovaGameView (escala entera o ajustada, nearest) y se le reenvía la
##     entrada mientras tiene el foco.
## La salida del juego (stdout/stderr) va a la consola plegable de abajo. Al cerrar la pestaña,
## Nova o cambiar de proyecto, el juego se para.

const Protocol := preload("res://addons/nova_embed/nova_embed_protocol.gd")
const EMBED_SCRIPT := "addons/nova_embed/nova_embed.gd"
const MAIN_SCENE_LABEL := "Escena principal (pantalla de título)"
const SPEEDS: Array[float] = [0.25, 0.5, 1.0, 2.0, 4.0]
## Líneas de consola que se guardan.
const MAX_CONSOLE_CHARS := 200000

enum State { STOPPED, STARTING, PLAYING }

var runner: ProjectRunner
var view: NovaGameView
var run_button: Button
var stop_button: Button
var restart_button: Button
var scene_option: OptionButton
var sandbox_check: CheckButton
var pause_button: Button
var reload_button: Button
var mute_button: Button
var speed_option: OptionButton
var integer_check: CheckButton
var window_button: Button
var status_label: Label
var stats_label: Label
var console_toggle: Button
var console_box: VBoxContainer
var console: TextEdit
var install_dialog: ConfirmationDialog

## Argumentos de motor añadidos al juego (antes del «--»). Para las pruebas.
var extra_engine_args := PackedStringArray()
## Opciones del lado del juego (después del «--»), p. ej. --nova-embed-compress=zstd.
var extra_embed_args := PackedStringArray()

var state := State.STOPPED
var server: TCPServer
var peer: StreamPeerTCP
var token := ""
var port := 0
var muted := false
var speed := 1.0
var paused := false
## Último HELLO e INFO del juego.
var hello := {}
var info := {}
## Proyecto y escena con los que se lanzó.
var launched_project := ""
var launched_scene := ""
## Opciones de «probar desde aquí» con las que se lanzó (vacío = arranque normal).
var launched_inicio := PackedStringArray()
var _pendiente_escena := ""
var _pendiente_inicio := PackedStringArray()
var _launched_nova_project := ""

var _reader: Protocol.Reader
var _scenes: Array[String] = []
## Estadísticas: fotogramas recibidos en el último segundo, retraso medio (ms) y viaje de ida y vuelta.
var frames_received := 0
var fps := 0.0
var latency_ms := 0.0
var rtt_ms := 0.0
var _fps_count := 0
var _fps_t0 := 0
var _last_ping := 0
var _decode_us := 0.0
var _refocus_frames := 0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	runner = ProjectRunner.new()
	runner.global = false
	runner.capture_output = true
	add_child(runner)
	runner.state_changed.connect(_on_runner_state)
	runner.output_received.connect(_on_output)
	runner.launched.connect(func(pid: int) -> void:
		_log("[Nova] Juego lanzado (pid %d); esperando a que se conecte…\n" % pid, false))
	_build_ui()
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			sandbox_check.set_pressed_no_signal(SceneRunnerTool.sandbox_enabled())
			refresh_scenes()
			if state == State.PLAYING:
				view.grab_focus.call_deferred()
	)
	refresh_scenes.call_deferred()
	_update_ui()


func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 8)
	add_child(root)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	root.add_child(bar)
	run_button = _button(bar, "Ejecutar", "Lanza el juego y lo muestra aquí (importa el proyecto antes)", run)
	stop_button = _button(bar, "Parar", "Cierra el juego", stop)
	restart_button = _button(bar, "Reiniciar", "Cierra el juego y lo vuelve a lanzar", restart)
	run_button.theme_type_variation = NovaEstilo.BOTON_PRIMARIO
	scene_option = OptionButton.new()
	scene_option.tooltip_text = "Escena con la que empieza el juego"
	scene_option.custom_minimum_size.x = 260
	scene_option.focus_mode = Control.FOCUS_NONE
	bar.add_child(scene_option)
	sandbox_check = CheckButton.new()
	sandbox_check.text = "Sandbox de la plantilla"
	sandbox_check.focus_mode = Control.FOCUS_NONE
	sandbox_check.tooltip_text = "Jugar en el proyecto de pruebas (.sandbox/), puesto al día con lo último de Nova antes de cada ejecución. Es el mismo interruptor que el de la pestaña Escenas."
	sandbox_check.button_pressed = SceneRunnerTool.sandbox_enabled()
	sandbox_check.toggled.connect(func(on: bool) -> void:
		SceneRunnerTool.set_sandbox_enabled(on)
		refresh_scenes())
	bar.add_child(sandbox_check)
	bar.add_child(VSeparator.new())
	pause_button = _button(bar, "Pausa", "Pausa el juego (get_tree().paused)", func() -> void:
		send_control({"cmd": "pause", "on": not paused}))
	reload_button = _button(bar, "Recargar escena", "Vuelve a cargar la escena actual del juego sin cerrarlo", func() -> void:
		send_control({"cmd": "restart"}))
	mute_button = _button(bar, "Silenciar", "Silencia el audio del juego", func() -> void:
		muted = not muted
		send_control({"cmd": "mute", "on": muted})
		_update_ui())
	speed_option = OptionButton.new()
	speed_option.focus_mode = Control.FOCUS_NONE
	speed_option.tooltip_text = "Velocidad del juego (Engine.time_scale)"
	for s in SPEEDS:
		speed_option.add_item("x%s" % str(s))
	speed_option.select(SPEEDS.find(1.0))
	speed_option.item_selected.connect(func(i: int) -> void:
		speed = SPEEDS[i]
		send_control({"cmd": "speed", "value": speed}))
	bar.add_child(speed_option)
	integer_check = CheckButton.new()
	integer_check.text = "Escala entera"
	integer_check.focus_mode = Control.FOCUS_NONE
	integer_check.button_pressed = true
	integer_check.tooltip_text = "Escalar el juego por enteros (2x, 3x...) o ajustarlo a la vista"
	integer_check.toggled.connect(func(on: bool) -> void:
		view.integer_scale = on
		view.queue_redraw())
	bar.add_child(integer_check)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(spacer)
	window_button = _button(bar, "Ventana aparte", "Jugar como siempre, en su propia ventana (el botón Run de arriba)", open_in_window)

	var status_bar := HBoxContainer.new()
	root.add_child(status_bar)
	status_label = Label.new()
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.theme_type_variation = NovaEstilo.TEXTO_ESTADO
	status_label.clip_text = true
	status_bar.add_child(status_label)
	stats_label = Label.new()
	stats_label.theme_type_variation = NovaEstilo.TEXTO_PEQUENO
	status_bar.add_child(stats_label)

	view = NovaGameView.new()
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	view.input_forwarded.connect(func(d: Dictionary) -> void: _send(Protocol.dict_packet(Protocol.EVENT, d)))
	view.released.connect(func() -> void: send_control({"cmd": "release_all"}))
	root.add_child(view)

	var console_bar := HBoxContainer.new()
	root.add_child(console_bar)
	console_toggle = Button.new()
	console_toggle.text = "▸ Consola del juego"
	console_toggle.theme_type_variation = NovaEstilo.BOTON_PLANO
	console_toggle.focus_mode = Control.FOCUS_NONE
	console_toggle.pressed.connect(func() -> void:
		console_box.visible = not console_box.visible
		console_toggle.text = ("▾" if console_box.visible else "▸") + " Consola del juego")
	console_bar.add_child(console_toggle)
	var clear_button := Button.new()
	clear_button.text = "Limpiar"
	clear_button.theme_type_variation = NovaEstilo.BOTON_PLANO
	clear_button.focus_mode = Control.FOCUS_NONE
	clear_button.pressed.connect(func() -> void: console.text = "")
	console_bar.add_child(clear_button)
	console_box = VBoxContainer.new()
	console_box.visible = false
	root.add_child(console_box)
	console = TextEdit.new()
	console.editable = false
	console.custom_minimum_size.y = 180
	console.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	console.theme_type_variation = NovaEstilo.CONSOLA
	console_box.add_child(console)

	install_dialog = ConfirmationDialog.new()
	install_dialog.title = "Jugar en Nova"
	install_dialog.ok_button_text = "Instalar"
	install_dialog.confirmed.connect(func() -> void:
		var err := install_addon(NovaProject.path_project)
		if err != OK:
			_set_status("No se pudo instalar el addon (%s)." % error_string(err))
			return
		_lanzar(_pendiente_escena, _pendiente_inicio))
	add_child(install_dialog)


func _button(parent: Control, text: String, tip: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.tooltip_text = tip
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(callback)
	parent.add_child(b)
	return b


## Proyecto con el que se juega: el sandbox (si está activado) o el abierto en Nova.
func project_root() -> String:
	return NovaSandbox.path() if SceneRunnerTool.sandbox_enabled() else NovaProject.path_project


func refresh_scenes() -> void:
	var keep := selected_scene()
	scene_option.clear()
	scene_option.add_item(MAIN_SCENE_LABEL)
	scene_option.set_item_metadata(0, "")
	_scenes.clear()
	var project := project_root()
	if not project.is_empty() and DirAccess.dir_exists_absolute(project):
		_scenes = SceneRunnerTool.list_scenes(project)
		_scenes.sort()
	# Primero las de la plantilla, con su nombre; luego todas.
	for entry in SceneRunnerTool.TEMPLATE_SCENES:
		if entry["path"] in _scenes:
			scene_option.add_item("%s (%s)" % [entry["title"], String(entry["path"]).get_file()])
			scene_option.set_item_metadata(scene_option.item_count - 1, entry["path"])
	if not _scenes.is_empty():
		scene_option.add_separator()
	for path in _scenes:
		scene_option.add_item(path.trim_prefix("res://"))
		scene_option.set_item_metadata(scene_option.item_count - 1, path)
	select_scene(keep)


## Escena elegida ("" = la principal).
func selected_scene() -> String:
	if scene_option == null or scene_option.selected < 0:
		return ""
	var m: Variant = scene_option.get_item_metadata(scene_option.selected)
	return String(m) if m != null else ""


func select_scene(path: String) -> void:
	for i in scene_option.item_count:
		if not scene_option.is_item_separator(i) and String(scene_option.get_item_metadata(i)) == path:
			scene_option.select(i)
			return
	scene_option.select(0)


## ¿El proyecto tiene el addon y su autoload? (los proyectos creados antes de «Jugar» no).
static func has_addon(project: String) -> bool:
	if not FileAccess.file_exists(project.path_join(EMBED_SCRIPT)):
		return false
	return FileAccess.get_file_as_string(project.path_join("project.godot")).contains("NovaEmbed=")


## Copia addons/nova_embed al proyecto y añade el autoload NovaEmbed a su project.godot.
static func install_addon(project: String) -> Error:
	var dst_dir := project.path_join("addons/nova_embed")
	DirAccess.make_dir_recursive_absolute(dst_dir)
	for f in DirAccess.get_files_at("res://addons/nova_embed"):
		if f.get_extension() in ["gd", "uid"]:
			var bytes := FileAccess.get_file_as_bytes("res://addons/nova_embed".path_join(f))
			var out := FileAccess.open(dst_dir.path_join(f), FileAccess.WRITE)
			if out == null:
				return FileAccess.get_open_error()
			out.store_buffer(bytes)
			out.close()
	var godot_file := project.path_join("project.godot")
	var text := FileAccess.get_file_as_string(godot_file)
	if text.is_empty():
		return ERR_FILE_NOT_FOUND
	if not text.contains("NovaEmbed="):
		var line := 'NovaEmbed="*res://addons/nova_embed/nova_embed.gd"'
		if text.contains("[autoload]"):
			text = text.replace("[autoload]\n", "[autoload]\n\n" + line + "\n")
		else:
			text += "\n[autoload]\n\n" + line + "\n"
		var f := FileAccess.open(godot_file, FileAccess.WRITE)
		if f == null:
			return FileAccess.get_open_error()
		f.store_string(text)
		f.close()
	return OK


# ---------------------------------------------------------------------------
# Ejecutar / parar
# ---------------------------------------------------------------------------

func is_active() -> bool:
	return state != State.STOPPED


## Lanza el juego (la escena elegida) dentro de la pestaña.
func run() -> void:
	_lanzar(selected_scene(), PackedStringArray())


## Lanza `scene` ("" = la principal) con `inicio` (opciones del juego de «probar desde aquí»).
func _lanzar(scene: String, inicio: PackedStringArray) -> void:
	if is_active():
		stop()
	var sandbox := SceneRunnerTool.sandbox_enabled()
	var project := project_root()
	if project.is_empty():
		_set_status("No hay un proyecto abierto.")
		return
	# El sandbox se pone al día al lanzar (lleva el addon); un proyecto antiguo puede no tenerlo.
	if not sandbox and not has_addon(project):
		_pendiente_escena = scene
		_pendiente_inicio = inicio
		install_dialog.dialog_text = ("Este proyecto no tiene el addon «Jugar en Nova» (addons/nova_embed y el "
			+ "autoload NovaEmbed): se creó antes de que existiera.\n\n¿Instalarlo? Sin --nova-embed no hace nada, "
			+ "así que el juego sigue igual al jugarlo fuera de Nova.")
		install_dialog.popup_centered()
		return
	if not _listen():
		return
	launched_project = project
	launched_scene = scene
	launched_inicio = inicio
	_launched_nova_project = NovaProject.path_project
	var args := PackedStringArray(extra_engine_args)
	args.append_array(window_args())
	args.append("--")
	args.append("%s%d:%s" % [Protocol.ARG, port, token])
	args.append_array(extra_embed_args)
	args.append_array(inicio)
	runner.extra_args = args
	_set_state(State.STARTING)
	_set_status("Importando y lanzando %s…" % (launched_scene if not launched_scene.is_empty() else "la escena principal"))
	_log("\n[Nova] ---- %s %s %s ----\n" % [project, launched_scene, " ".join(inicio)], false)
	runner.run_in(project, launched_scene)


# ---------------------------------------------------------------------------
# Probar desde aquí (editor de mapas, Ctrl+F5)
# ---------------------------------------------------------------------------

## «Probar desde aquí»: lanza el juego directamente en el mapa `ruta_res` (escena res:// del
## proyecto con el que se juega: el sandbox si está activado), con el jugador en `casilla` mirando
## a `direccion` (RpgConst: 1 sur, 2 norte, 3 oeste, 4 este). Sin título ni presentación, y con una
## partida de depuración (la guardada o un equipo de prueba): lo hace RpgInicioDepuracion en el
## juego, que lee el argumento `--nova-inicio=<ruta_res>@<x>,<y>,<dir>`. Dentro de la pestaña (y la
## enseña) o, con `ventana_aparte`, en su ventana con el Run de la barra superior. Si el juego ya
## estaba en marcha, se relanza.
func jugar_mapa(ruta_res: String, casilla: Vector2i, direccion: int = RpgConst.DIR_SOUTH, ventana_aparte := false) -> Error:
	if not ruta_res.begins_with("res://"):
		ruta_res = "res://" + ruta_res.trim_prefix("/")
	var project := project_root()
	if project.is_empty():
		_set_status("No hay un proyecto abierto.")
		return ERR_UNCONFIGURED
	if not FileAccess.file_exists(project.path_join(ruta_res.trim_prefix("res://"))):
		_set_status("No existe el mapa %s en %s." % [ruta_res, project])
		return ERR_FILE_NOT_FOUND
	var inicio := PackedStringArray([RpgInicioDepuracion.argumento(ruta_res, casilla, direccion)])
	if ventana_aparte:
		return _jugar_en_ventana(project, ruta_res, inicio)
	abrir_pestana(self)
	refresh_scenes()
	select_scene(ruta_res)
	_lanzar(ruta_res, inicio)
	_set_status("Probando %s desde (%d, %d)…" % [ruta_res, casilla.x, casilla.y])
	return OK


## En su ventana, con el Run de la barra superior: sus extra_args llevan la petición solo en este
## lanzamiento (se devuelven a como estaban al arrancar el juego o si se para antes).
func _jugar_en_ventana(project: String, scene: String, inicio: PackedStringArray) -> Error:
	var r := ProjectRunner.find(get_tree())
	if r == null:
		_set_status("No se encontró el botón Run de Nova.")
		return ERR_UNAVAILABLE
	var previos := PackedStringArray(r.extra_args)
	var args := PackedStringArray(previos)
	if not args.has("--"):
		args.append("--")
	args.append_array(inicio)
	r.extra_args = args
	var restaurar := func() -> void:
		if r.extra_args == args:
			r.extra_args = previos
	r.launched.connect(func(_pid: int) -> void: restaurar.call(), CONNECT_ONE_SHOT)
	var al_parar: Array[Callable] = []
	al_parar.append(func(running: bool) -> void:
		if not running:
			restaurar.call()
			if r.state_changed.is_connected(al_parar[0]):
				r.state_changed.disconnect(al_parar[0]))
	r.state_changed.connect(al_parar[0])
	r.run_in(project, scene)
	return OK


## Atajo para el editor de mapas: abre la pestaña «Jugar» (desde cualquier nodo de las herramientas
## de Nova) y llama a su jugar_mapa.
static func probar_mapa(desde: Node, ruta_res: String, casilla: Vector2i, direccion: int = RpgConst.DIR_SOUTH, ventana_aparte := false) -> Error:
	var play := abrir_pestana(desde)
	if play == null:
		push_warning("PlayTool.probar_mapa: no se encontró la pestaña Jugar")
		return ERR_UNAVAILABLE
	return play.jugar_mapa(ruta_res, casilla, direccion, ventana_aparte)


## «Probar aquí» del editor de mapas 3D: lanza directamente la escena del mapa 3D `ruta_res`
## (scenes/maps3d/…, Mapa3DBW2) con el jugador en `casilla` (-1, -1 = la llegada del mapa) mirando a
## `direccion`; el juego lo lee del argumento `--nova-mapa3d=<x>,<z>,<dir>` (Mapa3DBW2.inicio_pedido).
func jugar_mapa_3d(ruta_res: String, casilla: Vector2i, direccion: int = RpgConst.DIR_SOUTH, ventana_aparte := false) -> Error:
	var project := project_root()
	if project.is_empty():
		_set_status("No hay un proyecto abierto.")
		return ERR_UNCONFIGURED
	if not FileAccess.file_exists(project.path_join(ruta_res.trim_prefix("res://"))):
		_set_status("No existe el mapa %s en %s." % [ruta_res, project])
		return ERR_FILE_NOT_FOUND
	var inicio := PackedStringArray()
	if casilla.x >= 0:
		inicio.append("--nova-mapa3d=%d,%d,%d" % [casilla.x, casilla.y, direccion])
	if ventana_aparte:
		return _jugar_en_ventana(project, ruta_res, inicio)
	abrir_pestana(self)
	refresh_scenes()
	select_scene(ruta_res)
	_lanzar(ruta_res, inicio)
	_set_status("Probando %s…" % ruta_res)
	return OK


static func probar_mapa_3d(desde: Node, ruta_res: String, casilla: Vector2i, direccion: int = RpgConst.DIR_SOUTH, ventana_aparte := false) -> Error:
	var play := abrir_pestana(desde)
	if play == null:
		push_warning("PlayTool.probar_mapa_3d: no se encontró la pestaña Jugar")
		return ERR_UNAVAILABLE
	return play.jugar_mapa_3d(ruta_res, casilla, direccion, ventana_aparte)


## Enseña la pestaña «Jugar» de las herramientas (la crea si hacía falta) y devuelve su PlayTool
## (o null si `desde` no está bajo las herramientas de Nova).
static func abrir_pestana(desde: Node) -> PlayTool:
	if desde == null or not desde.is_inside_tree():
		return null
	var tm := _tool_manager(desde)
	if tm == null:
		return desde as PlayTool
	for i in tm.tools.size():
		var data := tm.tools[i]
		if data == null or data.scene == null:
			continue
		if not (tm.tool_instances[i] is PlayTool or data.scene.resource_path.ends_with("play/PlayTool.tscn") or data.title == "Jugar"):
			continue
		var tab := tm.tab_tool_indices.find(i)
		if tab >= 0 and tm.tab_bar_manager_tool.current_tab != tab:
			tm.tab_bar_manager_tool.current_tab = tab
		elif tm.current_tool_index != i:
			tm.open_tool(i)
		return tm.tool_instances[i] as PlayTool
	return desde as PlayTool


static func _tool_manager(desde: Node) -> ToolManager:
	var n := desde
	while n != null:
		if n is ToolManager:
			return n
		n = n.get_parent()
	return _buscar_tool_manager(desde.get_tree().root)


static func _buscar_tool_manager(n: Node) -> ToolManager:
	if n is ToolManager:
		return n
	for c in n.get_children():
		var t := _buscar_tool_manager(c)
		if t != null:
			return t
	return null


## Argumentos de motor para que la ventana real del juego no estorbe (además, el juego la esconde).
##   - En Linux con X11 o XWayland (DISPLAY): --display-driver x11. En X11 la ventana minimizada se
##     puede seguir dibujando a mano (force_draw); en Wayland nativo no hay forma de saber si está
##     minimizada ni de colocarla.
##   - --resolution 64x64: la ventana nace pequeña (antes de que el juego la minimice no se ve más que
##     un cuadrado un instante). El juego lee igualmente su viewport a la resolución base.
static func window_args() -> PackedStringArray:
	var args := PackedStringArray()
	if OS.get_name() in ["Linux", "FreeBSD", "NetBSD", "OpenBSD", "BSD"] and not OS.get_environment("DISPLAY").is_empty():
		args.append_array(["--display-driver", "x11"])
	args.append_array(["--resolution", "64x64"])
	return args


func _listen() -> bool:
	_close_server()
	server = TCPServer.new()
	var err := server.listen(0, "127.0.0.1")
	if err != OK:
		_set_status("No se pudo abrir el puerto local para el juego (%s)." % error_string(err))
		server = null
		return false
	port = server.get_local_port()
	var crypto := Crypto.new()
	token = crypto.generate_random_bytes(12).hex_encode()
	_reader = Protocol.Reader.new()
	return true


## Para el juego (le pide salir y, si sigue, lo mata).
func stop() -> void:
	if peer != null and peer.get_status() == StreamPeerTCP.STATUS_CONNECTED:
		send_control({"cmd": "quit"})
		peer.poll()
	_close_server()
	_set_state(State.STOPPED)
	runner.stop()
	_set_status("Parado.")


func restart() -> void:
	if not is_active():
		run()
		return
	var was := launched_scene
	var inicio := launched_inicio
	stop()
	select_scene(was)
	_lanzar(was, inicio)


## Jugar en ventana aparte con el Run de siempre (el de la barra superior).
func open_in_window() -> void:
	var r := ProjectRunner.find(get_tree())
	if r == null:
		_set_status("No se encontró el botón Run de Nova.")
		return
	r.run_in(project_root(), selected_scene())


func _close_server() -> void:
	if peer != null:
		peer.disconnect_from_host()
	peer = null
	if server != null:
		server.stop()
	server = null
	hello = {}
	info = {}
	view.forwarding = false


func _on_runner_state(running: bool) -> void:
	if not running and is_active():
		_log("[Nova] El juego se ha cerrado.\n", false)
		_close_server()
		_set_state(State.STOPPED)
		_set_status("El juego se ha cerrado.")


func _exit_tree() -> void:
	if is_active():
		stop()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE:
		if runner != null and is_instance_valid(runner) and runner.is_running():
			OS.kill(runner.process_id)


# ---------------------------------------------------------------------------
# Conexión con el juego
# ---------------------------------------------------------------------------

func send_control(data: Dictionary) -> void:
	_send(Protocol.dict_packet(Protocol.CONTROL, data))


func _send(bytes: PackedByteArray) -> void:
	if peer != null and peer.get_status() == StreamPeerTCP.STATUS_CONNECTED and not hello.is_empty():
		peer.put_data(bytes)


func _process(_delta: float) -> void:
	if state == State.STOPPED:
		return
	# Cambio de proyecto en Nova: el juego de otro proyecto no sigue.
	if NovaProject.path_project != _launched_nova_project:
		stop()
		return
	if server != null and server.is_connection_available():
		var incoming := server.take_connection()
		if peer == null:
			peer = incoming
			peer.set_no_delay(true)
		else:
			incoming.disconnect_from_host()   # solo un juego por pestaña
	if peer == null:
		return
	peer.poll()
	if peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
		if not hello.is_empty():
			_set_status("El juego ha cortado la conexión.")
			view.forwarding = false
		return
	var available := peer.get_available_bytes()
	if available > 0:
		var got := peer.get_partial_data(available)
		if got[0] == OK:
			_reader.feed(got[1])
	_handle_packets()
	_update_stats()
	if _refocus_frames > 0:
		_refocus_frames -= 1
		if _refocus_frames % 15 == 0:
			_take_focus_back()


func _handle_packets() -> void:
	var last_frame := PackedByteArray()
	var frames := 0
	while true:
		var p := _reader.next()
		if p.is_empty():
			break
		match int(p[0]):
			Protocol.HELLO:
				var d := Protocol.to_dict(p[1])
				if String(d.get("token", "")) != token:
					_log("[Nova] Conexión rechazada: token incorrecto.\n", true)
					peer.disconnect_from_host()
					peer = null
					return
				hello = d
				view.forwarding = true
				_set_state(State.PLAYING)
				_set_status("Jugando: %s (%dx%d). Clic en la imagen para darle el foco." % [
					d.get("scene", ""), d.get("width", 0), d.get("height", 0)])
				if muted:
					send_control({"cmd": "mute", "on": true})
				if speed != 1.0:
					send_control({"cmd": "speed", "value": speed})
				# La ventana del juego puede haberse llevado el foco al nacer: se recupera.
				_refocus_frames = 60
				_take_focus_back()
			Protocol.FRAME:
				last_frame = p[1]
				frames += 1
			Protocol.INFO:
				var d := Protocol.to_dict(p[1])
				info.merge(d, true)
				paused = bool(info.get("paused", false))
				if d.has("pong"):
					rtt_ms = (Time.get_unix_time_from_system() - float(d["pong"])) * 1000.0
				_update_ui()
	if peer == null or hello.is_empty():
		return
	# Solo se descomprime y pinta el último; se confirman todos (el juego no manda más de 2 sin confirmar).
	if frames > 0:
		var t0 := Time.get_ticks_usec()
		var frame := Protocol.decode_frame(last_frame)
		if not frame.is_empty():
			view.show_frame(frame)
			frames_received += 1
			_fps_count += 1
			var lat := (Time.get_unix_time_from_system() - float(frame["time"])) * 1000.0
			latency_ms = lat if latency_ms == 0.0 else latency_ms * 0.9 + lat * 0.1
		var dt := float(Time.get_ticks_usec() - t0)
		_decode_us = dt if _decode_us == 0.0 else _decode_us * 0.9 + dt * 0.1
		for i in frames:
			send_control({"cmd": "ack"})


func _take_focus_back() -> void:
	if not is_visible_in_tree():
		return
	var w := get_window()
	if DisplayServer.get_name() != "headless" and not w.has_focus():
		w.grab_focus()
	view.grab_focus()


func _update_stats() -> void:
	var now := Time.get_ticks_msec()
	if now - _fps_t0 >= 1000:
		fps = _fps_count * 1000.0 / float(now - _fps_t0)
		_fps_count = 0
		_fps_t0 = now
		stats_label.text = "%.0f fps en Nova · juego %s fps · retraso %.0f ms · ida y vuelta %.0f ms · captura %.1f ms · pintado %.1f ms" % [
			fps, str(info.get("fps", "?")), latency_ms, rtt_ms, float(info.get("capture_us", 0)) / 1000.0, _decode_us / 1000.0]
	if now - _last_ping >= 1000:
		_last_ping = now
		send_control({"cmd": "ping", "t": Time.get_unix_time_from_system()})


func _on_output(text: String, is_error: bool) -> void:
	_log(text, is_error)


func _log(text: String, _is_error: bool) -> void:
	if console == null:
		return
	console.text += text
	if console.text.length() > MAX_CONSOLE_CHARS:
		console.text = console.text.substr(console.text.length() - MAX_CONSOLE_CHARS / 2)
	console.scroll_vertical = console.get_line_count()


func _set_state(s: State) -> void:
	state = s
	if s == State.STOPPED:
		view.forwarding = false
		view.clear()
		paused = false
		fps = 0.0
		latency_ms = 0.0
		rtt_ms = 0.0
		stats_label.text = ""
	_update_ui()


func _set_status(text: String) -> void:
	status_label.text = text


func _update_ui() -> void:
	if run_button == null:
		return
	var playing := state == State.PLAYING
	run_button.disabled = false
	run_button.text = "Ejecutar" if state == State.STOPPED else "Ejecutar de nuevo"
	stop_button.disabled = state == State.STOPPED
	restart_button.disabled = state == State.STOPPED
	pause_button.disabled = not playing
	reload_button.disabled = not playing
	pause_button.text = "Seguir" if paused else "Pausa"
	mute_button.text = "Activar sonido" if muted else "Silenciar"
	view.placeholder = {
		State.STOPPED: "Pulsa «Ejecutar» para jugar aquí.",
		State.STARTING: "Importando y arrancando el juego…",
		State.PLAYING: "Esperando el primer fotograma…",
	}[state]
	view.queue_redraw()
