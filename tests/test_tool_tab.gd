extends Node
## Pestañas de Nova (Tool.tscn): las herramientas de batalla (y «Maps» y «Layout Map», que sustituye
## «Mapas») siguen en la lista y abren, pero no tienen pestaña; «Mapas» abre el editor de mapas; la pestaña "Escenas" lista las escenas del proyecto abierto y las ejecuta
## con el runner (que importa antes).
##   godot --headless --path . res://tests/test_tool_tab.tscn
var fails := 0

func check(c: bool, label: String) -> void:
	print(("  OK   " if c else "  FAIL ") + label)
	if not c: fails += 1

func _ready() -> void:
	var tool: Control = load("res://main/Tool/Tool.tscn").instantiate()
	add_child(tool)
	await get_tree().process_frame
	var titles: Array = tool.tools.map(func(t: ToolData) -> String: return t.title)
	var tabs: Array = []
	for i in tool.tab_bar_manager_tool.tab_count:
		tabs.append(tool.tab_bar_manager_tool.get_tab_title(i))
	check(not tabs.has("Battle Test") and not tabs.has("Battle Sim") and not tabs.has("Battle Lab"), "sin pestañas de batalla (%s)" % [tabs])
	check(tabs.has("Escenas"), "pestaña Escenas")
	# Editor de mapas (docs/EDITOR_MAPAS_DISENO.md, decisión 1): «Mapas» sustituye a «Layout Map» y
	# «Maps», que se ocultan (siguen en la lista hasta borrarlas tras la fase 4).
	check(tabs.has("Mapas") and not tabs.has("Maps") and not tabs.has("Layout Map"),
		"pestaña Mapas; Maps y Layout Map ocultas (%s)" % [tabs])
	check(titles.has("Maps") and titles.has("Layout Map"), "Maps y Layout Map siguen en la lista")
	tool.tab_bar_manager_tool.current_tab = tabs.find("Mapas")
	await get_tree().process_frame
	var tmapas: int = titles.find("Mapas")
	check(tool.current_tool_index == tmapas and tool.tool_instances[tmapas] is EditorMapas, "la pestaña Mapas abre el editor de mapas")
	var idx: int = titles.find("Battle Test")
	tool.open_tool(idx)
	await get_tree().process_frame
	check(idx >= 0 and tool.tool_instances[idx] is BattleTestTool, "Battle Test sigue funcionando (oculta)")
	# Cambiar de pestaña abre la herramienta correcta aunque haya ocultas.
	var tab_scenes: int = tabs.find("Escenas")
	tool.tab_bar_manager_tool.current_tab = tab_scenes
	await get_tree().process_frame
	var tscenes: int = titles.find("Escenas")
	check(tool.current_tool_index == tscenes and tool.tool_instances[tscenes] is SceneRunnerTool, "la pestaña Escenas abre su herramienta")
	tool.tab_bar_manager_tool.current_tab = tabs.find("Recursos")
	await get_tree().process_frame
	var tassets: int = titles.find("Recursos")
	check(tabs.has("Recursos") and tool.current_tool_index == tassets and tool.tool_instances[tassets] is AssetImportTool, "la pestaña Recursos abre el importador")

	# Con un proyecto: lista las escenas de la plantilla y ejecuta una (importando antes).
	var base := OS.get_temp_dir().path_join("nova_tabs_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	var proj := manager.project_path if manager.create_project(base, "Escenas") == OK else ""
	check(not proj.is_empty() and not DirAccess.dir_exists_absolute(proj.path_join(".godot")), "proyecto nuevo sin importar")
	if not proj.is_empty():
		NovaProject.path_project = proj
		var sr: SceneRunnerTool = tool.tool_instances[tscenes]
		sr.refresh()
		check("res://scenes/ui/bag/bag_screen.tscn" in sr._scenes and sr._main_scene == "res://scenes/system/title_screen.tscn",
			"escenas del proyecto (%d) y principal %s" % [sr._scenes.size(), sr._main_scene])
		var runner := ProjectRunner.find(get_tree())
		runner.extra_args = PackedStringArray(["--headless", "--quit-after", "30"])
		sr._select("res://scenes/ui/bag/bag_screen.tscn")
		sr.run_selected()
		check(runner._importing, "importa antes de ejecutar")
		var t := 0
		while runner._importing and t < 60 * 120:
			await get_tree().process_frame
			t += 1
		check(runner.process_id > 0 and runner.running_scene == "res://scenes/ui/bag/bag_screen.tscn", "lanza la escena (pid %d)" % runner.process_id)
		check(DirAccess.dir_exists_absolute(proj.path_join(".godot/imported")), "proyecto importado")
		runner.stop()
		# Run (sin escena): la principal.
		runner.run_project()
		t = 0
		while runner._importing and t < 60 * 120:
			await get_tree().process_frame
			t += 1
		check(runner.process_id > 0 and runner.running_scene.is_empty(), "Run lanza la escena principal")
		runner.stop()
		OS.execute("rm", ["-rf", base])
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if fails == 0 else "FALLA", fails])
	get_tree().quit(0 if fails == 0 else 1)
