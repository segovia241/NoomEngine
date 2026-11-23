extends Node
## Perder un combate y el Centro Pokémon (B2W2: event_battle_lose.c, battle_lose_message.c,
## event_pokemon_center.c) en un proyecto nuevo (tests/data/perder_centro_probe.gd.txt):
##   - la enfermera de scenes/maps/pokecenter.tscn: pregunta, pone una Ball por Pokémon en la máquina
##     con la fanfarria, cura y apunta el sitio (setrespawn: delante de ella; se guarda);
##   - el PC del Centro abre las cajas;
##   - perder (también si el combate empezó en un mapa 3D): mensajes, dinero perdido, el texto sobre
##     negro que espera a A, al Centro con el equipo curado, el script del combate no sigue y la
##     enfermera dice su frase y cura con su máquina;
##   - perder sin Centro: «…a casa», a la llegada del mapa donde empezó (uno 3D).
##   godot --headless --path . res://tests/test_perder_centro.tscn

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base := NovaTemp.dir().path_join("nova_perder_centro_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "PerderCentro") == OK, "proyecto creado")
	var proj := manager.project_path
	for f in ["scripts/maps/pokecenter.pks", "scripts/system/blackout.gd", "audio/me/heal.ogg",
			"audio/sfx/field/pokecenter_ball.ogg", "audio/sfx/field/pc_on.ogg", "audio/sfx/field/pc_login.ogg",
			"audio/sfx/field/pc_logoff.ogg", "data/characters/bw2/nurse.tres"]:
		check(FileAccess.file_exists(proj.path_join(f)), "en el proyecto: " + f)
	var fl := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/perder_centro_probe.gd.txt"))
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
		if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or line.begins_with("  --") or line.begins_with("  textos") or line.begins_with("  mensajes") or line.begins_with("  texto:") or "SCRIPT ERROR" in line or "Parse Error" in line or "NovaScript:" in line:
			print("    ", line.left(300))
	check(code == 0 and "PROBE OK" in text, "prueba dentro del proyecto (código %d)" % code)
	if OS.get_environment("NOVA_CONSERVAR").is_empty():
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
