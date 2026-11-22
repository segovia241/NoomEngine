extends Node
## Mapa 3D de Black 2 / White 2 (Ciudad Hiún, tools/rpg/build_bw2_mapa3d.py) en un proyecto nuevo
## (tests/data/mapa3d_bw2_probe.gd.txt): trozos y props de la matriz, materiales de la DS, alturas y
## colisiones del terreno, la cámara del campo, andar por casillas y DEBUG > Mapas 3D.
##   godot --headless --path . res://tests/test_mapa3d_bw2.tscn

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base := OS.get_temp_dir().path_join("nova_mapa3d_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "Mapa3D") == OK, "proyecto creado")
	var proj := manager.project_path
	for f in ["scripts/maps3d/mapa3d_bw2.gd", "scripts/maps3d/jugador3d_bw2.gd", "data/mapas3d/aspertia_city.json",
			"scenes/maps3d/aspertia_city.tscn", "graphics/bw2_campo/mapas/aspertia_city/overworld_2_map01_22/model.glb",
			"graphics/bw2_campo/mapas/texturas/aspertia_city/C12_tile.png",
			"graphics/bw2_campo/props/exterior/aspertia_city/c12_house_01/model.glb"]:
		check(FileAccess.file_exists(proj.path_join(f)), "en el proyecto: " + f)
	var fl := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/mapa3d_bw2_probe.gd.txt"))
	fl.close()
	fl = FileAccess.open(proj.path_join("probe.tscn"), FileAccess.WRITE)
	fl.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	fl.close()
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", proj], out, true)
	out = []
	var code := OS.execute("timeout", ["300", exe, "--headless", "--path", proj, "res://probe.tscn"], out, true)
	var text := "".join(out)
	for line in text.split("\n"):
		if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or "SCRIPT ERROR" in line or "Parse Error" in line:
			print("    ", line.left(300))
	check(code == 0 and "PROBE OK" in text, "prueba dentro del proyecto (código %d)" % code)
	if OS.get_environment("NOVA_MAPA3D_CONSERVAR") == "":
		_remove_recursive(base)
	else:
		print("Proyecto conservado: ", proj)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _remove_recursive(path: String) -> void:
	for d in DirAccess.get_directories_at(path):
		_remove_recursive(path.path_join(d))
	for f in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(f))
	DirAccess.remove_absolute(path)
