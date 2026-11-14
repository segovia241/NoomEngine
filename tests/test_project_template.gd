extends Node
## Crea un proyecto nuevo con NovaProjectManager y comprueba que el sistema de
## batalla viaja dentro y funciona en ese proyecto (abre Godot sobre él).
##   godot --headless --path . res://tests/test_project_template.tscn

var failures: int = 0

const PROBE_SCRIPT: String = """extends Node
func _ready() -> void:
	var ok: bool = true
	var g: BattleSpecies = BattleDex.get_species("Garchomp")
	ok = ok and g != null and g.get_base_stat_total() == 600
	ok = ok and BattleType.get_effectiveness("Ice", g.types) == 2
	ok = ok and BattleType.get_immunity("Ground", ["Flying"]) == false
	var n: BattleNature = BattleDex.get_nature("Adamant")
	var stats: Dictionary = BattleStats.calculate_all(g.base_stats, {}, {"hp": 0}, 100, n)
	ok = ok and stats["atk"] == 325 and stats["hp"] == 357
	ok = ok and BattleMove.new() != null and BattlePRNG.new("1,2,3,4").next_u32() == 2030470262
	print("PROBE ", "OK" if ok else "FAIL", " atk=", stats["atk"])
	get_tree().quit(0 if ok else 1)
"""


const TITLE_PROBE_SCRIPT: String = """extends Node
func _ready() -> void:
	var ok: bool = true
	ok = ok and ProjectSettings.get_setting("display/window/size/viewport_width") == 640
	ok = ok and ProjectSettings.get_setting("display/window/size/viewport_height") == 360
	ok = ok and ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter") == 0
	ok = ok and ProjectSettings.get_setting("display/window/stretch/scale_mode") == "integer"
	var main_path: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var packed: PackedScene = load(main_path)
	ok = ok and packed != null
	var title: Node = packed.instantiate()
	add_child(title)
	ok = ok and title.get_node("Title").texture != null and title.get_node("Music").stream != null
	# Saltar splashes con Aceptar hasta llegar al título
	var t: float = 0.0
	while title.state != 1 and t < 15.0:
		var ev := InputEventAction.new()
		ev.action = "ui_accept"
		ev.pressed = true
		Input.parse_input_event(ev)
		await get_tree().create_timer(0.25).timeout
		t += 0.25
	ok = ok and title.state == 1
	print("TITLE ", "OK" if ok else "FAIL", " main=", main_path, " state=", title.state)
	get_tree().quit(0 if ok else 1)
"""


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base: String = OS.get_temp_dir().path_join("nova_template_test_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)

	var manager := NovaProjectManager.new()
	var err: Error = manager.create_project(base, "Proyecto Prueba")
	check(err == OK, "create_project OK (%d)" % err)
	var proj: String = manager.project_path

	for rel in ["addons/nova_battle/sim/battle_prng.gd", "addons/nova_battle/sim/battle_utils.gd",
			"addons/nova_battle/data/battle_dex.gd", "addons/nova_battle/data/battle_type.gd",
			"addons/nova_battle/data/battle_nature.gd", "addons/nova_battle/data/battle_stats.gd",
			"addons/nova_battle/data/gen9/species.json", "addons/nova_battle/data/gen9/moves.json",
			"addons/nova_battle/data/gen9/types.json", "addons/nova_battle/data/gen9/natures.json",
			"addons/NovaTest/map_entity.gd"]:
		check(FileAccess.file_exists(proj.path_join(rel)), "copiado: " + rel)

	for rel in ["scenes/system/title_screen.tscn", "scripts/system/title_screen.gd",
			"graphics/titles/title.png", "graphics/titles/start.png", "audio/bgm/title.ogg"]:
		check(FileAccess.file_exists(proj.path_join(rel)), "copiado: " + rel)

	# Probar que funciona DENTRO del proyecto nuevo
	var f := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	f.store_string(PROBE_SCRIPT)
	f.close()
	f = FileAccess.open(proj.path_join("probe.tscn"), FileAccess.WRITE)
	f.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	f.close()
	f = FileAccess.open(proj.path_join("title_probe.gd"), FileAccess.WRITE)
	f.store_string(TITLE_PROBE_SCRIPT)
	f.close()
	f = FileAccess.open(proj.path_join("title_probe.tscn"), FileAccess.WRITE)
	f.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://title_probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	f.close()

	var exe: String = OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["120", exe, "--headless", "--editor", "--path", proj, "--quit"], out, true)  # importa y registra clases
	out = []
	var code: int = OS.execute("timeout", ["60", exe, "--headless", "--path", proj, "res://probe.tscn"], out, true)
	var log_text: String = "".join(out)
	check(code == 0 and "PROBE OK" in log_text, "el sistema de batalla funciona en el proyecto nuevo (código %d)" % code)
	if code != 0:
		print(log_text.left(1500))

	out = []
	code = OS.execute("timeout", ["60", exe, "--headless", "--path", proj, "res://title_probe.tscn"], out, true)
	log_text = "".join(out)
	check(code == 0 and "TITLE OK" in log_text, "la escena de título (640x360, pixel art) arranca y llega al título (código %d)" % code)
	if code != 0:
		print(log_text.left(1500))

	_remove_recursive(base)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _remove_recursive(path: String) -> void:
	for d in DirAccess.get_directories_at(path):
		_remove_recursive(path.path_join(d))
	for fl in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(fl))
	DirAccess.remove_absolute(path)
