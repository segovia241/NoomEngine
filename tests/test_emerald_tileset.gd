extends Node
## Convertidor de tilesets y mapas de pokeemerald (tools/emerald) y el Pueblo Esmeralda:
##   1. las pruebas de Python del convertidor (tools/emerald/test_convert_emerald_tileset.py): colores
##      frente a pokeemerald, volteos, comportamientos, colisión, animaciones, puertas y layouts;
##   2. en un proyecto nuevo (tests/data/emerald_town_probe.gd.txt): el TileSet convertido carga con
##      sus fuentes, custom data y animaciones, y el pueblo carga, se anda, tiene sus elementos, entra
##      y sale del Centro Pokémon y se cruza a map_test.
##   godot --headless --path . res://tests/test_emerald_tileset.tscn
## pokeemerald: variable POKEEMERALD o una carpeta «pokeemerald» al lado (si no está, el paso 1 se salta y se avisa).

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var root := ProjectSettings.globalize_path("res://")
	var pe := OS.get_environment("POKEEMERALD")
	# Al lado de NoomEngine (o de una carpeta de arriba: desde un worktree de .claude/worktrees/).
	var up := root.simplify_path()
	for i in 6:
		if not pe.is_empty():
			break
		up = up.get_base_dir()
		if DirAccess.dir_exists_absolute(up.path_join("pokeemerald/data/tilesets")):
			pe = up.path_join("pokeemerald")
	if DirAccess.dir_exists_absolute(pe.path_join("data/tilesets")):
		var out: Array = []
		var code := OS.execute("python3", ["-W", "ignore", root.path_join("tools/emerald/test_convert_emerald_tileset.py"), pe], out, true)
		var text := "".join(out)
		for line in text.split("\n"):
			if line.ends_with("... ok") or "FAIL" in line or "ERROR" in line or line.begins_with("Ran "):
				print("    ", line.left(200))
		check(code == 0 and "\nOK" in text, "pruebas de Python del convertidor (código %d)" % code)
	else:
		print("  --   no está pokeemerald en %s: se saltan las pruebas de Python" % pe)

	var base := OS.get_temp_dir().path_join("nova_emerald_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "EmeraldTown") == OK, "proyecto creado")
	var proj := manager.project_path
	for f in ["graphics/tilesets/pokeemerald/general_petalburg/bottom.png", "graphics/tilesets/pokeemerald/general_petalburg/anim_bottom.png",
			"graphics/tilesets/pokeemerald/general_petalburg/doors/door_061.png", "data/tilesets/pokeemerald_general_petalburg.tres",
			"data/tilesets/pokeemerald_building_pokemon_center.tres", "scenes/maps/emerald_town.tscn",
			"scenes/maps/emerald_pokecenter.tscn", "scenes/maps/emerald_mart.tscn", "scripts/maps/emerald_town.pks"]:
		check(FileAccess.file_exists(proj.path_join(f)), "en el proyecto: " + f)
	var fl := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/emerald_town_probe.gd.txt"))
	fl.close()
	fl = FileAccess.open(proj.path_join("probe.tscn"), FileAccess.WRITE)
	fl.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	fl.close()
	var exe := OS.get_executable_path()
	var out2: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", proj], out2, true)
	out2 = []
	var args := ["900", exe, "--path", proj, "res://probe.tscn"]
	var capture := OS.get_environment("EMERALD_CAPTURE")
	if capture.is_empty():
		args.insert(2, "--headless")
	else:
		args.append_array(["--", capture])
	var code2 := OS.execute("timeout", args, out2, true)
	var text2 := "".join(out2)
	for line in text2.split("\n"):
		if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or line.begins_with("captura") or "SCRIPT ERROR" in line or "Parse Error" in line:
			print("    ", line.left(300))
	check(code2 == 0 and "PROBE OK" in text2, "prueba dentro del proyecto (código %d)" % code2)
	_remove_recursive(base)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _remove_recursive(path: String) -> void:
	for d in DirAccess.get_directories_at(path):
		_remove_recursive(path.path_join(d))
	for f in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(f))
	DirAccess.remove_absolute(path)
