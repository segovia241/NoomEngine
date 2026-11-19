extends Node
## Experiencia y subida de nivel como B2W2 (BattleClient_ScExpGain de pokebw2), en un proyecto nuevo
## (tests/data/level_up_probe.gd.txt): la ventana de estadísticas (BattleLevelUpWindow) sola y en
## un combate en que un Charmander sube al nivel 16: la barra con sus sonidos (SEQ_SE_EXP, EXPMAX),
## el mensaje con el nivel nuevo, la fanfarria (SEQ_ME_LVUP) con la música en pausa, la ventana que
## espera a A con lo que sube y los valores nuevos, la barra hasta la experiencia real y la
## evolución a Charmeleon: al terminar el combate y, con el flag battle_evolution, durante él.
##   godot --headless --path . res://tests/test_level_up.tscn

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base := OS.get_temp_dir().path_join("nova_level_up_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "SubidaNivel") == OK, "proyecto creado")
	var proj := manager.project_path
	for f in ["scenes/battle/battle_level_up_window.tscn", "scripts/battle/battle_level_up_window.gd",
			"audio/me/level_up.ogg", "audio/sfx/battle/exp_gauge.ogg", "audio/sfx/battle/exp_full.ogg"]:
		check(FileAccess.file_exists(proj.path_join(f)), "en el proyecto: " + f)
	var fl := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/level_up_probe.gd.txt"))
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
		if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or line.begins_with("  --") or line.begins_with("  visto") or "SCRIPT ERROR" in line or "Parse Error" in line:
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
