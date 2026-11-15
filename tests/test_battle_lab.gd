extends Node
## Battle Lab: constructor de equipos (crear, aleatorio, importar/exportar, .tres, validar)
## y combates individuales y dobles contra la IA con equipo propio o aleatorio.
##   godot --headless --path . res://tests/test_battle_lab.tscn

const CUSTOM := """Charizard @ Charizardite X
Ability: Blaze
EVs: 252 Atk / 4 SpD / 252 Spe
Jolly Nature
- Flare Blitz
- Dragon Claw
- Roost
- Earthquake

Garchomp @ Choice Scarf
Ability: Rough Skin
Tera Type: Fire
EVs: 252 Atk / 4 SpD / 252 Spe
Jolly Nature
- Earthquake
- Outrage
- Stone Edge
- Fire Fang
"""
var failures: int = 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _first_enabled(node: Node) -> Button:
	for prefix in ["preview_default", "target_", "move_", "switch_"]:
		for c in node.find_children(prefix + "*", "Button", true, false):
			if not c.disabled and not c.is_queued_for_deletion():
				return c
	return null


## Juega el combate pulsando el primer botón habilitado. Devuelve las elecciones hechas.
func _play(lab: BattleLabTool) -> int:
	var sim := lab.sim
	sim.speed_slider.value = 0
	var choices := 0
	var frames := 0
	while sim.pid > 0 and frames < 12000:
		await get_tree().process_frame
		frames += 1
		if sim.awaiting_choice and sim.choice_panel.visible:
			var b := _first_enabled(sim.choice_box)
			if b:
				b.pressed.emit()
				choices += 1
	return choices


func _ready() -> void:
	var lab: BattleLabTool = load("res://main/Tool/battle_lab/BattleLab.tscn").instantiate()
	add_child(lab)
	var t := 0
	while not lab._ready_dex and t < 3000:
		await get_tree().process_frame
		t += 1
	check(lab._ready_dex, "el Dex se cargó")
	var me := lab.player_editor
	var ai := lab.ai_editor

	# --- constructor ---
	check(me.is_random() and ai.is_random(), "por defecto ambos equipos son aleatorios")
	me.set_random(false)
	check(not me.check_ready().is_empty(), "un equipo personalizado vacío no deja empezar")
	me._on_slot(0)
	me._on_picked("Pikachu", "species")
	check(me.sets[0]["species"] == "Pikachu" and me.sets[0]["ability"] == "Static", "al elegir especie se pone su habilidad (%s)" % me.sets[0]["ability"])
	check(me.sets[0]["teraType"] == "Electric", "teratipo por defecto = su tipo")
	me.randomize_moves()
	check((me.sets[0]["moves"] as Array).size() == 4, "4 movimientos al azar: %s" % [me.sets[0]["moves"]])
	me._on_picked("Light Ball", "item")
	me._on_picked("Thunderbolt", "move0")
	check(me.sets[0]["item"] == "Light Ball" and me.sets[0]["moves"][0] == "Thunderbolt", "objeto y movimiento elegidos")
	check(me.check_ready().is_empty(), "equipo de 1 Pokémon listo")

	check(me.import_text(CUSTOM) and me.sets.size() == 2, "importar texto de Showdown (2 Pokémon)")
	var exported := me.export_text()
	check(exported.contains("Charizardite X") and exported.contains("Tera Type: Fire"), "exportar conserva objeto y teratipo")
	check(me.validate("gen9ou").size() > 0, "validador: Charizardite X no es legal en Gen 9 OU")
	check(me.validate("gen9nationaldex").is_empty(), "validador: legal en National Dex (%s)" % [me.validate("gen9nationaldex")])

	var path := "user://battle_lab_test.tres"
	check(me.save_team(path) == OK, "guardar como BattleTeam .tres")
	var team := load(path) as BattleTeam
	check(team != null and team.members.size() == 2 and team.members[1].tera_type != null, "el .tres tiene 2 miembros con teratipo")
	ai.load_team(path)
	check(ai.export_text() == exported, "cargar el .tres da el mismo equipo")
	ai.set_random(true)

	# --- individual: equipo propio contra IA aleatoria ---
	lab.set_mode(false, 9)
	lab.seed_edit.text = "1,2,3,4"
	check(lab.start().is_empty(), "empieza el combate individual (%s)" % lab.get_format())
	var n := await _play(lab)
	var log := lab.sim.log_view.get_parsed_text()
	check(lab.sim.pid <= 0 and not lab.sim.winner.is_empty(), "individual terminado, ganador: %s (%d elecciones)" % [lab.sim.winner, n])
	check(log.contains("Charizard"), "mi Charizard está en el combate")
	check(lab.sim.runner == null and lab.sim.sides["p1"]["name"] == "Tú", "el jugador se llama «Tú»")

	# --- dobles: equipo aleatorio editable contra equipo propio de la IA ---
	lab.set_mode(true, 9)
	me.randomize_team("5,6,7,8")
	check(me.sets.size() == 6 and not me.is_random(), "equipo aleatorio cargado en el editor (6)")
	ai.import_text(CUSTOM)
	lab.seed_edit.text = "9,10,11,12"
	check(lab.start().is_empty(), "empieza el combate doble (%s)" % lab.get_format())
	n = await _play(lab)
	log = lab.sim.log_view.get_parsed_text()
	check(lab.sim.is_doubles and lab.sim.pid <= 0 and not lab.sim.winner.is_empty(), "dobles terminado, ganador: %s (%d elecciones)" % [lab.sim.winner, n])
	check(log.contains("Garchomp"), "el equipo propio de la IA está en el combate")

	# --- otra generación, IA contra IA, ambos aleatorios ---
	lab.set_mode(false, 4)
	me.set_random(true)
	ai.set_random(true)
	lab.control_opt.select(1)
	lab.seed_edit.text = "3,3,3,3"
	check(lab.start().is_empty(), "IA contra IA en %s" % lab.get_format())
	await _play(lab)
	check(not lab.sim.winner.is_empty(), "Gen 4 IA contra IA terminado: %s" % lab.sim.winner)

	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)
