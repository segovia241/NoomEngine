extends Node
## «Probar desde aquí» (editor de mapas, paquete 2D; docs/EDITOR_MAPAS_DISENO.md, 3.6):
##   - RpgInicioDepuracion entiende la petición (`<ruta>@x,y,dir`) y rechaza las mal formadas;
##   - en un proyecto nuevo de la plantilla, el juego lanzado con `--nova-inicio=...` arranca en ese
##     mapa (sin título), con el jugador en esa casilla y mirando a esa dirección, ya antes de
##     _on_map_ready, y con la partida de depuración (equipo de prueba); lo comprueba una sonda
##     (autoload del proyecto) que lo escribe por stdout y en un archivo: emerald_town en (10, 8) y
##     map_test en (12, 10);
##   - sin petición arranca normal (casilla del .tscn, sin equipo); una petición para otro mapa o
##     fuera del mapa no mueve al jugador; la petición también llega por el archivo user:// (y se
##     borra);
##   - PlayTool.jugar_mapa arma los argumentos y lanza en la pestaña (el juego con --headless: lo
##     embebido ya lo prueba test_play_tab) y en ventana aparte (el Run global, cuyos extra_args
##     se devuelven a como estaban).
##   godot --headless --path . res://tests/test_editor_mapas_jugar.tscn
var fails := 0

const TOWN := "res://scenes/maps/emerald_town.tscn"
const TEST := "res://scenes/maps/map_test.tscn"
## Casillas del jugador en los .tscn de la plantilla (posición / 16).
const TOWN_DEFECTO := Vector2i(13, 3)
const TEST_DEFECTO := Vector2i(35, 19)

const SONDA_GD := """extends Node
## Sonda de test_editor_mapas_jugar: cuando el mapa está en marcha, escribe dónde está el jugador
## (stdout y res://zz_sonda.txt) y cierra el juego. Con --zz-guardar=<petición> la deja antes en el
## archivo user:// de RpgInicioDepuracion.

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--zz-guardar="):
			var p := RpgInicioDepuracion.analizar(a.substr(13))
			RpgInicioDepuracion.guardar(p["ruta"], p["casilla"], p["direccion"])
	var listo := 0
	for i in 1200:
		await get_tree().process_frame
		var m := get_tree().current_scene as RpgMap
		if m != null and m.player != null and m.message_box != null:
			listo += 1
			if listo >= 20:
				break
	var m := get_tree().current_scene
	var linea := "SONDA sin mapa (%s)" % [m.scene_file_path if m != null else "nada"]
	if m is RpgMap and m.player != null:
		var pd := PlayerData.current
		linea = "SONDA mapa=%s casilla=%d,%d dir=%d equipo=%d escape=%d,%d archivo=%s user=%s" % [
			m.scene_file_path, m.player.current_coords.x, m.player.current_coords.y, m.player.facing_direction,
			pd.party.size(), pd.escape_coords.x, pd.escape_coords.y,
			FileAccess.file_exists(RpgInicioDepuracion.ARCHIVO), OS.get_user_data_dir()]
	print(linea)
	var f := FileAccess.open("res://zz_sonda.txt", FileAccess.WRITE)
	if f != null:
		f.store_string(linea)
		f.close()
	get_tree().quit()
"""

var _exe := OS.get_executable_path()
var _proj := ""
var _user_dirs := {}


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


func _put(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _ready() -> void:
	var had_sandbox := SceneRunnerTool.sandbox_enabled()
	SceneRunnerTool.set_sandbox_enabled(false)
	var prev_project := NovaProject.path_project
	var base := OS.get_temp_dir().path_join("nova_probar_mapa_%d" % Time.get_ticks_usec())
	await _run(base)
	SceneRunnerTool.set_sandbox_enabled(had_sandbox)
	NovaProject.path_project = prev_project
	# Todo lo temporal: el proyecto (con su .godot) y la carpeta user:// del juego.
	OS.execute("rm", ["-rf", base])
	for d in _user_dirs:
		if String(d).contains("ZzProbarMapa"):
			OS.execute("rm", ["-rf", d])
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if fails == 0 else "FALLA", fails])
	get_tree().quit(0 if fails == 0 else 1)


