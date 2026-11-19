extends Node
## Poké Balls al sacar a los Pokémon (Essentials, BallBurst) y final del combate de B2W2, en un
## proyecto nuevo (tests/data/battle_end_probe.gd.txt): el destello y los colores de cada Ball; un
## combate salvaje ganado (sale de su Super Ball, música de victoria, sin «Pulsa A», fundido a negro
## y vuelta al mapa sin pulsar nada); uno de entrenador perdido (relevo con su Ultra Ball, mensajes
## de derrota y dinero perdido); y el final de uno ganado (premio y su música).
##   godot --headless --path . res://tests/test_battle_end.tscn

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base := OS.get_temp_dir().path_join("nova_battle_end_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "FinCombate") == OK, "proyecto creado")
	var proj := manager.project_path
	for f in ["graphics/battle/ball_greatball.png", "graphics/battle/ball_greatball_open.png", "graphics/battle/ball_burst_bubble.png",
			"data/battle/ball_burst.json", "data/music/battle_win_wild.tres", "data/music/battle_win_trainer.tres",
			"audio/bgm/battle/win_wild.ogg", "audio/bgm/battle/win_trainer.ogg"]:
		check(FileAccess.file_exists(proj.path_join(f)), "en el proyecto: " + f)
	var fl := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/battle_end_probe.gd.txt"))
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
		if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or line.begins_with("  --") or line.begins_with("  mensajes") or line.begins_with("  música") or line.begins_with("  Balls") or "SCRIPT ERROR" in line or "Parse Error" in line:
			print("    ", line.left(300))
	check(code == 0 and "PROBE OK" in text, "prueba dentro del proyecto (código %d)" % code)
	_remove_recursive(base)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _remove_recursive(path: String) -> void:
	for d in DirAccess.get_directories_at(path):
		_remove_recursive(path.path_join(d))
	for f in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(f))
	DirAccess.remove_absolute(path)
