extends Node
## Dinamax y Gigamax (tests/data/dinamax_probe.gd.txt): la transición DynamaxEffect (franja del entrenador
## con su frase que espera a A; oscurecer hacia rojo, recoger en la Ball, energía roja, la Ball gigante,
## sale gigante con nubes eléctricas y rayos, la cámara se aleja; aura mientras dura y encoge al acabar),
## la forma Gigamax de Charizard, el menú de Movimientos Max/G-Max en español con su tipo, los PS ×2 y
## los 3 turnos; sin animaciones de combate, cambia sin transición.
##   godot --headless --path . res://tests/test_dinamax.tscn
## Las tres partes de la sonda (Charizard Gigamax, Lucario Dinamax y sin animaciones) son
## independientes: se corren a la vez en tres procesos sobre el mismo proyecto (~3 × 400 MB), y la
## prueba tarda lo que la más larga. NOVA_DINAMAX_SERIE=1 las corre en un solo proceso, como antes.

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base := NovaTemp.dir().path_join("nova_dinamax_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "Dinamax") == OK, "proyecto creado")
	var proj := manager.project_path
	for f in ["scenes/battle/battle_scene.tscn", "scenes/battle/dynamax_effect.tscn", "scenes/battle/dynamax_cutin.tscn", "graphics/pokemon/animated/charizardgmax/front.png", "graphics/pokemon/animated/charizardgmax/back.png"]:
		check(FileAccess.file_exists(proj.path_join(f)), "en el proyecto: " + f)
	var fl := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/dinamax_probe.gd.txt"))
	fl.close()
	fl = FileAccess.open(proj.path_join("probe.tscn"), FileAccess.WRITE)
	fl.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	fl.close()
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", proj], out, true)
	var partes := ["todo"] if OS.get_environment("NOVA_DINAMAX_SERIE") != "" else ["charizard", "lucario", "sin_animaciones"]
	var pids := {}
	for parte in partes:
		var log := base.path_join("parte_%s.log" % parte)
		var cmd := "timeout 900 '%s' --headless --path '%s' res://probe.tscn -- --parte=%s > '%s' 2>&1; echo $? > '%s.rc'" % [exe, proj, parte, log, log]
		pids[parte] = OS.create_process("sh", ["-c", cmd])
		check(pids[parte] > 0, "lanza la parte «%s»" % parte)
	while pids.values().any(func(pid): return pid > 0 and OS.is_process_running(pid)):
		await get_tree().create_timer(0.5).timeout
	for parte in partes:
		var log := base.path_join("parte_%s.log" % parte)
		var text := FileAccess.get_file_as_string(log)
		var rc := FileAccess.get_file_as_string(log + ".rc").strip_edges()
		print("  == parte «%s»" % parte)
		for line in text.split("\n"):
			if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or line.begins_with("  --") or line.begins_with("    ") or "SCRIPT ERROR" in line or "Parse Error" in line:
				print("    ", line.left(400))
		check(rc == "0" and "PROBE OK" in text and not "SCRIPT ERROR" in text, "parte «%s» dentro del proyecto (código %s)" % [parte, rc])
	if OS.get_environment("NOVA_KEEP") == "": _remove_recursive(base)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _remove_recursive(path: String) -> void:
	for d in DirAccess.get_directories_at(path):
		_remove_recursive(path.path_join(d))
	for f in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(f))
	DirAccess.remove_absolute(path)