func _run(base: String) -> void:
	_test_analizar()

	# Proyecto nuevo desde la plantilla, con la sonda de autoload.
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	var nombre := "ZzProbarMapa%d" % (Time.get_ticks_usec() % 1000000)
	_proj = manager.project_path if manager.create_project(base, nombre) == OK else ""
	check(not _proj.is_empty(), "proyecto nuevo de la plantilla")
	if _proj.is_empty():
		return
	_put(_proj.path_join("zz_sonda.gd"), SONDA_GD)
	var godot_file := _proj.path_join("project.godot")
	var text := FileAccess.get_file_as_string(godot_file)
	text = text.replace("[autoload]\n", "[autoload]\n\nZzSonda=\"*res://zz_sonda.gd\"\n") if text.contains("[autoload]") \
		else text + "\n[autoload]\n\nZzSonda=\"*res://zz_sonda.gd\"\n"
	_put(godot_file, text)
	var out: Array = []
	OS.execute("timeout", ["600", _exe, "--headless", "--import", "--path", _proj], out, true)
	check(FileAccess.file_exists(TOWN.replace("res://", _proj + "/")) and FileAccess.file_exists(TEST.replace("res://", _proj + "/")),
		"el proyecto tiene emerald_town y map_test")

	# El juego, lanzado directamente con la petición.
	var r := _jugar(TOWN, [RpgInicioDepuracion.argumento(TOWN, Vector2i(10, 8), RpgConst.DIR_NORTH)])
	check(r["mapa"] == TOWN and r["casilla"] == Vector2i(10, 8) and r["dir"] == RpgConst.DIR_NORTH,
		"emerald_town en (10, 8) mirando al norte (%s)" % r["linea"])
	check(r["equipo"] == 3 and r["salida"].contains("partida de depuración con el equipo de prueba"),
		"con la partida de depuración: equipo de prueba (%d)" % r["equipo"])
	check(r["salida"].contains("RpgInicioDepuracion: %s en (10, 8) mirando a 2" % TOWN), "el juego lo dice por consola")
	check(r["escape"] == Vector2i(10, 8), "ya colocado antes de _on_map_ready (la Cuerda Huida apunta ahí: %s)" % r["escape"])

	r = _jugar(TEST, [RpgInicioDepuracion.argumento(TEST, Vector2i(12, 10), RpgConst.DIR_WEST)])
	check(r["mapa"] == TEST and r["casilla"] == Vector2i(12, 10) and r["dir"] == RpgConst.DIR_WEST and r["equipo"] == 3,
		"map_test en (12, 10) mirando al oeste (%s)" % r["linea"])

	# Sin petición: como siempre.
	r = _jugar(TOWN, [])
	check(r["mapa"] == TOWN and r["casilla"] == TOWN_DEFECTO and r["equipo"] == 0 and not r["salida"].contains("RpgInicioDepuracion"),
		"sin petición arranca normal: casilla del .tscn %s, sin equipo (%s)" % [TOWN_DEFECTO, r["linea"]])
	# Petición para otro mapa: no lo toca.
	r = _jugar(TEST, [RpgInicioDepuracion.argumento(TOWN, Vector2i(10, 8))])
	check(r["mapa"] == TEST and r["casilla"] == TEST_DEFECTO and r["equipo"] == 0,
		"una petición para otro mapa no hace nada (%s)" % r["linea"])
	# Fuera del mapa: avisa y lo deja en su sitio.
	r = _jugar(TOWN, [RpgInicioDepuracion.argumento(TOWN, Vector2i(500, 500))])
	check(r["casilla"] == TOWN_DEFECTO and r["salida"].contains("está fuera de"), "una casilla fuera del mapa avisa y no lo mueve (%s)" % r["linea"])
	# Por el archivo user:// (lo escribe la sonda antes de cargar el mapa): se aplica y se borra.
	r = _jugar(TEST, ["--zz-guardar=" + RpgInicioDepuracion.texto_de(TEST, Vector2i(14, 12), RpgConst.DIR_EAST)])
	check(r["casilla"] == Vector2i(14, 12) and r["dir"] == RpgConst.DIR_EAST and not r["archivo"],
		"por el archivo user:// temporal, que se borra al leerlo (%s)" % r["linea"])
	r = _jugar(TEST, [])
	check(r["casilla"] == TEST_DEFECTO, "y en el siguiente arranque ya no está (%s)" % r["casilla"])

	await _test_play_tool()


