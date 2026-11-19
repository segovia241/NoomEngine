extends Node
## Efectos de combate de Black 2 / White 2 portados de pokebw2 (tools/battle/build_bw2_effects.py:
## guiones res/battle/animations/effects 048, 049, 055-058, partículas SPL y sonidos), en un proyecto
## nuevo (tests/data/bw2_effects_probe.gd.txt): el emisor SPL solo, cada efecto en el escenario
## (partículas, fundido del escenario y de los Pokémon, sonido, cámara) y en un combate de verdad
## (Llovizna al salir, Agilidad y Malicioso).
##   godot --headless --path . res://tests/test_bw2_effects.tscn

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base := OS.get_temp_dir().path_join("nova_bw2_effects_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "EfectosB2W2") == OK, "proyecto creado")
	var proj := manager.project_path
	for f in ["data/battle/bw2_effects.json", "graphics/battle/particles/155/particles.json",
			"graphics/battle/particles/411/texture00.png", "audio/sfx/battle/effects/be_se_12.ogg",
			"audio/sfx/battle/effects/be_se_017.ogg", "addons/nova_battle/stage/spl_emitter.gd"]:
		check(FileAccess.file_exists(proj.path_join(f)), "en el proyecto: " + f)
	var fl := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/bw2_effects_probe.gd.txt"))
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
