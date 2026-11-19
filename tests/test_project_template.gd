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
	# Dex como resources dentro del proyecto
	var counts := [BattleDex.get_all_ids("species").size(), BattleDex.get_all_ids("moves").size(), BattleDex.get_all_ids("abilities").size(), BattleDex.get_all_ids("items").size()]
	ok = ok and counts == [1518, 954, 321, 587]
	ok = ok and BattleDex.get_move("thunderbolt").get_type_name() == "Electric" and BattleDex.get_move("thunderbolt").secondaries[0].status == "par"
	ok = ok and g.abilities["H"].name == "Rough Skin" and g.can_learn("earthquake")
	ok = ok and BattleDex.get_ability("technician").has_method("on_base_power") and BattleDex.get_ability("technician").pending_callbacks.is_empty()
	# Crear resources nuevos en el proyecto, como se haría desde el editor
	var mv := BattleMove.new()
	mv.name = "Proyecto Move"
	mv.type = BattleDex.get_type("dragon")
	mv.base_power = 120
	var blaze := StatModifierEffect.new()
	mv.effects.append(blaze)
	ok = ok and ResourceSaver.save(mv, "res://data/dex/moves/proyectomove.tres") == OK
	var sp: BattleSpecies = BattleDex.get_species("gible").duplicate()
	sp.id = &"novamon"
	sp.name = "Novamon"
	sp.types = [BattleDex.get_type("fire")]
	ok = ok and ResourceSaver.save(sp, "res://data/dex/species/novamon.tres") == OK
	BattleDex.clear_cache()
	var mv2 := BattleDex.get_move("proyectomove")
	var sp2 := BattleDex.get_species("Novamon")
	ok = ok and mv2 != null and mv2.base_power == 120 and mv2.get_type_name() == "Dragon" and mv2.effects[0] is StatModifierEffect
	ok = ok and sp2 != null and sp2.get_type_names() == ["Fire"] and sp2.can_learn("dragonclaw")
	ok = ok and BattleDex.get_all_ids("species").size() == 1519
	# Editar un resource base y releerlo
	var tb := BattleDex.get_move("thunderbolt")
	tb.base_power = 95
	ok = ok and ResourceSaver.save(tb) == OK
	ok = ok and FileAccess.get_file_as_string("res://data/dex/moves/thunderbolt.tres").contains("base_power = 95")
	# Motor nativo: un combate con el movimiento creado en este proyecto
	var bs := PSBattleStream.new()
	bs.write('>start {"formatid":"gen9customgame","seed":"1,2,3,4"}')
	bs.write('>player p1 {"name":"A","team":"Garchomp|||roughskin|proyectomove|||||||"}')
	bs.write('>player p2 {"name":"B","team":"Blissey|||naturalcure|softboiled|||||||"}')
	bs.write(">p1 team 1")
	bs.write(">p2 team 1")
	bs.write(">p1 move 1")
	bs.write(">p2 move 1")
	var native_log := "\n".join(bs.get_log())
	var used_new_move := native_log.contains("|move|p1a: Garchomp|Proyecto Move|p2a: Blissey")
	ok = ok and used_new_move
	# Y un combate real de Showdown repetido en el proyecto da el mismo log
	var fx: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://fixture.json"))
	var rs := PSBattleStream.new()
	for line in fx["inputLog"]:
		rs.write(line)
	var a: Array = rs.get_log().filter(func(l): return not String(l).begins_with("|t:|"))
	var b: Array = fx["log"].filter(func(l): return not String(l).begins_with("|t:|"))
	var same := a == b
	ok = ok and same
	print("PROBE ", "OK" if ok else "FAIL", " atk=", stats["atk"], " counts=", counts, " nuevo_mov_en_combate=", used_new_move, " fixture_identico=", same)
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


