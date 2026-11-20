extends Node
## Pantalla de escribir nombres de B2W2 (NameInputScreen) en un proyecto nuevo
## (tests/data/name_input_probe.gd.txt): gráficos de tools/rpg/build_name_input_assets.py, escribir
## con botones y con toques (InputEventScreenTouch / InputEventMouseButton), borrar, cambiar de
## teclado, aceptar, nombre por defecto, filtro de palabras y de números, el mote con su icono,
## límite fijo y sin límite (40 letras con botones y toques, el texto no se sale del recuadro), los
## modos (jugador, mote, caja, rival, personalizado), propiedades cambiadas desde código y los usos
## en el PC (renombrar caja y mote de un Pokémon del equipo).
##   godot --headless --path . res://tests/test_name_input.tscn

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base := OS.get_temp_dir().path_join("nova_name_input_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "NameInput") == OK, "proyecto creado")
	var proj := manager.project_path
	for f in ["scripts/ui/name_input/name_input_screen.gd", "scenes/ui/name_input/name_input_screen.tscn",
			"graphics/ui/name_input/background.png", "graphics/ui/name_input/keys_alpha.png",
			"graphics/ui/name_input/keys_alpha_lit.png", "graphics/ui/name_input/frame_alpha.png",
			"graphics/ui/name_input/frame_alpha_blank.png", "graphics/ui/name_input/frame_alpha_blank_lit.png",
			"graphics/ui/name_input/keys_qwerty.png", "graphics/ui/name_input/keys_qwerty_blank.png",
			"graphics/ui/name_input/name_bar.png", "graphics/ui/name_input/cursor_left.png",
			"graphics/ui/name_input/cursor_right.png", "audio/sfx/ui/beep.ogg", "audio/sfx/ui/name_input_delete.ogg",
			"audio/sfx/ui/name_input_switch.ogg", "audio/sfx/ui/name_input_accept.ogg",
			"data/name_input/profane_words.txt"]:
		check(FileAccess.file_exists(proj.path_join(f)), "en el proyecto: " + f)
	var fl := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/name_input_probe.gd.txt"))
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
