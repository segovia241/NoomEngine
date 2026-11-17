extends Node
## Menú de Start del RPG base -> simulación de batalla -> vuelta al mapa, en un proyecto nuevo:
## pulsa Start (Enter), elige "SIMULACIÓN DE BATALLA", juega el combate entero eligiendo el
## primer movimiento disponible y comprueba que vuelve al mapa en la misma casilla.
##   godot --headless --path . res://tests/test_start_menu_battle.tscn

var failures := 0

const PROBE := """extends Node
var t := 0
var phase := "map"
var saved := Vector2i(-1, -1)
var log := []
var battle_frames := 0
var chosen := false

func _ready() -> void:
	get_parent().remove_child.call_deferred(self)
	get_tree().root.add_child.call_deferred(self)
	get_tree().change_scene_to_file.call_deferred("res://scenes/maps/map_test.tscn")

func _tap(action: String, on: bool) -> void:
	if on: Input.action_press(action)
	else: Input.action_release(action)

func _physics_process(_d: float) -> void:
	t += 1
	var scene := get_tree().current_scene
	for a in ["nova_a", "nova_start", "nova_down", "nova_up", "nova_b"]:
		Input.action_release(a)
	if phase == "map" and scene != null and scene.scene_file_path.ends_with("battle_scene.tscn"):
		phase = "battle"
		log.append("battle")
		# Precargado durante la transición: ya listo al aparecer, sin «Cargando…».
		if scene.has_method("is_loaded") and scene.is_loaded() and not String(scene._msg_label.text).begins_with("Cargando"):
			log.append("preloaded")
	match phase:
		"map":
			if not scene is RpgMap or t < 20:
				return
			var map: RpgMap = scene
			# Elegido el combate: la transición de entrada (EncounterTransition) dura un rato.
			if chosen:
				if t > 2000:
					_finish(false, "la transición no llevó al combate")
				return
			if map.start_menu.is_open():
				log.append("menu:" + ",".join(map.start_menu.items))
				saved = map.player.current_coords
				var want: int = Array(map.start_menu.items).find("SIMULACIÓN DE BATALLA")
				_tap("nova_down" if map.start_menu.cursor != want else "nova_a", t % 2 == 0)
				if map.start_menu.cursor == want and t % 2 == 0:
					chosen = true
				return
			_tap("nova_start", t % 2 == 0)
			if t > 200:
				_finish(false, "no se abrió el menú")
	if phase == "battle":
		battle_frames += 1
		if scene is RpgMap:
			phase = "back"
		elif scene != null and "mode" in scene:
			var mode: int = scene.mode
			# 2 = MAIN, 3 = MOVES, 4 = PARTY, 5 = END; en MESSAGES se acelera con A
			if mode == 4 or mode == 3:
				var entries: Array = scene._current_entries()
				if entries[scene.cursor].get("disabled", false):
					if mode == 4:
						_tap("nova_down", t % 2 == 0)
					else:
						# Movimientos en cuadrícula: al siguiente que se pueda usar.
						for i in entries.size():
							if not entries[i].get("disabled", false):
								scene.cursor = i
								break
					return
			_tap("nova_a", t % 2 == 0)
			if mode == 5 and not log.has("end"):
				log.append("end:" + scene.winner)
		if battle_frames > 60 * 60 * 8:
			_finish(false, "el combate no termina")
	if phase == "back":
		var map: RpgMap = get_tree().current_scene
		if map.player == null:
			return
		_finish(map.player.current_coords == saved and saved != Vector2i(-1, -1) and log.has("preloaded"), "vuelta a %s (antes %s), combate precargado: %s" % [map.player.current_coords, saved, log.has("preloaded")])

func _finish(ok: bool, why: String) -> void:
	print("PROBE ", "OK" if ok else "FAIL", " ", why, " ", log)
	get_tree().quit(0 if ok else 1)
"""


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base := OS.get_temp_dir().path_join("nova_start_menu_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "MenuBatalla") == OK, "proyecto creado")
	var proj := manager.project_path
	check(FileAccess.file_exists(proj.path_join("scenes/battle/battle_scene.tscn")), "escena de combate en la plantilla")
	check(FileAccess.get_file_as_string(proj.path_join("project.godot")).contains("nova_start="), "acción nova_start en project.godot")
	var f := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	f.store_string(PROBE)
	f.close()
	f = FileAccess.open(proj.path_join("probe.tscn"), FileAccess.WRITE)
	f.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	f.close()
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", proj], out, true)
	out = []
	var code := OS.execute("timeout", ["900", exe, "--headless", "--path", proj, "res://probe.tscn"], out, true)
	var log_text := "".join(out)
	for line in log_text.split("\n"):
		if line.begins_with("PROBE") or "SCRIPT ERROR" in line:
			print("      ", line.left(300))
	check(code == 0 and "PROBE OK" in log_text, "Start -> menú -> combate completo -> vuelta al mapa en la misma casilla (código %d)" % code)
	check("SIMULACIÓN DE BATALLA" in log_text, "el menú ofrece la simulación de batalla")
	check("end:" in log_text, "el combate llega al final")
	_remove_recursive(base)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _remove_recursive(path: String) -> void:
	for d in DirAccess.get_directories_at(path):
		_remove_recursive(path.path_join(d))
	for fl in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(fl))
	DirAccess.remove_absolute(path)
