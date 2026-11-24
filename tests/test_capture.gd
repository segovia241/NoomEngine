extends Node
## Captura de Pokémon salvajes en un proyecto nuevo (tests/data/capture_probe.gd.txt): la fórmula de
## B2W2 (CaptureCalc: ratios de captura, Balls, estados, punto fijo, captura crítica, sacudidas con
## un PRNG dado), la animación (Ball en el suelo o el Pokémon que vuelve), la captura segura con la
## Master Ball desde la mochila del combate (mensajes, Pokédex, mote, Ball guardada, B_OUTCOME_CAUGHT),
## el equipo lleno -> PC, el fallo con la semilla del combate (el turno sigue) y la Ball contra un
## entrenador (SC_BALL_THROW_TRAINER: la desvía con su animación, mensaje 0x43, no se gasta).
##   godot --headless --path . res://tests/test_capture.tscn

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base := NovaTemp.dir().path_join("nova_captura_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "Captura") == OK, "proyecto creado")
	var proj := manager.project_path
	for f in ["scenes/battle/battle_scene.tscn", "data/pokemon/catch_rates.json", "data/items/masterball.tres",
			"addons/nova_rpg/game/capture_calc.gd", "audio/me/capture.ogg", "audio/sfx/battle/ball_shake.ogg"]:
		check(FileAccess.file_exists(proj.path_join(f)), "en el proyecto: " + f)
	var fl := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/capture_probe.gd.txt"))
	fl.close()
	fl = FileAccess.open(proj.path_join("probe.tscn"), FileAccess.WRITE)
	fl.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	fl.close()
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", proj], out, true)
	out = []
	var code := OS.execute("timeout", ["900", exe, "--headless", "--path", proj, "res://probe.tscn"], out, true)
	var text := "".join(out)
	for line in text.split("\n"):
		if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or line.begins_with("  --") or line.begins_with("  mensajes") or "SCRIPT ERROR" in line or "Parse Error" in line:
			print("    ", line.left(300))
	check(code == 0 and "PROBE OK" in text, "prueba dentro del proyecto (código %d)" % code)
	if OS.get_environment("NOVA_KEEP") == "": _remove_recursive(base)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _remove_recursive(path: String) -> void:
	for d in DirAccess.get_directories_at(path):
		_remove_recursive(path.path_join(d))
	for f in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(f))
	DirAccess.remove_absolute(path)
