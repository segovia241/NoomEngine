extends SceneTree
## Crea un proyecto temporal desde la plantilla, ejecuta en él tools/ui/build_summary_scenes.gd y copia
## las escenas de la ficha (y su perfil) a _templates/project_base, sin los uid (la plantilla no
## guarda los .uid de los scripts: Godot los encuentra por la ruta).
##   godot --headless --editor --path . --script res://tools/battle/build_template.gd
##   godot --headless --path . --script res://tools/ui/build_summary_scenes_runner.gd

func _init() -> void:
	var base := OS.get_temp_dir().path_join("nova_ficha_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	if manager.create_project(base, "Ficha") != OK:
		push_error("no se pudo crear el proyecto")
		quit(1)
		return
	var proj := manager.project_path
	DirAccess.copy_absolute(ProjectSettings.globalize_path("res://tools/ui/build_summary_scenes.gd"), proj.path_join("build_summary_scenes.gd"))
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute(exe, ["--headless", "--import", "--path", proj], out, true)
	out = []
	var code := OS.execute(exe, ["--headless", "--path", proj, "--script", "res://build_summary_scenes.gd"], out, true)
	for l in "".join(out).split("\n"):
		if "ERROR" in l or "SCRIPT" in l or "generadas" in l or "Parse" in l:
			print(l)
	var plantilla := ProjectSettings.globalize_path("res://_templates/project_base")
	var origen := proj.path_join("scenes/ui/summary")
	DirAccess.make_dir_recursive_absolute(plantilla.path_join("scenes/ui/summary"))
	var uid := RegEx.create_from_string(" uid=\"uid://[a-z0-9]+\"")
	for f in DirAccess.get_files_at(origen):
		if f.ends_with(".tscn"):
			var texto := uid.sub(FileAccess.get_file_as_string(origen.path_join(f)), "", true)
			var w := FileAccess.open(plantilla.path_join("scenes/ui/summary").path_join(f), FileAccess.WRITE)
			w.store_string(texto)
			w.close()
	DirAccess.make_dir_recursive_absolute(plantilla.path_join("data/resumen"))
	var perfil := uid.sub(FileAccess.get_file_as_string(proj.path_join("data/resumen/perfil_nova.tres")), "", true)
	var w2 := FileAccess.open(plantilla.path_join("data/resumen/perfil_nova.tres"), FileAccess.WRITE)
	w2.store_string(perfil)
	w2.close()
	print("código %d; proyecto en %s" % [code, proj])
	quit(code)
