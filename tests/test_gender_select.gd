extends Node
## Elección de chico o chica de B2W2 en un proyecto nuevo (tests/data/gender_select_probe.gd.txt):
## los gráficos, la animación y los sonidos de tools/rpg/build_gender_select.py, GenderSelect con
## la cruceta + A y con toques/clics sobre los personajes, PlayerData.appearance y la nueva partida
## (NewGameIntro) eligiendo con un toque.
##   godot --headless --path . res://tests/test_gender_select.tscn

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base := OS.get_temp_dir().path_join("nova_gender_select_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "GenderSelect") == OK, "proyecto creado")
	var proj := manager.project_path
	var files := ["scripts/system/gender_select/gender_select.gd", "scenes/system/gender_select.tscn",
			"scripts/system/new_game_intro.gd", "data/intro/gender_select_b2.json", "data/intro/gender_select_w2.json",
			"audio/sfx/ui/intro_open.ogg", "audio/sfx/ui/intro_decide.ogg", "audio/sfx/ui/select.ogg"]
	for g in ["boy", "boy_dim", "girl", "girl_dim", "background_b2", "background_w2"]:
		files.append("graphics/ui/gender_select/%s.png" % g)
	for v in ["b2", "w2"]:
		for g in ["band_boy", "band_boy_dim", "band_girl", "band_girl_dim"]:
			files.append("graphics/ui/gender_select/%s_%s.png" % [g, v])
	for f in files:
		check(FileAccess.file_exists(proj.path_join(f)), "en el proyecto: " + f)
	var fl := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/gender_select_probe.gd.txt"))
	fl.close()
	fl = FileAccess.open(proj.path_join("probe.tscn"), FileAccess.WRITE)
	fl.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	fl.close()
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", proj], out, true)
	out = []
	var code := OS.execute("timeout", ["600", exe, "--headless", "--path", proj, "res://probe.tscn"], out, true)
	var text := "".join(out)
	for line in text.split("\n"):
		if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or line.begins_with("  --") or "SCRIPT ERROR" in line or "Parse Error" in line:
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
