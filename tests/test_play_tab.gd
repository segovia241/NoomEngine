extends Node
## Pestaña «Jugar» (PlayTool) y addon nova_embed: el juego entero dentro de Nova.
##   - la pestaña existe y abre su herramienta;
##   - un proyecto nuevo lleva el addon y el autoload NovaEmbed;
##   - sin --nova-embed el addon se quita y no hace nada;
##   - con él: el juego (con su ventana real escondida) se conecta, Nova recibe fotogramas del tamaño
##     de la resolución base y con contenido, una tecla y un clic mandados desde Nova llegan al juego
##     (lo dice la sonda por stdout, que se recoge en la consola de la pestaña, y cambia de color),
##     y Parar mata el proceso;
##   - instalar el addon en un proyecto antiguo.
## Si no hay pantalla (ni DISPLAY ni WAYLAND_DISPLAY) el juego se lanza con --headless: no hay
## fotogramas que comprobar, pero sí la conexión, la entrada y Parar (y la prueba lo explica).
## Con NOVA_PLAY_BENCH=1 mide además los formatos y compresiones del protocolo.
##   godot --headless --path . res://tests/test_play_tab.tscn
var fails := 0

const PROBE_GD := """extends Node2D
## Sonda de test_play_tab: dibuja un fondo azul y un cuadro rojo (verde tras pulsar X) y escribe
## por stdout lo que le llega.
var rect: ColorRect

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.2, 0.6)
	bg.size = Vector2(640, 360)
	add_child(bg)
	rect = ColorRect.new()
	rect.color = Color.RED
	rect.position = Vector2(100, 100)
	rect.size = Vector2(100, 50)
	add_child(rect)
	# Algo que se mueve siempre (abajo): cada fotograma es distinto, para medir el ritmo sostenido.
	var mover := ColorRect.new()
	mover.name = "Mover"
	mover.color = Color.YELLOW
	mover.position = Vector2(0, 320)
	mover.size = Vector2(16, 16)
	add_child(mover)
	await get_tree().process_frame
	await get_tree().process_frame
	print("PROBE autoload=%s meta=%s" % [get_node_or_null("/root/NovaEmbed") != null, Engine.has_meta("nova_embed")])

func _process(_delta: float) -> void:
	var mover := get_node("Mover") as ColorRect
	mover.position.x = fmod(mover.position.x + 2.0, 624.0)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		print("PROBE_KEY %d" % event.physical_keycode)
		if event.physical_keycode == KEY_X:
			rect.color = Color.GREEN
	elif event is InputEventMouseButton and event.pressed:
		print("PROBE_CLICK %d,%d" % [roundi(event.position.x), roundi(event.position.y)])
"""
const PROBE_TSCN := """[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/zz_embed_probe.gd" id="1"]

[node name="Probe" type="Node2D"]
script = ExtResource("1")
"""
const PROBE_SCENE := "res://scenes/zz_embed_probe.tscn"


func check(c: bool, label: String) -> void:
	print(("  OK   " if c else "  FAIL ") + label)
	if not c:
		fails += 1


func _wait(cond: Callable, frames: int) -> bool:
	for i in frames:
		if cond.call():
			return true
		await get_tree().process_frame
	return cond.call()


func _sleep(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func _put(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _ready() -> void:
	var had_sandbox := SceneRunnerTool.sandbox_enabled()
	SceneRunnerTool.set_sandbox_enabled(false)
	var prev_project := NovaProject.path_project
	await _run()
	SceneRunnerTool.set_sandbox_enabled(had_sandbox)
	NovaProject.path_project = prev_project
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if fails == 0 else "FALLA", fails])
	get_tree().quit(0 if fails == 0 else 1)


