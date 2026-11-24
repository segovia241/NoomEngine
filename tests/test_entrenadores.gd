extends Node
## Entrenadores que te ven (como B2W2: event_trainer_eye.c) y gimnasio con medalla, en un proyecto
## nuevo (tests/data/entrenadores_probe.gd.txt), jugado con teclas forzadas:
##   - Gimnasio de Prueba (2D): la línea de visión (al frente y a los cuatro lados, cortada por un
##     obstáculo), el Colegial (con script .pks) te ve, música de «te ha visto», «!», se acerca, te
##     giras, su frase, combate; al ganar queda vencido y ya no te ve. La Chica (solo inspector:
##     `trainer`), igual con las frases de su TrainerData y, vencida, su frase de después.
##   - Ruta de Teselia (3D): el entrenador 3D (Personaje3DBW2 con `entrenador` y visión) hace lo mismo.
##   - El líder: checkbadge / setbadge, la medalla, la MT de premio y la ficha de entrenador.
##   godot --headless --path . res://tests/test_entrenadores.tscn

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base := NovaTemp.dir().path_join("nova_entrenadores_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "Entrenadores") == OK, "proyecto creado")
	var proj := manager.project_path
	for f in ["addons/nova_rpg/rpg_trainer_sight.gd", "scenes/maps/gimnasio_prueba.tscn", "scripts/maps/gimnasio_prueba.pks",
			"data/trainers/colegial_pablo.tres", "data/trainers/chica_lidia.tres", "data/trainers/lider_cheren.tres",
			"data/trainers/guay_saul.tres", "data/characters/bw2/ace_trainer_m.tres"]:
		check(FileAccess.file_exists(proj.path_join(f)), "en el proyecto: " + f)
	var fl := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/entrenadores_probe.gd.txt"))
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
		if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or line.begins_with("  --") or "SCRIPT ERROR" in line or "Parse Error" in line or "NovaScript:" in line:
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
