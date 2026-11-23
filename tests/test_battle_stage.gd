extends Node
## Escenario de combate en un proyecto nuevo: los escenarios de la plantilla (fondo, suelos,
## música), la vista previa sin combate, las posiciones de individual/dobles/triples, la cámara
## (se mueve y vuelve; desactivada no se mueve), crear un escenario nuevo en el proyecto y usarlo,
## y el combate de la plantilla dibujado sobre el escenario.
##   godot --headless --path . res://tests/test_battle_stage.tscn

var failures := 0

const PROBE := """extends Node
var fails := []

func check(c: bool, label: String) -> void:
	print(("  OK   " if c else "  FAIL ") + label)
	if not c: fails.append(label)

func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _ready() -> void:
	# 1. Escenarios de la plantilla
	var ids := BattleStage.list_ids()
	check(ids.size() == 51, "51 escenarios (%d)" % ids.size())
	var complete := 0
	for id in ids:
		var s := BattleStage.load_id(id)
		if s and s.backdrop and s.backdrop.background and s.backdrop.player_base and s.backdrop.enemy_base and s.music and not s.display_name.is_empty():
			complete += 1
	check(complete == ids.size(), "todos con fondo, 2 suelos, música y nombre (%d)" % complete)
	check(BattleStage.load_id("field").backdrop.background.get_size() == Vector2(512, 288), "fondo de 512x288")
	check(BattleStage.load_id("nada") == null, "id inexistente -> null")

	# 2. Posiciones (Battle::Scene.pbBattlerPosition)
	check(BattleStageView.battler_position(0, 1) == Vector2(128, 304) and BattleStageView.battler_position(1, 1) == Vector2(384, 176), "individual")
	check(BattleStageView.battler_position(2, 2) == Vector2(160, 320) and BattleStageView.battler_position(3, 2) == Vector2(352, 160), "dobles")
	var dv := BattleStageView.new()
	dv.player_side_size = 2
	dv.foe_side_size = 2
	check(is_equal_approx(dv.slot_position(2).x - dv.slot_position(0).x, 80.0 * dv.doubles_player_spread) and is_equal_approx(dv.slot_position(1).x - dv.slot_position(3).x, 80.0 * dv.doubles_foe_spread) and is_equal_approx(dv.slot_position(0).y, dv.slot_position(2).y) and is_equal_approx(dv.slot_position(1).y, dv.slot_position(3).y), "dobles: más separados (jugador ×%.1f, rival ×%.1f)" % [dv.doubles_player_spread, dv.doubles_foe_spread])
	check(dv.doubles_player_spread > 1.0 and dv.doubles_foe_spread > 1.0, "dobles: separación mayor que la de Essentials")
	check(is_equal_approx(dv.base_scale(0), 1.5) and is_equal_approx(dv.base_scale(2), 1.5) and is_equal_approx(dv.base_scale(1), 1.0), "dobles: los del jugador a ×1,5")
	dv.player_side_size = 1
	check(is_equal_approx(dv.base_scale(0), 1.5) and is_equal_approx(dv.base_scale(1), 1.0), "individual: el del jugador también a ×1,5, el rival a ×1")
	dv.free()
	check(BattleStageView.battler_position(4, 3) == Vector2(208, 320) and BattleStageView.battler_position(5, 3) == Vector2(304, 160), "triples")

	# 3. Vista previa sin combate
	var preview: Node = load("res://scenes/battle/battle_stage_preview.tscn").instantiate()
	add_child(preview)
	await wait(1.8)
	var view: BattleStageView = preview.get_node("Stage")
	check(view.stage != null and view.stage.get_id() == "field", "la vista previa abre el escenario field")
	check(view.music_player.stream != null, "música del escenario")
	check(is_equal_approx(view.world.scale.x, 1.0), "encuadre normal a escala 1:1 (zoom %s)" % view.world.scale.x)
	check(absf(view.world.position.y + 288.0 - view.visible_height) <= 1.0, "el borde del fondo toca la caja de mensajes")
	check(view.world.position.y <= 0.0, "no se ve nada por encima del fondo")
	check(view.has_battler(0) and view.has_battler(1), "un Pokémon por lado")
	var spr: Sprite2D = view.get_battler(0).get_node("Sprite")
	check(spr.texture != null and (spr.texture.resource_path.ends_with("back/pikachu.png") or spr.texture.resource_path.ends_with("animated/pikachu/back.png")), "sprite de espalda de Pikachu (%s)" % spr.texture.resource_path)
	var f0: int = spr.frame
	await wait(0.4)
	check(spr is AnimatedSpeciesSprite and (spr as AnimatedSpeciesSprite).is_animated() and spr.hframes > 1 and spr.frame != f0, "animado: %d fotogramas (fotograma %d -> %d)" % [spr.hframes * spr.vframes, f0, spr.frame])
	var pinfo: Dictionary = (spr as AnimatedSpeciesSprite).info
	check(not (pinfo.get("timeline", []) as Array).is_empty() and pinfo["size"] != Vector2i(160, 160), "hoja de B2W2: celdas de su tamaño y línea de tiempo del .json (%s)" % [pinfo["size"]])
	var pt := 0.0
	var pseq := []
	for f in pinfo["timeline"]:
		pseq.append(SpeciesSprites.frame_at(pinfo, pt))
		pt += float(f[1]) / 60.0
	var pexp := []
	for f in pinfo["timeline"]:
		pexp.append(int(f[0]))
	check(pseq == pexp and SpeciesSprites.frame_at(pinfo, SpeciesSprites.cycle_time(pinfo) + 0.001) == pexp[int(pinfo["loop_start"])], "frame_at sigue la línea de tiempo y vuelve al bucle")
	view.set_battler(1, "missingno", "MissingNo")
	check(view.get_battler(1).get_node("Sprite").texture == null and view.get_battler(1).get_child_count() > 1, "sin sprite: silueta con nombre")
	view.player_side_size = 2
	view.foe_side_size = 2
	preview._place_battlers()
	check(is_equal_approx(view.get_battler(2).position.y, view.get_battler(0).position.y) and is_equal_approx(view.get_battler(1).position.y, view.get_battler(3).position.y), "dobles en la vista: los dos de cada lado a la misma altura (%s %s / %s %s)" % [view.get_battler(0).position, view.get_battler(2).position, view.get_battler(1).position, view.get_battler(3).position])
	check(is_equal_approx(view.get_battler(2).position.x, 128 + 32 * view.doubles_player_spread + view.doubles_player_shift.x) and is_equal_approx(view.get_battler(3).position.x, 384 - 32 * view.doubles_foe_spread + view.doubles_foe_shift.x), "dobles en la vista: separados y desplazados (jugador a la izquierda, rivales a la derecha)")
	check(view.doubles_player_shift.x < 0 and view.doubles_foe_shift.x > 0, "dobles: jugador más a la izquierda, rivales más a la derecha")
	check(is_equal_approx(view.get_battler(2).scale.x, view.player_scale) and is_equal_approx(view.get_battler(3).scale.x, 1.0), "dobles en la vista: los del jugador más grandes (%s)" % view.get_battler(2).scale)
	check(view.get_battler(2).z_index > view.get_battler(0).z_index and view.get_battler(1).z_index > view.get_battler(3).z_index, "orden de dibujo de Essentials")
	var base_z: int = maxi(view._player_base.z_index, view._foe_base.z_index)
	check(view.get_battler(3).z_index > base_z and view.get_battler(2).z_index > base_z, "en dobles todos por encima de las plataformas (%d, %d > %d)" % [view.get_battler(3).z_index, view.get_battler(2).z_index, base_z])
	# Una animación de Essentials (parálisis) no le quita la escala ×1,5 al del jugador.
	view.set_battler(2, "pikachu", "Pikachu")
	view._layout_battlers()
	GameSettings.set_value("battle_animations", true)
	var anim_p = view.play_animation("paralysis", 2)
	var min_sc := 99.0
	for i in 40:
		await get_tree().process_frame
		if view.get_battler(2) != null:
			min_sc = minf(min_sc, view.get_battler(2).scale.x)
	if anim_p != null and is_instance_valid(anim_p):
		await anim_p.finished
	check(anim_p != null and min_sc > view.player_scale * 0.9, "la animación de parálisis no encoge al del jugador en dobles (mín. %.2f)" % min_sc)
	check(is_equal_approx(view.get_battler(2).scale.x, view.player_scale), "y al acabar sigue a ×%.1f (%.2f)" % [view.player_scale, view.get_battler(2).scale.x])
	view.foe_side_size = 3
	view.set_battler(5, "eevee", "Eevee")
	check(view.get_battler(5).z_index > base_z, "y en triples (%d > %d)" % [view.get_battler(5).z_index, base_z])
	view.foe_side_size = 2

	# Marcadores editables: mover FoeSpot mueve su suelo y sus Pokémon.
	var foe_spot: Marker2D = view.get_node("World/FoeSpot")
	var foe_base: Sprite2D = view.get_node("World/FoeSpot/EnemyBase")
	check(foe_spot.owner == preview and foe_base.texture != null, "World/FoeSpot y su suelo son nodos de la escena")
	check(not foe_base.visible and not view.get_node("World/PlayerSpot/PlayerBase").visible, "suelos ocultos (show_bases), pero siguen en la escena")
	var base_global := foe_base.global_position
	foe_spot.position += Vector2(20, -10)
	view._layout_battlers()
	check(view.get_battler(1).position.is_equal_approx(Vector2(384, 176) + Vector2(48 * view.doubles_foe_spread, 0) + view.doubles_foe_shift + Vector2(20, -10)), "mover FoeSpot mueve al Pokémon rival (%s)" % view.get_battler(1).position)
	check(foe_base.global_position.is_equal_approx(base_global + Vector2(20, -10)), "y su suelo")
	foe_spot.position -= Vector2(20, -10)
	view._layout_battlers()

	# 4. Cámara
	var base_pos := view.world.position
	view.camera.attack(0, 3)
	await wait(0.45)
	check(view.world.scale.x > 1.05, "ataque: se acerca (zoom %.2f)" % view.world.scale.x)
	await wait(view.camera.attack_duration())
	check(is_equal_approx(view.world.scale.x, 1.0) and view.world.position == base_pos, "vuelve al encuadre normal")
	view.camera.wide()
	await wait(0.5)
	check(view.world.scale.x < 0.95, "plano general (zoom %.2f)" % view.world.scale.x)
	check(view.world.position.y <= 0.5, "plano general: nada por encima del fondo")
	var vis_bottom := (view.visible_height - view.world.position.y) / view.world.scale.y
	check(vis_bottom <= 288.5, "la cámara no enseña nada por debajo del fondo (%.1f)" % vis_bottom)
	view.camera_enabled = false
	view.camera.attack(0, 3)
	await wait(0.45)
	check(is_equal_approx(view.world.scale.x, 1.0) and view.world.position == base_pos, "cámara desactivada: no se mueve")
	view.camera_enabled = true
	view.stage.camera_enabled = false
	check(not view.is_camera_enabled(), "se desactiva por escenario")
	view.stage.camera_enabled = true
	ProjectSettings.set_setting("nova_battle/camera/enabled", false)
	check(not view.is_camera_enabled(), "se desactiva para todo el proyecto")
	ProjectSettings.set_setting("nova_battle/camera/enabled", true)
	check(view.is_camera_enabled(), "activa por defecto")
	check(ProjectSettings.get_setting("nova_battle/camera/enabled", null) == true, "ajuste en project.godot")

	# 5. Escenario nuevo creado en el proyecto
	var bd := BattleBackdrop.new()
	bd.background = load("res://graphics/battlebacks/snow_bg.png")
	bd.player_base = load("res://graphics/battlebacks/sand_base0.png")
	bd.enemy_base = load("res://graphics/battlebacks/grass_base1.png")
	check(ResourceSaver.save(bd, "res://data/battle_backdrops/mi_fondo.tres") == OK, "guardar backdrop nuevo")
	var st := BattleStage.new()
	st.display_name = "Mi escenario"
	st.backdrop = load("res://data/battle_backdrops/mi_fondo.tres")
	st.music = load("res://audio/bgm/battle_trainer.ogg")
	st.camera = BattleCameraSettings.new()
	st.camera.target_zoom = 1.5
	check(ResourceSaver.save(st, "res://data/battle_stages/mi_escenario.tres") == OK, "guardar escenario nuevo")
	check(BattleStage.list_ids().has("mi_escenario"), "aparece en la lista")
	var st2 := BattleStage.load_id("mi_escenario")
	view.stage = st2
	await wait(0.1)
	check(st2.display_name == "Mi escenario" and st2.camera.target_zoom == 1.5, "se relee con sus ajustes")
	check((view.get_node("World/Background") as Sprite2D).texture.resource_path.ends_with("snow_bg.png"), "la vista dibuja el escenario nuevo")
	preview.queue_free()

	# 6. El combate de la plantilla usa el escenario elegido
	GameState.battle_stage_id = "mi_escenario"
	var battle: Node = load("res://scenes/battle/battle_scene.tscn").instantiate()
	battle.battle_seed = "1,2,3,4"
	add_child(battle)
	check(battle.view.stage.display_name == "Mi escenario", "combate con GameState.battle_stage_id")
	for n in ["%MessageBox", "%MessageLabel", "%CommandPanel", "%PartyPanel", "%FoeHud", "%PlayerHud", "%BottomBar", "Stage/World/PlayerSpot"]:
		check(battle.get_node(n).owner == battle, "nodo de la escena de combate: " + n)
	var t := 0
	while battle.mode != 2 and t < 60 * 120:
		await get_tree().physics_frame
		Input.action_press("nova_a") if t % 2 == 0 else Input.action_release("nova_a")
		t += 1
	Input.action_release("nova_a")
	check(battle.mode == 2, "llega al menú de acción")
	check(battle.view.has_battler(0) and battle.view.has_battler(1), "los dos Pokémon en el escenario")
	check(battle.view.get_battler(0).position.is_equal_approx(battle.view.get_node("World/PlayerSpot").position + battle.view.player_offset), "individual: el del jugador bajado como en dobles (%s)" % battle.view.get_battler(0).position)
	var below: Sprite2D = battle.view.get_node("World/BackgroundBelow1")
	check(below.visible and below.texture != null and below.flip_v and is_equal_approx(below.position.y, battle.view.get_backdrop_size().y), "fondo volteado debajo del borde de abajo (se ve a través de la caja)")
	check(is_equal_approx(battle.view.get_battler(0).scale.x, 1.5) and is_equal_approx(battle.view.get_battler(1).scale.x, 1.0), "individual: el Pokémon del jugador a ×1,5 (%s), el rival a ×1" % battle.view.get_battler(0).scale)
	await wait(0.6)
	check(is_equal_approx(battle.view.world.scale.x, 1.0), "en el menú, encuadre normal")
	# La última pulsación de A de la espera puede haber abierto LUCHAR: vuelve al menú de acción.
	battle.cursor = 0
	battle._open_main()
	await get_tree().process_frame
	var items: Node = battle.get_node("%CommandItems")
	check(battle.get_node("%CommandPanel").visible and items.visible and items.get_child_count() == 4 and items.get_child(0) is Label, "menú de acción: cuatro opciones de texto en %CommandItems")
	check(items.get_child_count() == 4 and items.get_child(0).text == "> LUCHAR" and items.get_child(3).text.ends_with("HUIR"), "LUCHAR elegido con su marca (%s)" % (items.get_child(0).text if items.get_child_count() > 0 else "-"))
	check(not battle.get_node("%MainCommands").visible and not battle.get_node("%MenuCursor").visible, "sin las placas ni el cursor de la pantalla táctil")
	var fondo: ColorRect = battle.get_node("%MessageBox/Fondo")
	check(fondo.color.a < 0.9 and absf(fondo.color.r - fondo.color.b) < 0.1 and fondo.color.r > 0.3 and fondo.color.r < 0.6, "caja de mensajes: fondo gris medio transparente (%s)" % fondo.color)
	check(battle.get_node("%MessageBox").get_node_or_null("Escala/Marco") == null and not battle.get_node("%BottomBar").visible, "sin marco ni franja de abajo")
	battle._update_menu(RpgInput.RIGHT)
	check(battle.cursor == 1, "derecha desde LUCHAR: MOCHILA (%d)" % battle.cursor)
	battle._update_menu(RpgInput.DOWN)
	check(battle.cursor == 3, "abajo desde MOCHILA: HUIR (%d)" % battle.cursor)
	battle._update_menu(RpgInput.LEFT)
	check(battle.cursor == 2, "izquierda: POKéMON (%d)" % battle.cursor)
	battle._update_menu(RpgInput.UP)
	check(battle.cursor == 0, "arriba: LUCHAR (%d)" % battle.cursor)
	battle._open_moves()
	await get_tree().process_frame
	check(items.get_child_count() > 0 and items.get_child(0) is Label and items.get_child(0).text.contains("/"), "movimientos en texto con sus PP (%s)" % (items.get_child(0).text if items.get_child_count() > 0 else "-"))
	battle._update_menu(RpgInput.A)
	await get_tree().process_frame
	check(not battle.get_node("%CommandPanel").visible, "al elegir el ataque desaparece el menú de abajo")
	check(not battle.get_node("%MessageBox").visible or not battle.get_node("%MessageLabel").text.is_empty(), "la caja solo se ve con un mensaje")
	check(battle.get_node("%PlayerHud").visible and battle.get_node("%FoeHud").visible, "cuadros de PS visibles")
	check(battle.get_node("%PlayerHud/HpDigits/Digit5").texture != null or battle.get_node("%PlayerHud/HpDigits/Digit2").texture != null, "PS del jugador en números")
	print("PROBE ", "OK" if fails.is_empty() else "FAIL " + str(fails))
	get_tree().quit(0 if fails.is_empty() else 1)
"""


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base := NovaTemp.dir().path_join("nova_stage_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "Escenario") == OK, "proyecto creado")
	var proj := manager.project_path
	for f in ["scenes/battle/battle_stage_preview.tscn", "data/battle_stages/field.tres", "graphics/battlebacks/field_bg.png",
			"audio/bgm/battle_wild.ogg", "addons/nova_battle/stage/battle_stage_view.gd"]:
		check(FileAccess.file_exists(proj.path_join(f)), "en el proyecto: " + f)
	var fl := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(PROBE)
	fl.close()
	fl = FileAccess.open(proj.path_join("probe.tscn"), FileAccess.WRITE)
	fl.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	fl.close()
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", proj], out, true)
	out = []
	var code := OS.execute("timeout", ["600", exe, "--headless", "--path", proj, "res://probe.tscn"], out, true)
	var text := "".join(out)
	for line in text.split("\n"):
		if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or "SCRIPT ERROR" in line or line.begins_with("ERROR") or "Parse Error" in line:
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