func _test_analizar() -> void:
	var p := RpgInicioDepuracion.analizar("res://scenes/maps/x.tscn@10,8,2")
	check(p == {"ruta": "res://scenes/maps/x.tscn", "casilla": Vector2i(10, 8), "direccion": 2}, "analizar «ruta@x,y,dir» (%s)" % [p])
	check(RpgInicioDepuracion.analizar("scenes/a@b.tscn@3,4")["direccion"] == RpgConst.DIR_SOUTH
		and RpgInicioDepuracion.analizar("scenes/a@b.tscn@3,4")["ruta"] == "res://scenes/a@b.tscn", "sin dirección: al sur; sin res://: se añade")
	for malo in ["", "res://x.tscn", "res://x.tscn@1", "res://x.tscn@a,b", "@1,2", "res://x.tscn@1,2,3,4"]:
		check(RpgInicioDepuracion.analizar(malo).is_empty(), "rechaza «%s»" % malo)
	var arg := RpgInicioDepuracion.argumento(TOWN, Vector2i(10, 8), 4)
	check(arg == "--nova-inicio=%s@10,8,4" % TOWN, "argumento (%s)" % arg)
	check(RpgInicioDepuracion.analizar(arg.substr(RpgInicioDepuracion.ARG.length()))["casilla"] == Vector2i(10, 8), "ida y vuelta")


## Lanza `scene` del proyecto con `user_args` (después del «--») y devuelve lo que vio la sonda.
func _jugar(scene: String, user_args: Array) -> Dictionary:
	var sonda := _proj.path_join("zz_sonda.txt")
	DirAccess.remove_absolute(sonda)
	var args := ["120", _exe, "--headless", "--path", _proj, scene]
	if not user_args.is_empty():
		args.append("--")
		args.append_array(user_args)
	var out: Array = []
	OS.execute("timeout", args, out, true)
	return _leer_sonda("".join(out))


func _leer_sonda(salida: String) -> Dictionary:
	var linea := FileAccess.get_file_as_string(_proj.path_join("zz_sonda.txt"))
	var r := {"linea": linea if not linea.is_empty() else "sin sonda", "salida": salida, "mapa": "", "casilla": Vector2i(-1, -1),
		"dir": -1, "equipo": -1, "escape": Vector2i(-1, -1), "archivo": true}
	if linea.is_empty():
		print("  (salida del juego:\n%s)" % salida.right(3000))
	for campo in linea.split(" "):
		var kv := campo.split("=", true, 1)
		if kv.size() != 2:
			continue
		match kv[0]:
			"mapa": r["mapa"] = kv[1]
			"casilla", "escape":
				var n := kv[1].split(",")
				r[kv[0]] = Vector2i(int(n[0]), int(n[1]))
			"dir": r["dir"] = int(kv[1])
			"equipo": r["equipo"] = int(kv[1])
			"archivo": r["archivo"] = kv[1] == "true"
			"user": _user_dirs[kv[1]] = true
	return r


