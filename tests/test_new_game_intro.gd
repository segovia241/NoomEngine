extends Node
## Presentación de nueva partida (NewGameIntro: la escena del profesor como secuencia de pasos) en
## un proyecto nuevo (tests/data/new_game_intro_probe.gd.txt): la secuencia por defecto con
## botones y con toques, el orden y los tiempos de música, sonidos y efectos (como sScriptPokemon
## de B2W2), pasos quitados / reordenados / sustituidos por una escena propia, y el nombre, el
## aspecto y la escena siguiente al acabar.
##   godot --headless --path . res://tests/test_new_game_intro.tscn
## Con INTRO_CAPTURE=/carpeta (sin --headless) guarda capturas de los momentos clave.

var failures := 0

const CUSTOM_STEP := """extends Node
## Paso propio de prueba (IntroStepScene): habla y elige chica.
func run_intro_step(intro: NewGameIntro) -> void:
	await intro.say("Esta es una escena propia en lugar de la elección.")
	PlayerData.current.appearance = 1
	intro.log_event("mi escena: elige chica")
"""


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base := OS.get_temp_dir().path_join("nova_new_game_intro_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "NewGameIntro") == OK, "proyecto creado")
	var proj := manager.project_path
	for f in ["scripts/system/new_game_intro.gd", "scenes/system/new_game_intro.tscn",
			"scripts/system/new_game_intro/steps/new_game_intro_step.gd",
			"scripts/system/new_game_intro/steps/intro_step_pokemon.gd",
			"scripts/system/new_game_intro/steps/intro_step_scene.gd",
			"audio/sfx/ui/intro_throw.ogg", "audio/sfx/ui/intro_land.ogg", "audio/sfx/ui/intro_burst.ogg",
			"audio/sfx/ui/intro_appear.ogg", "data/music/nuvema_town.tres"]:
		check(FileAccess.file_exists(proj.path_join(f)), "en el proyecto: " + f)
	_write(proj.path_join("probe.gd"), FileAccess.get_file_as_string("res://tests/data/new_game_intro_probe.gd.txt"))
	_write(proj.path_join("probe.tscn"), '[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	_write(proj.path_join("next_probe.tscn"), '[gd_scene format=3]\n\n[node name="NextProbe" type="Node"]\n')
	_write(proj.path_join("custom_step.gd"), CUSTOM_STEP)
	_write(proj.path_join("custom_step.tscn"), '[gd_scene format=3]\n\n[ext_resource type="Script" path="res://custom_step.gd" id="1"]\n\n[node name="CustomStep" type="Node"]\nscript = ExtResource("1")\n')
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", proj], out, true)
	out = []
	var args := ["900", exe, "--path", proj, "res://probe.tscn"]
	var capture := OS.get_environment("INTRO_CAPTURE")
	if capture.is_empty():
		args.insert(2, "--headless")
	else:
		DirAccess.make_dir_recursive_absolute(capture)
		args.append_array(["--", capture])
	var code := OS.execute("timeout", args, out, true)
	var text := "".join(out)
	for line in text.split("\n"):
		if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or line.begins_with("  --") or line.begins_with("    ") or line.begins_with("captura") or "SCRIPT ERROR" in line or "Parse Error" in line:
			print("    ", line.left(400))
	check(code == 0 and "PROBE OK" in text, "prueba dentro del proyecto (código %d)" % code)
	_remove_recursive(base)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _write(path: String, content: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(content)
	f.close()


## Borra la carpeta entera, también lo oculto (.godot), para no dejar nada en /tmp.
func _remove_recursive(path: String) -> void:
	var da := DirAccess.open(path)
	if da == null:
		return
	da.include_hidden = true
	for d in da.get_directories():
		_remove_recursive(path.path_join(d))
	for f in da.get_files():
		DirAccess.remove_absolute(path.path_join(f))
	DirAccess.remove_absolute(path)
