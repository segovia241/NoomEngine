extends Node
## Climas del combate de B2W2 en un proyecto nuevo (tests/data/climas_combate_probe.gd.txt): a quién
## daña el granizo y la tormenta de arena en el simulador (1/16 de los PS, tipos Hielo / Roca,
## Tierra y Acero, Funda, Muro Mágico, Gélido, Manto Níveo, Velo Arena, Ímpetu Arena, Poder Arena,
## Excavar y Buceo, mínimo 1, orden por velocidad; en gen9 y gen5) y los mensajes y animaciones de la
## escena de combate (al empezar, el daño con «salvaje»/«enemigo», nada en los turnos que sigue como
## en pokebw2 o, con weather_upkeep_messages, el mensaje y la animación de cada turno, y al acabar).
##   godot --headless --path . res://tests/test_climas_combate.tscn

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base := NovaTemp.dir().path_join("nova_climas_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "Climas") == OK, "proyecto creado")
	var proj := manager.project_path
	for f in ["scenes/battle/battle_scene.tscn", "data/battle/bw2_effects.json"]:
		check(FileAccess.file_exists(proj.path_join(f)), "en el proyecto: " + f)
	var fl := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/climas_combate_probe.gd.txt"))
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
		if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or line.begins_with("  --") or line.begins_with("    ") or "SCRIPT ERROR" in line or "Parse Error" in line:
			print("    ", line.left(400))
	check(code == 0 and "PROBE OK" in text, "prueba dentro del proyecto (código %d)" % code)
	if OS.get_environment("NOVA_KEEP") == "": _remove_recursive(base)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _remove_recursive(path: String) -> void:
	for d in DirAccess.get_directories_at(path):
		_remove_recursive(path.path_join(d))
	for f in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(f))
	DirAccess.remove_absolute(path)