func _test_play_tool() -> void:
	NovaProject.path_project = _proj
	var play := PlayTool.new()
	add_child(play)
	await get_tree().process_frame
	play.extra_engine_args = PackedStringArray(["--headless"])
	play.runner.import_before_run = false   # ya importado
	check(play.jugar_mapa("res://scenes/maps/no_existe.tscn", Vector2i(1, 1)) == ERR_FILE_NOT_FOUND, "jugar_mapa: un mapa que no existe da error")

	# En la pestaña.
	DirAccess.remove_absolute(_proj.path_join("zz_sonda.txt"))
	var err := play.jugar_mapa(TOWN, Vector2i(10, 8), RpgConst.DIR_NORTH)
	var arg := RpgInicioDepuracion.argumento(TOWN, Vector2i(10, 8), RpgConst.DIR_NORTH)
	var args := play.runner.extra_args
	check(err == OK and play.launched_scene == TOWN and play.selected_scene() == TOWN, "jugar_mapa lanza el mapa (escena %s)" % play.launched_scene)
	check(args.has(arg) and args.find("--") < args.find(arg) and args.has("--headless"),
		"con la petición después del «--» (%s)" % " ".join(args))
	check(play.launched_inicio == PackedStringArray([arg]), "y la recuerda para Reiniciar")
	var visto := await _wait(func() -> bool: return play.console.text.contains("SONDA mapa="), 60 * 120)
	var r := _leer_sonda(play.console.text)
	check(visto and r["mapa"] == TOWN and r["casilla"] == Vector2i(10, 8) and r["dir"] == RpgConst.DIR_NORTH,
		"el juego de la pestaña arranca en emerald_town (10, 8) (consola: %s)" % r["linea"])
	check(play.console.text.contains("NovaEmbed: jugando dentro de Nova"), "embebido en la pestaña (NovaEmbed conectado)")
	await _wait(func() -> bool: return play.state == PlayTool.State.STOPPED, 60 * 10)
	play.stop()
	# Ejecutar normal después: sin la petición.
	play.select_scene(TOWN)
	play.run()
	check(not " ".join(play.runner.extra_args).contains(RpgInicioDepuracion.ARG) and play.launched_inicio.is_empty(),
		"Ejecutar después ya no lleva la petición")
	play.stop()

	# En ventana aparte: con el Run global (sus extra_args, aquí --headless, se conservan).
	var global := ProjectRunner.new()
	add_child(global)
	global.import_before_run = false
	global.extra_args = PackedStringArray(["--headless"])
	DirAccess.remove_absolute(_proj.path_join("zz_sonda.txt"))
	err = play.jugar_mapa(TEST, Vector2i(12, 10), RpgConst.DIR_EAST, true)
	check(err == OK and global.is_running(), "jugar_mapa en ventana aparte lanza el Run global (pid %d)" % global.process_id)
	check(global.extra_args == PackedStringArray(["--headless"]), "y le devuelve sus extra_args al arrancar (%s)" % [global.extra_args])
	var pid := global.process_id
	await _wait(func() -> bool: return not ProjectRunner.pid_alive(pid), 60 * 120)
	r = _leer_sonda("")
	check(r["mapa"] == TEST and r["casilla"] == Vector2i(12, 10) and r["dir"] == RpgConst.DIR_EAST,
		"en ventana aparte arranca en map_test (12, 10) (%s)" % r["linea"])
	global.stop()

	# Con el sandbox activado se juega en el sandbox.
	SceneRunnerTool.set_sandbox_enabled(true)
	check(play.project_root() == NovaSandbox.path(), "con el sandbox activado, jugar_mapa usa el sandbox")
	SceneRunnerTool.set_sandbox_enabled(false)
	play.queue_free()
	global.queue_free()
	await get_tree().process_frame

	# Desde las herramientas de Nova (lo que usa Ctrl+F5): abre la pestaña Jugar y le pasa la petición.
	var tool: ToolManager = load("res://main/Tool/Tool.tscn").instantiate()
	add_child(tool)
	await get_tree().process_frame
	var tab := PlayTool.abrir_pestana(tool)
	check(tab != null and tool.tab_bar_manager_tool.get_tab_title(tool.tab_bar_manager_tool.current_tab) == "Jugar",
		"PlayTool.abrir_pestana enseña la pestaña Jugar")
	check(PlayTool.probar_mapa(tool, "res://scenes/maps/no_existe.tscn", Vector2i(1, 1)) == ERR_FILE_NOT_FOUND
		and tab != null and tab.status_label.text.contains("no_existe"), "PlayTool.probar_mapa llega a su jugar_mapa")
	tool.queue_free()
	await get_tree().process_frame
