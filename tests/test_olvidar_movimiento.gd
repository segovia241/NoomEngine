extends Node
## Olvidar un movimiento al aprender uno con cuatro, como B2W2 (BattleClient_LearnMoveSeq de
## ov167/btl_client.c y la ficha en modo olvidar, PSTATUS_MODE_FORGET_MOVE de ov207/p_sta_skill.c), en
## un proyecto nuevo (tests/data/olvidar_movimiento_probe.gd.txt): la ficha en modo olvidar (quinta
## casilla, marcar y confirmar, B, MO), la secuencia de AprenderMovimiento (textos, desistir, volver a
## preguntar), el Caramelo Raro y la MT en la mochila, la evolución, el tutor (teachmove) y la subida de
## nivel en un combate.
##   godot --headless --path . res://tests/test_olvidar_movimiento.tscn

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base := NovaTemp.dir().path_join("nova_olvidar_mov_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "OlvidarMov") == OK, "proyecto creado")
	var proj := manager.project_path
	for f in ["scripts/system/aprender_movimiento.gd", "audio/sfx/ui/olvidar_puf.ogg",
			"scenes/ui/summary/summary_page_moves.tscn"]:
		check(FileAccess.file_exists(proj.path_join(f)), "en el proyecto: " + f)
	var fl := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/olvidar_movimiento_probe.gd.txt"))
	fl.close()
	fl = FileAccess.open(proj.path_join("probe.tscn"), FileAccess.WRITE)
	fl.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	fl.close()
	if OS.get_environment("NOVA_OLVIDAR_SOLO_CREAR") != "":
		print("Proyecto creado: ", proj)
		get_tree().quit(0)
		return
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", proj], out, true)
	out = []
	var code := OS.execute("timeout", ["900", exe, "--headless", "--path", proj, "res://probe.tscn"], out, true)
	var text := "".join(out)
	for line in text.split("\n"):
		if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or line.begins_with("  --") or line.begins_with("  visto") or "SCRIPT ERROR" in line or "Parse Error" in line:
			print("    ", line.left(300))
	check(code == 0 and "PROBE OK" in text and not "SCRIPT ERROR" in text, "prueba dentro del proyecto (código %d)" % code)
	if OS.get_environment("NOVA_OLVIDAR_CONSERVAR") == "":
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
