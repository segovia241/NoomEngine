extends Node
## La ficha del Pokémon (SummaryScreen, scripts/ui/summary/) en un proyecto nuevo
## (tests/data/summary_screen_probe.gd.txt): las cuatro páginas, la columna del equipo, el paginador con sus datos, los botones de cada página,
## los callbacks (acciones, proveedor de datos), cambiar de Pokémon y abrirla desde DATOS de la lista.
##   godot --headless --path . res://tests/test_summary_screen.tscn

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base := OS.get_temp_dir().path_join("nova_ficha_test_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "Ficha") == OK, "proyecto creado")
	var proj := manager.project_path
	for f in ["scenes/ui/summary/summary_screen.tscn", "scenes/ui/summary/summary_page_info.tscn",
			"scenes/ui/summary/summary_page_origin.tscn", "graphics/ui/resumen/tipos/grass.png",
			"graphics/ui/resumen/balls/pokeball.png", "data/resumen/textos_bw2.json"]:
		check(FileAccess.file_exists(proj.path_join(f)), "en el proyecto: " + f)
	var fl := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/summary_screen_probe.gd.txt"))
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
	if OS.get_environment("NOVA_FICHA_CONSERVAR") == "":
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
