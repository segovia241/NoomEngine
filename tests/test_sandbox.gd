extends Node
## Sandbox de la plantilla (NovaSandbox): se crea o pone al día en .sandbox/ con los mismos archivos
## que la plantilla, solo escribe lo que cambia, borra lo que se quita y deja un proyecto que
## arranca; la pestaña Escenas trabaja con él en modo sandbox y el botón «Probar plantilla» de la
## pantalla de inicio lo abre.
##   godot --headless --path . res://tests/test_sandbox.tscn

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var info := NovaSandbox.sync()
	var root: String = info["path"]
	print("  ", NovaSandbox.describe(info))
	check(info["error"] == OK and root.ends_with(".sandbox"), "sincroniza en .sandbox/")
	var files := {}
	NovaTemplateSource.collect_all(files)
	check(info["total"] == files.size() and files.size() > 1000, "los mismos archivos que la plantilla (%d)" % files.size())
	for f in ["project.godot", "nova.project.json", "addons/nova_rpg/rpg_map.gd", "scenes/maps/map_test.tscn",
			"data/encounter/encounter_effects.tres", "data/dex/species"]:
		check(FileAccess.file_exists(root.path_join(f)) or DirAccess.dir_exists_absolute(root.path_join(f)), "en el sandbox: " + f)
	check(FileAccess.get_file_as_string(root.path_join("project.godot")).contains('run/main_scene="res://scenes/system/title_screen.tscn"'), "project.godot con la escena principal")
	var again := NovaSandbox.sync()
	check(again["written"] == 0 and again["removed"] == 0, "sin cambios: no escribe nada (%d / %d)" % [again["written"], again["removed"]])
	# Un archivo nuevo en la plantilla y luego quitado.
	var probe := "res://_templates/project_base/scripts/zz_sandbox_test.gd"
	var f := FileAccess.open(probe, FileAccess.WRITE)
	f.store_string("extends Node\n")
	f.close()
	var added := NovaSandbox.sync()
	check(added["written"] == 1 and FileAccess.file_exists(root.path_join("scripts/zz_sandbox_test.gd")), "un archivo nuevo se copia")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(probe))
	var removed := NovaSandbox.sync()
	check(removed["removed"] == 1 and not FileAccess.file_exists(root.path_join("scripts/zz_sandbox_test.gd")), "uno quitado de la plantilla se borra")
	# El sandbox arranca.
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["600", exe, "--headless", "--import", "--path", root], out, true)
	out = []
	var code := OS.execute("timeout", ["120", exe, "--headless", "--path", root, "res://scenes/maps/map_test.tscn", "--quit-after", "120"], out, true)
	var text := "".join(out)
	check(code == 0 and not "SCRIPT ERROR" in text and not "Parse Error" in text, "el mapa de prueba arranca en el sandbox (código %d)" % code)
	# La pestaña Escenas en modo sandbox.
	var runner := SceneRunnerTool.new()
	add_child(runner)
	await get_tree().process_frame
	runner.sandbox_mode = true
	runner.refresh()
	check(runner._project_root() == root and runner._scenes.has("res://scenes/battle/battle_scene.tscn"), "pestaña Escenas: lista las escenas del sandbox (%d)" % runner._scenes.size())
	runner.queue_free()
	# Botón «Probar plantilla» de la pantalla de inicio de Nova.
	var title: Control = load("res://main/Title/Main.tscn").instantiate()
	add_child(title)
	await get_tree().process_frame
	var btn := title.find_child("TestSandboxButton", true, false) as Button
	check(btn != null and btn.text == "Probar plantilla", "botón «Probar plantilla» en la pantalla de inicio")
	if btn != null:
		# Sin abrir las herramientas (cambiaría de escena y cerraría la prueba).
		for c in btn.sandbox_ready.get_connections():
			btn.sandbox_ready.disconnect(c["callable"])
		var got := [false]
		btn.sandbox_ready.connect(func() -> void: got[0] = true)
		NovaProject.path_project = ""
		await btn.open_sandbox()
		check(got[0] and NovaProject.path_project == root, "al pulsarlo sincroniza y abre el sandbox como proyecto (%s)" % NovaProject.path_project)
	title.queue_free()
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)