const RPG_PROBE_SCRIPT: String = """extends Node
func _ready() -> void:
	var ok := true
	ok = ok and ProjectSettings.get_setting("physics/common/physics_ticks_per_second") == 60
	ok = ok and InputMap.has_action("nova_a") and InputMap.has_action("nova_up")
	var title: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	# Título -> menú de inicio -> NUEVA PARTIDA -> presentación -> mapa de prueba.
	var menu_scene: String = title.instantiate().next_scene
	ok = ok and menu_scene == "res://scenes/system/start_menu/start_menu.tscn"
	var next_scene: String = load(menu_scene).instantiate().new_game_scene
	ok = ok and next_scene == "res://scenes/system/new_game_intro.tscn"
	var map_scene: String = load(next_scene).instantiate().next_scene
	ok = ok and map_scene == "res://scenes/maps/map_test.tscn"
	var map: RpgMap = load(map_scene).instantiate()
	map.auto_step = false
	add_child(map)
	var p := map.player
	ok = ok and p != null and map.objects.size() >= 8 and map.permissions != null
	ok = ok and p.graphics.texture.get_size() == Vector2(96, 128) and p.graphics.frame_size == Vector2i(32, 32)
	var start := p.current_coords
	# Gira y anda dos casillas a la izquierda (8 + 32 fotogramas)
	for i in 40:
		map.forced_held_keys = RpgInput.LEFT
		map.read_keys(); map.step()
	for i in 20:
		map.forced_held_keys = 0
		map.read_keys(); map.step()
	ok = ok and p.current_coords == start + Vector2i(-2, 0)
	# Hacia abajo acaba chocando (árboles del borde) sin pisar nunca una casilla bloqueada
	var blocked := 0
	var walked_blocked := false
	for i in 400:
		map.forced_held_keys = RpgInput.DOWN
		map.read_keys(); map.step()
		walked_blocked = walked_blocked or map.get_collision_at(p.current_coords.x, p.current_coords.y) != 0
		if p.movement_action_id == RpgConst.MOVEMENT_ACTION_WALK_IN_PLACE_SLOW_DOWN:
			blocked += 1
	ok = ok and blocked > 0 and not walked_blocked
	# El tileset tiene comportamientos (agua del estanque de la zona de pruebas)
	ok = ok and map.get_metatile_behavior_at(63 + 4, 4 + 3) == RpgConst.MB_POND_WATER and map.get_elevation_at(67, 7) == 1
	print("RPG ", "OK" if ok else "FAIL", " start=", start, " now=", p.current_coords, " blocked=", blocked, " objs=", map.objects.size())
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
			"addons/nova_battle/data/battle_move.gd", "addons/nova_battle/data/battle_move.gd.uid",
			"addons/nova_battle/effects/battle_events.gd", "addons/nova_battle/effects/common/stat_modifier_effect.gd",
			"addons/nova_battle/dex/abilities/technician.gd", "data/dex/species/garchomp.tres",
			"data/dex/moves/thunderbolt.tres", "data/dex/types/fire.tres", "data/dex/conditions/brn.tres",
			"addons/NovaTest/map_entity.gd"]:
		check(FileAccess.file_exists(proj.path_join(rel)), "copiado: " + rel)

	for rel in ["scenes/system/title_screen.tscn", "scripts/system/title_screen.gd",
			"graphics/titles/title.png", "graphics/titles/start.png", "audio/bgm/title.ogg"]:
		check(FileAccess.file_exists(proj.path_join(rel)), "copiado: " + rel)

	# Clases idénticas: cada addon y cada .tres del Dex de Nova está en el proyecto byte a
	# byte (mismos .gd y .gd.uid), sin archivos de más.
	var sources := {"res://addons/nova_battle": ["addons/nova_battle", ["gd", "uid", "json", "gdshader"]],
		"res://addons/NovaTest": ["addons/NovaTest", ["gd", "uid", "json", "gdshader"]],
		"res://addons/nova_rpg": ["addons/nova_rpg", ["gd", "uid", "json", "gdshader"]],
		"res://data/dex": ["data/dex", ["tres", "res"]]}
	for src in sources:
		var want: Dictionary = {}
		NovaTemplateArchive.collect(src, sources[src][0], sources[src][1], want)
		var got: Dictionary = {}
		NovaTemplateArchive.collect(proj.path_join(sources[src][0]), sources[src][0], [], got)
		var diff: Array = []
		for rel in want:
			if not got.has(rel) or got[rel] != want[rel]:
				diff.append(rel)
		var extra: Array = got.keys().filter(func(k): return not want.has(k))
		check(want.size() > 0 and diff.is_empty() and extra.is_empty(),
			"%s idéntico a Nova (%d archivos; distintos %d, de más %d) %s" % [sources[src][0], want.size(), diff.size(), extra.size(), str(diff.slice(0, 3) + extra.slice(0, 3))])

	for rel in ["addons/nova_rpg/object_event.gd", "addons/nova_rpg/player_avatar.gd", "scenes/maps/map_test.tscn",
			"data/tilesets/emerald.tres", "data/tilesets/permissions.tres", "graphics/characters/pokedestiny/test_player_ow.png", "data/characters/player_normal.tres"]:
		check(FileAccess.file_exists(proj.path_join(rel)), "copiado: " + rel)

	DirAccess.copy_absolute(ProjectSettings.globalize_path("res://tests/fixtures/battles/doubles_001.json"), proj.path_join("fixture.json"))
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
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", proj], out, true)  # importa y registra clases
	var editor_log: String = "".join(out)
	var uid_problems: PackedStringArray = []
	for line in editor_log.split("\n"):
		if "UID" in line or "SCRIPT ERROR" in line or "Parse Error" in line or "Failed loading resource" in line:
			uid_problems.append(line)
	check(uid_problems.is_empty(), "el editor abre el proyecto sin errores de UID/scripts")
	for l in uid_problems.slice(0, 10):
		print("      ", l)
	# El editor registra en el proyecto las mismas clases (nombre, base y ruta) que en Nova
	var nova_classes := _addon_classes(ProjectSettings.get_global_class_list())
	var cache := ConfigFile.new()
	cache.load(proj.path_join(".godot/global_script_class_cache.cfg"))
	var proj_classes := _addon_classes(cache.get_value("", "list", []))
	check(nova_classes.size() > 100 and proj_classes == nova_classes,
		"clases registradas idénticas a Nova (%d en Nova, %d en el proyecto)" % [nova_classes.size(), proj_classes.size()])
	out = []
	var code: int = OS.execute("timeout", ["300", exe, "--headless", "--path", proj, "res://probe.tscn"], out, true)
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

	f = FileAccess.open(proj.path_join("rpg_probe.gd"), FileAccess.WRITE)
	f.store_string(RPG_PROBE_SCRIPT)
	f.close()
	f = FileAccess.open(proj.path_join("rpg_probe.tscn"), FileAccess.WRITE)
	f.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://rpg_probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	f.close()
	out = []
	code = OS.execute("timeout", ["120", exe, "--headless", "--path", proj, "res://rpg_probe.tscn"], out, true)
	log_text = "".join(out)
	check(code == 0 and "RPG OK" in log_text, "la escena base del RPG carga y se juega (código %d)" % code)
	if code != 0 or not "RPG OK" in log_text:
		print(log_text.left(1500))

	_remove_recursive(base)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


## Clases de los addons copiados: "Nombre <- Base @ ruta", ordenadas.
func _addon_classes(list: Array) -> Array:
	var out: Array = []
	for c in list:
		var path := String(c["path"])
		if path.begins_with("res://addons/nova_battle/") or path.begins_with("res://addons/NovaTest/") \
				or path.begins_with("res://addons/nova_rpg/"):
			out.append("%s <- %s @ %s" % [c["class"], c["base"], path])
	out.sort()
	return out


func _remove_recursive(path: String) -> void:
	for d in DirAccess.get_directories_at(path):
		_remove_recursive(path.path_join(d))
	for fl in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(fl))
	DirAccess.remove_absolute(path)
