extends Node
## Tema del juego (themes/juego.tres, GameTheme) en un proyecto nuevo (tests/data/game_theme_probe.gd.txt):
## el tema y sus variantes, el menú de depuración entero con él (ningún control con el tema por
## defecto de Godot), la tienda y guardar, y la escena del PC sin errores (su fondo existe).
##   godot --headless --path . res://tests/test_game_theme.tscn

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base := OS.get_temp_dir().path_join("nova_game_theme_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "TemaJuego") == OK, "proyecto creado")
	var proj := manager.project_path
	for f in ["themes/juego.tres", "scripts/ui/common/game_theme.gd", "graphics/ui/theme/casilla_si.png",
			"graphics/ui/storage/storage_background.png"]:
		check(FileAccess.file_exists(proj.path_join(f)), "en el proyecto: " + f)
	var fl := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/game_theme_probe.gd.txt"))
	fl.close()
	fl = FileAccess.open(proj.path_join("probe.tscn"), FileAccess.WRITE)
	fl.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	fl.close()
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", proj], out, true)
	var import_text := "".join(out)
	out = []
	var code := OS.execute("timeout", ["600", exe, "--headless", "--path", proj, "res://probe.tscn"], out, true)
	var text := "".join(out)
	for line in text.split("\n"):
		if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or "SCRIPT ERROR" in line or "Parse Error" in line:
			print("    ", line.left(300))
	check(code == 0 and "PROBE OK" in text, "prueba dentro del proyecto (código %d)" % code)
	check(not "Parse Error" in text and not "SCRIPT ERROR" in text, "sin Parse Error ni SCRIPT ERROR")
	check(not "ui/backgroun_storage.png" in import_text + text, "nada apunta al fondo del PC que no existía")
	_remove_recursive(base)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


## Borra la carpeta entera, también las ocultas (.godot del proyecto), para no llenar /tmp.
func _remove_recursive(path: String) -> void:
	var dir := DirAccess.open(path)
	if dir == null:
		return
	dir.include_hidden = true
	for d in dir.get_directories():
		_remove_recursive(path.path_join(d))
	for f in dir.get_files():
		DirAccess.remove_absolute(path.path_join(f))
	DirAccess.remove_absolute(path)
