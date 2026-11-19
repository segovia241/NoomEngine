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


## En los dos sentidos: lo editado en el sandbox (en el editor de Godot) vuelve a la plantilla, sin
## los uid de importación; lo nuevo del sandbox también; si cambia en los dos, conflicto. Deja la
## plantilla como estaba.
func _two_way(root: String) -> void:
	var rel := "scenes/battle/battle_level_up_window.tscn"
	var tpl := ProjectSettings.globalize_path("res://_templates/project_base/" + rel)
	var original := FileAccess.get_file_as_bytes(tpl)
	# 1. Editado en el sandbox -> a la plantilla.
	var text := original.get_string_from_utf8()
	_put(root.path_join(rel), text.replace("offset_right = 80.0", "offset_right = 81.0"))
	var r := NovaSandbox.sync()
	check(r["pulled"] == 1 and r["pulled_files"] == [rel] and FileAccess.get_file_as_string(tpl).contains("offset_right = 81.0"),
		"lo editado en el sandbox vuelve a la plantilla (%s)" % [r["pulled_files"]])
	check(NovaSandbox.sync()["written"] == 0, "y queda en paz: la siguiente sincronización no escribe nada")
	# 2. Sin los uid de las texturas (cambian en cada proyecto); con el del script.
	var popup := "scenes/battle/battle_ability_popup.tscn"
	var popup_tpl := ProjectSettings.globalize_path("res://_templates/project_base/" + popup)
	var popup_orig := FileAccess.get_file_as_bytes(popup_tpl)
	var ptext := popup_orig.get_string_from_utf8()
	ptext = ptext.replace('[ext_resource type="Texture2D" path="res://graphics/ui/battle/ability/bar_player.png" id="2"]',
		'[ext_resource type="Texture2D" uid="uid://bnovaprueba01" path="res://graphics/ui/battle/ability/bar_player.png" id="2"]')
	ptext = ptext.replace('[ext_resource type="Script" path="res://scripts/battle/battle_ability_popup.gd" id="1"]',
		'[ext_resource type="Script" uid="uid://bnovaprueba02" path="res://scripts/battle/battle_ability_popup.gd" id="1"]')
	_put(root.path_join(popup), ptext)
	NovaSandbox.sync()
	var pulled := FileAccess.get_file_as_string(popup_tpl)
	check(not pulled.contains("uid://bnovaprueba01") and pulled.contains('path="res://graphics/ui/battle/ability/bar_player.png"'),
		"sin el uid de la textura (se queda la ruta)")
	check(pulled.contains("uid://bnovaprueba02"), "con el uid del script")
	# 3. Un archivo nuevo del sandbox -> a la plantilla.
	var new_rel := "scenes/zz_nueva_escena.tscn"
	_put(root.path_join(new_rel), '[gd_scene format=3]\n\n[node name="Nueva" type="Node"]\n')
	r = NovaSandbox.sync()
	var new_tpl := ProjectSettings.globalize_path("res://_templates/project_base/" + new_rel)
	check(r["pulled_files"].has(new_rel) and FileAccess.file_exists(new_tpl), "un archivo nuevo del sandbox va a la plantilla")
	_put(root.path_join("_nota.txt"), "no")
	check(not NovaSandbox.sync()["pulled_files"].has("_nota.txt"), "lo que no es de la plantilla no se trae")
	DirAccess.remove_absolute(root.path_join("_nota.txt"))
	DirAccess.remove_absolute(new_tpl)
	NovaSandbox.sync()
	check(not FileAccess.file_exists(root.path_join(new_rel)), "y si se quita de la plantilla, se va del sandbox")
	# 4. Cambiado en los dos: gana la plantilla; lo del sandbox, aparte.
	_put(root.path_join(rel), original.get_string_from_utf8().replace("offset_bottom = 96.0", "offset_bottom = 97.0"))
	_put(tpl, original.get_string_from_utf8().replace("offset_bottom = 96.0", "offset_bottom = 98.0"))
	r = NovaSandbox.sync()
	check(r["conflicts"] == [rel] and FileAccess.get_file_as_string(root.path_join(rel)).contains("offset_bottom = 98.0")
		and FileAccess.get_file_as_string(root.path_join(rel) + ".conflicto").contains("offset_bottom = 97.0"),
		"cambiado en los dos: gana la plantilla y lo del sandbox queda en .conflicto")
	DirAccess.remove_absolute(root.path_join(rel) + ".conflicto")
	# Todo como estaba.
	_put_bytes(tpl, original)
	_put_bytes(popup_tpl, popup_orig)
	NovaSandbox.sync()
	check(FileAccess.get_file_as_bytes(root.path_join(rel)) == original and FileAccess.get_file_as_bytes(tpl) == original,
		"la plantilla y el sandbox vuelven a como estaban")


func _put(abs_path: String, text: String) -> void:
	_put_bytes(abs_path, text.to_utf8_buffer())


func _put_bytes(abs_path: String, bytes: PackedByteArray) -> void:
	var f := FileAccess.open(abs_path, FileAccess.WRITE)
	f.store_buffer(bytes)
	f.close()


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
	await _two_way(root)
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