func _run() -> void:
	# La pestaña.
	var tool: Control = load("res://main/Tool/Tool.tscn").instantiate()
	add_child(tool)
	await get_tree().process_frame
	var titles: Array = tool.tools.map(func(t: ToolData) -> String: return t.title)
	var tabs: Array = []
	for i in tool.tab_bar_manager_tool.tab_count:
		tabs.append(tool.tab_bar_manager_tool.get_tab_title(i))
	check(tabs.has("Jugar"), "pestaña «Jugar» (%s)" % [tabs])
	tool.tab_bar_manager_tool.current_tab = tabs.find("Jugar")
	await get_tree().process_frame
	var idx: int = titles.find("Jugar")
	var play: PlayTool = tool.tool_instances[idx] if idx >= 0 else null
	check(play != null and tool.current_tool_index == idx, "la pestaña abre PlayTool")
	if play == null:
		return

	# Proyecto nuevo desde la plantilla, con la sonda.
	var base := OS.get_temp_dir().path_join("nova_play_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	var proj := manager.project_path if manager.create_project(base, "Jugar") == OK else ""
	check(not proj.is_empty() and PlayTool.has_addon(proj), "el proyecto nuevo lleva addons/nova_embed y el autoload NovaEmbed")
	if proj.is_empty():
		return
	_put(proj.path_join("scenes/zz_embed_probe.gd"), PROBE_GD)
	_put(proj.path_join("scenes/zz_embed_probe.tscn"), PROBE_TSCN)
	NovaProject.path_project = proj
	play.refresh_scenes()
	play.select_scene(PROBE_SCENE)
	check(play.selected_scene() == PROBE_SCENE and play.scene_option.item_count > 3, "lista de escenas (%d) y escena elegida" % play.scene_option.item_count)

	await _test_embedded(play, proj)

	# Sin --nova-embed: el addon se quita solo (ya está importado de la ejecución anterior).
	var out: Array = []
	var exe := OS.get_executable_path()
	OS.execute("timeout", ["120", exe, "--headless", "--path", proj, PROBE_SCENE, "--quit-after", "30"], out, true)
	var text := "".join(out)
	check(text.contains("PROBE autoload=false meta=false"), "sin --nova-embed el addon no hace nada (%s)" % _probe_line(text))
	check(not text.contains("NovaEmbed:"), "sin --nova-embed no intenta conectar")

	# Proyecto antiguo, sin el addon: se instala.
	var old := base.path_join("antiguo")
	DirAccess.make_dir_recursive_absolute(old)
	_put(old.path_join("project.godot"), "config_version=5\n\n[application]\n\nconfig/name=\"Antiguo\"\n")
	check(not PlayTool.has_addon(old), "un proyecto sin el addon se detecta")
	check(PlayTool.install_addon(old) == OK and PlayTool.has_addon(old)
		and FileAccess.file_exists(old.path_join("addons/nova_embed/nova_embed_protocol.gd")), "y se le instala")

	tool.queue_free()
	await get_tree().process_frame
	OS.execute("rm", ["-rf", base])


func _probe_line(text: String) -> String:
	for line in text.split("\n"):
		if line.begins_with("PROBE "):
			return line
	return "sin línea de la sonda"


func _test_embedded(play: PlayTool, proj: String) -> void:
	var has_display := not OS.get_environment("DISPLAY").is_empty() or not OS.get_environment("WAYLAND_DISPLAY").is_empty()
	if not has_display:
		print("  (sin pantalla: el juego se lanza con --headless; no hay fotogramas que comprobar)")
		play.extra_engine_args = PackedStringArray(["--headless"])
	play.run()
	check(play.state == PlayTool.State.STARTING and play.runner._importing, "Ejecutar importa y arranca")
	var connected := await _wait(func() -> bool: return play.state == PlayTool.State.PLAYING, 60 * 240)
	check(connected, "el juego se conecta a Nova (HELLO con el token)")
	if not connected:
		print(play.console.text)
		play.stop()
		return
	var pid := play.runner.process_id
	check(int(play.hello.get("width", 0)) == 640 and int(play.hello.get("height", 0)) == 360,
		"resolución base del juego %sx%s" % [play.hello.get("width"), play.hello.get("height")])
	check(play.console.text.contains("NovaEmbed: jugando dentro de Nova"), "la salida del juego llega a la consola")

	var view := play.view
	if has_display:
		var got_frame := await _wait(func() -> bool: return view.texture != null, 60 * 20)
		if not got_frame:
			print("  (no llegan fotogramas: info del juego %s. Si can_draw es false y forced es 0, la ventana no"
				+ " dibuja; ¿pantalla bloqueada o sin compositor?)" % [play.info])
		check(got_frame, "llegan fotogramas")
		if got_frame:
			var img := view.image
			check(img.get_size() == Vector2i(640, 360), "fotograma de %s" % img.get_size())
			var bg := img.get_pixel(20, 20)
			var red := img.get_pixel(150, 125)
			check(bg.b > 0.5 and bg.r < 0.2, "con contenido: el fondo azul de la sonda (%s)" % bg)
			check(red.r > 0.9 and red.g < 0.1, "y el cuadro rojo (%s)" % red)
	# Tecla X desde Nova (por el viewport, como una pulsación de verdad sobre la vista con foco).
	view.grab_focus()
	await get_tree().process_frame
	var key := InputEventKey.new()
	key.physical_keycode = KEY_X
	key.keycode = KEY_X
	key.pressed = true
	get_viewport().push_input(key)
	var up := key.duplicate()
	up.pressed = false
	get_viewport().push_input(up)
	var key_ok := await _wait(func() -> bool: return play.console.text.contains("PROBE_KEY %d" % KEY_X), 60 * 10)
	check(key_ok, "la tecla X llega al juego (la sonda la escribe)")
	if has_display and view.texture != null:
		var green := await _wait(func() -> bool: return view.image.get_pixel(150, 125).g > 0.9, 60 * 5)
		check(green, "y se ve: el cuadro se pone verde en el fotograma")
	# Clic en el píxel (150, 125) del juego, desde la posición equivalente de la vista.
	if view.game_rect().size.x > 0:
		var r := view.game_rect()
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		click.position = view.get_global_transform() * (r.position + Vector2(150.2, 125.2) * r.size / Vector2(640, 360))
		click.global_position = click.position
		get_viewport().push_input(click, true)
		var click_ok := await _wait(func() -> bool: return play.console.text.contains("PROBE_CLICK 150,125"), 60 * 10)
		if not click_ok:
			print("  (consola: %s)" % [Array(play.console.text.split("\n")).filter(func(l: String) -> bool: return l.begins_with("PROBE"))])
		check(click_ok, "un clic en la vista llega al juego en sus coordenadas (150,125) (escala %.2f)" % (r.size.x / 640.0))
	# Órdenes de control: el juego las aplica y lo cuenta en su INFO.
	play.pause_button.pressed.emit()
	var paused_ok := await _wait(func() -> bool: return bool(play.info.get("paused", false)) and play.paused, 60 * 10)
	play.pause_button.pressed.emit()
	var resumed_ok := await _wait(func() -> bool: return not bool(play.info.get("paused", true)), 60 * 10)
	check(paused_ok and resumed_ok, "Pausa y Seguir")
	play.mute_button.pressed.emit()
	play.speed_option.item_selected.emit(PlayTool.SPEEDS.find(2.0))
	var ctl_ok := await _wait(func() -> bool: return bool(play.info.get("muted", false)) and is_equal_approx(float(play.info.get("speed", 1.0)), 2.0), 60 * 10)
	check(ctl_ok, "Silenciar y velocidad x2 (%s)" % [play.info])
	play.mute_button.pressed.emit()
	play.speed_option.item_selected.emit(PlayTool.SPEEDS.find(1.0))
	# Rendimiento (la sonda tiene algo que se mueve: todos los fotogramas son distintos).
	await _sleep(3.0)
	print("  · %s" % play.stats_label.text)
	print("  · info del juego: %s" % play.info)
	if OS.get_environment("NOVA_PLAY_BENCH") == "1" and has_display:
		await _bench(play)
	# Parar mata el proceso.
	pid = play.runner.process_id
	play.stop()
	var dead := await _wait(func() -> bool: return not ProjectRunner.pid_alive(pid), 60 * 5)
	check(dead and play.state == PlayTool.State.STOPPED, "Parar cierra el juego (pid %d)" % pid)
	# Cambiar de proyecto en Nova también lo para.
	play.run()
	await _wait(func() -> bool: return play.state == PlayTool.State.PLAYING, 60 * 240)
	pid = play.runner.process_id
	NovaProject.path_project = proj.get_base_dir().path_join("otro")
	var dead2 := await _wait(func() -> bool: return play.state == PlayTool.State.STOPPED and not ProjectRunner.pid_alive(pid), 60 * 10)
	check(pid > 0 and dead2, "al cambiar de proyecto se para el juego (pid %d)" % pid)
	NovaProject.path_project = proj


## Mide cada formato/compresión unos segundos (NOVA_PLAY_BENCH=1).
func _bench(play: PlayTool) -> void:
	for variant in [["rgb8", "none"], ["rgba8", "none"], ["rgb8", "fastlz"], ["rgb8", "zstd"], ["rgb8", "deflate"]]:
		play.stop()
		play.extra_embed_args = PackedStringArray(["--nova-embed-format=" + variant[0], "--nova-embed-compress=" + variant[1]])
		play.run()
		await _wait(func() -> bool: return play.state == PlayTool.State.PLAYING, 60 * 120)
		await _sleep(5.0)
		print("  BENCH %s/%s: %s · %s" % [variant[0], variant[1], play.stats_label.text, play.info])
	play.extra_embed_args = PackedStringArray()
