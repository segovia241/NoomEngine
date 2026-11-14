extends Node
## Mecánicas especiales con el panel de elección real (botones por nombre):
## Mega, Ultra Burst, Z, Dynamax/Gigamax, Tera, en singles y dobles.
##   godot --headless --path . res://tests/test_battle_mechanics.tscn

var failures: int = 0
var scene: BattleSimTool

const BULKY := "Blissey @ Leftovers\nAbility: Natural Cure\nEVs: 252 HP\n- Soft-Boiled\n- Seismic Toss\n"
const BULKY2 := "Snorlax @ Leftovers\nAbility: Thick Fat\nEVs: 252 HP\n- Rest\n- Body Slam\n"
const CHARIZARD_X := "Charizard @ Charizardite X\nAbility: Blaze\n- Flare Blitz\n- Dragon Claw\n- Roost\n- Earthquake\n"
const PIKACHU_Z := "Pikachu @ Electrium Z\nAbility: Static\n- Thunderbolt\n- Surf\n- Protect\n- Volt Switch\n"
const NECROZMA := "Necrozma-Dusk-Mane @ Ultranecrozium Z\nAbility: Prism Armor\n- Sunsteel Strike\n- Photon Geyser\n- Earthquake\n- Swords Dance\n"
const CHARIZARD_GMAX := "Charizard @ Life Orb\nAbility: Blaze\nGigantamax: Yes\n- Flare Blitz\n- Dragon Claw\n- Roost\n- Earthquake\n"
const GARCHOMP_TERA := "Garchomp @ Choice Band\nAbility: Rough Skin\nTera Type: Fire\n- Earthquake\n- Outrage\n- Swords Dance\n- Stone Edge\n"
const URSHIFU := "Corviknight @ Leftovers\nAbility: Pressure\n- Brave Bird\n- Roost\n"


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	await _mega()
	await _z()
	await _ultra()
	await _dynamax()
	await _tera()
	await _doubles_targets()
	await _doubles_mechanics_gen7()
	await _doubles_dynamax_gen8()
	await _doubles_tera_gen9()
	await _doubles_locked_move()
	await _boost_tracking()
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


# --- infraestructura --------------------------------------------------------

func _start(format: String, p1: String, p2: String, seed_text: String = "1,2,3,4") -> void:
	if scene != null:
		scene.stop_battle()
		scene.queue_free()
		await get_tree().process_frame
	scene = load("res://main/Tool/battle_sim/BattleSim.tscn").instantiate()
	add_child(scene)
	await get_tree().process_frame
	scene.format_opt.select(scene.FORMATS.find(format))
	scene._apply_format()
	scene.control_opt.select(1)
	scene.speed_slider.value = 0
	scene.botmech_slider.value = 0
	scene.seed_edit.text = seed_text
	(scene.team_edit["p1"] as TextEdit).text = p1
	(scene.team_edit["p2"] as TextEdit).text = p2
	scene.start_battle()


func _wait_choice(frames: int = 600) -> bool:
	for i in frames:
		await get_tree().process_frame
		if scene.awaiting_choice and scene.choice_panel.visible:
			var pv := _btn("preview_default")
			if pv != null:   # vista previa de equipos: orden por defecto
				pv.pressed.emit()
				continue
			return true
		if scene.pid <= 0:
			return false
	return false


func _btn(nm: String) -> Button:
	var b: Node = scene.choice_box.find_child(nm, true, false)
	return b as Button


## Pulsa botones por nombre; espera el siguiente panel entre ellos si `wait` es true.
func _press(nm: String) -> bool:
	var b := _btn(nm)
	if b == null or b.disabled:
		print("      (botón %s %s)" % [nm, "no existe" if b == null else "deshabilitado"])
		return false
	b.pressed.emit()
	await get_tree().process_frame
	return true


func _log_has(text: String) -> bool:
	return text in scene.log_view.get_parsed_text()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _mon(side: String, key: String = "a") -> Dictionary:
	return scene.sides[side]["slots"][key]


# --- singles ---------------------------------------------------------------

func _mega() -> void:
	print("# Mega Evolución (gen7 singles)")
	await _start("gen7customgame", CHARIZARD_X, BULKY)
	check(await _wait_choice(), "panel de elección")
	check(_btn("mech_mega") != null, "aparece el botón Mega")
	check(_btn("mech_zmove") == null and _btn("mech_dynamax") == null and _btn("mech_terastallize") == null, "no aparecen mecánicas de otras generaciones")
	await _press("mech_mega")
	await _press("move_3")   # Roost: la mega ocurre igual, y el combate sigue
	await _frames(10)
	check(_log_has("Mega Evoluciona"), "log: Mega Evoluciona")
	check("Mega-X" in String(_mon("p1")["species"]) and _mon("p1")["form"] == "MEGA", "especie %s, etiqueta MEGA" % _mon("p1")["species"])
	check(scene.sides["p1"]["used"].get("mega", false), "mega marcada como usada")
	check(await _wait_choice(), "siguiente turno")
	check(_btn("mech_mega") == null, "la mega ya no está disponible")


func _z() -> void:
	print("# Movimiento Z (gen7 singles)")
	await _start("gen7customgame", PIKACHU_Z, BULKY)
	check(await _wait_choice(), "panel de elección")
	await _press("mech_zmove")
	var tb := _btn("move_1")
	check(tb != null and "Gigavolt Havoc" in tb.text, "Thunderbolt -> %s" % (tb.text if tb else "?"))
	check(_btn("move_3") != null and _btn("move_3").disabled, "Protect no tiene Z (deshabilitado)")
	await _press("move_1")
	await _frames(10)
	check(_log_has("Poder Z"), "log: Poder Z")
	check(_log_has("Gigavolt Havoc"), "se usa Gigavolt Havoc")
	check(scene.sides["p1"]["used"].get("zmove", false), "Z marcado como usado")
	check(await _wait_choice(), "siguiente turno")
	check(_btn("mech_zmove") == null, "el Z ya no está disponible (1 por combate)")


func _ultra() -> void:
	print("# Ultra Burst (gen7 singles)")
	await _start("gen7customgame", NECROZMA, BULKY)
	check(await _wait_choice(), "panel de elección")
	check(_btn("mech_ultra") != null, "aparece Ultra Burst")
	await _press("mech_ultra")
	await _press("move_4")   # Swords Dance
	await _frames(10)
	check(_log_has("Ultra Burst"), "log: Ultra Burst")
	check("Ultra" in String(_mon("p1")["species"]) and _mon("p1")["form"] == "ULTRA", "especie %s, etiqueta ULTRA" % _mon("p1")["species"])


func _dynamax() -> void:
	print("# Dynamax / Gigamax (gen8 singles)")
	await _start("gen8customgame", CHARIZARD_GMAX, BULKY)
	check(await _wait_choice(), "panel de elección")
	check(_btn("mech_dynamax") != null, "aparece Dynamax")
	await _press("mech_dynamax")
	var mb := _btn("move_1")
	check(mb != null and "G-Max Wildfire" in mb.text, "Flare Blitz -> %s" % (mb.text if mb else "?"))
	await _press("move_3")   # Roost -> Max Guard (no mata al rival)
	await _frames(10)
	check(_log_has("Gigamaximiza"), "log: se Gigamaximiza")
	check(_mon("p1")["gmax"] and _mon("p1")["dmax"], "estado GMAX")
	check(await _wait_choice(), "turno 2")
	check(_btn("mech_dynamax") == null, "no se ofrece de nuevo")
	var mb2 := _btn("move_1")
	check(mb2 != null and "G-Max Wildfire" in mb2.text, "dinamaxeado: los movimientos son Max Moves (%s)" % (mb2.text if mb2 else "?"))
	# juega hasta que termine el efecto (3 turnos)
	for k in 4:
		if scene.awaiting_choice:
			await _press("move_3")  # Roost -> Max Guard
		await _wait_choice(300)
		if _log_has("tamaño normal"):
			break
	check(_log_has("tamaño normal"), "el Dynamax termina a los 3 turnos")

	print("# Dynamax sin Gigamax (gen8)")
	await _start("gen8customgame", URSHIFU, BULKY)
	check(await _wait_choice(), "panel")
	await _press("mech_dynamax")
	await _press("move_2")
	await _frames(10)
	check(_log_has("Dinamaximiza") and not _mon("p1")["gmax"] and _mon("p1")["dmax"], "Dynamax normal (sin Gmax)")


func _tera() -> void:
	print("# Teracristalización (gen9 singles)")
	await _start("gen9customgame", GARCHOMP_TERA, BULKY)
	check(await _wait_choice(), "panel")
	var tb := _btn("mech_terastallize")
	check(tb != null and "Fire" in tb.text, "botón: %s" % (tb.text if tb else "?"))
	await _press("mech_terastallize")
	await _press("move_3")   # Swords Dance
	await _frames(10)
	check(_log_has("teracristaliza al tipo Fire"), "log: teracristaliza")
	check(_mon("p1")["tera"] == "Fire", "etiqueta TERA Fire")
	check(await _wait_choice(), "turno 2")
	check(_btn("mech_terastallize") == null, "ya no se ofrece")


# --- dobles ----------------------------------------------------------------

func _doubles_targets() -> void:
	print("# Dobles: objetivos y cambios (gen9 doubles)")
	await _start("gen9doublescustomgame", GARCHOMP_TERA + "\n" + URSHIFU, BULKY + "\n" + BULKY2)
	check(await _wait_choice(), "panel slot a")
	check(scene.choice_title.text.contains("Garchomp"), "slot a: " + scene.choice_title.text)
	await _press("move_1")   # Earthquake -> allAdjacent: sin objetivo
	check(await _wait_choice(20) or scene.choice_title.text.contains("Corviknight"), "pasa al slot b sin pedir objetivo (Earthquake)")
	check(scene.choice_title.text.contains("Corviknight"), "slot b: " + scene.choice_title.text)
	await _press("move_1")   # Brave Bird -> necesita objetivo
	check(_btn("target_+1") != null and _btn("target_+2") != null, "Brave Bird pide objetivo (+1/+2)")
	check(_btn("target_-1") != null, "puede apuntar al aliado")
	check(_btn("target_-2") == null, "no puede apuntarse a sí mismo")
	await _press("target_+2")
	check(await _wait_choice(), "turno 2")
	check(_log_has("P1 elige: move 1, move 1 +2"), "elección enviada: " + scene.log_view.get_parsed_text().get_slice("P1 elige:", 1).get_slice("\n", 0))


func _doubles_mechanics_gen7() -> void:
	print("# Dobles: Mega + Z en slots distintos (gen7 doubles)")
	await _start("gen7doublescustomgame", CHARIZARD_X + "\n" + PIKACHU_Z, BULKY + "\n" + BULKY2)
	check(await _wait_choice(), "slot a")
	check(_btn("mech_mega") != null, "slot a ofrece Mega")
	await _press("mech_mega")
	await _press("move_1")   # Flare Blitz (objetivo)
	await _press("target_+1")
	check(scene.choice_title.text.contains("Pikachu"), "slot b: " + scene.choice_title.text)
	check(_btn("mech_mega") == null, "slot b ya no ofrece Mega (una por turno)")
	check(_btn("mech_zmove") != null, "slot b ofrece Z")
	await _press("mech_zmove")
	await _press("move_1")   # Gigavolt Havoc
	if _btn("target_+1") != null:
		await _press("target_+2")
	check(await _wait_choice(), "turno 2")
	check(_log_has("Mega Evoluciona") and _log_has("Poder Z"), "mega y Z en el mismo turno")
	check(_mon("p1", "a")["form"] == "MEGA", "slot a MEGA")
	check(scene.sides["p1"]["used"].get("mega", false) and scene.sides["p1"]["used"].get("zmove", false), "ambas marcadas")


func _doubles_dynamax_gen8() -> void:
	print("# Dobles: Dynamax solo una vez por turno (gen8 doubles)")
	await _start("gen8doublescustomgame", CHARIZARD_GMAX + "\n" + URSHIFU, BULKY + "\n" + BULKY2)
	check(await _wait_choice(), "slot a")
	await _press("mech_dynamax")
	await _press("move_1")
	await _press("target_+1")
	check(_btn("mech_dynamax") == null, "slot b no ofrece Dynamax tras usarlo el slot a")
	await _press("move_1")
	if _btn("target_+1") != null:
		await _press("target_+1")
	check(await _wait_choice(), "turno 2")
	check(_log_has("Gigamaximiza"), "log Gigamax en dobles")


func _doubles_tera_gen9() -> void:
	print("# Dobles: Tera (gen9 doubles)")
	await _start("gen9doublescustomgame", GARCHOMP_TERA + "\n" + GARCHOMP_TERA.replace("Garchomp", "Dragonite").replace("Rough Skin", "Multiscale"), BULKY + "\n" + BULKY2)
	check(await _wait_choice(), "slot a")
	await _press("mech_terastallize")
	await _press("move_1")
	check(scene.choice_title.text.contains("Dragonite"), "pasa al slot b")
	check(_btn("mech_terastallize") == null, "slot b no ofrece Tera tras usarlo el slot a")
	await _press("move_1")
	check(await _wait_choice(), "turno 2")
	check(_mon("p1", "a")["tera"] == "Fire", "slot a TERA Fire")


func _doubles_locked_move() -> void:
	print("# Dobles: movimiento bloqueado (Outrage) no pide objetivo")
	await _start("gen9doublescustomgame", GARCHOMP_TERA.replace("Choice Band", "Leftovers") + "\n" + URSHIFU, BULKY + "\n" + BULKY2)
	check(await _wait_choice(), "slot a")
	await _press("move_2")   # Outrage (randomNormal): no pide objetivo
	check(scene.choice_title.text.contains("Corviknight"), "Outrage (randomNormal) no pide objetivo")
	await _press("move_2")   # Corviknight: Roost
	check(await _wait_choice(), "turno 2")
	var locked := _btn("move_1")
	check(locked != null and "Outrage" in locked.text and _btn("move_2") == null, "turno 2: solo Outrage (bloqueado)")
	await _press("move_1")
	check(scene.choice_title.text.contains("Corviknight"), "no pide objetivo para el movimiento bloqueado")
	await _press("move_2")
	check(await _wait_choice(), "turno 3 sin error de elección")
	check(scene.choice_msg.text.is_empty(), "sin error de Showdown: '%s'" % scene.choice_msg.text)


func _boost_tracking() -> void:
	print("# Protocolo: boosts (clearnegative, invert, copy, swap)")
	await _start("gen9customgame", BULKY, BULKY2)
	var m := _mon("p1")
	scene._on_line("|switch|p1a: Blissey|Blissey, F|100/100")
	scene._on_line("|switch|p2a: Snorlax|Snorlax, M|100/100")
	m = _mon("p1")
	scene._on_line("|-boost|p1a: Blissey|atk|2")
	scene._on_line("|-unboost|p1a: Blissey|def|1")
	scene._on_line("|-clearnegativeboost|p1a: Blissey|[silent]")
	check(m["boosts"] == {"atk": 2, "def": 0} or (m["boosts"].get("atk") == 2 and m["boosts"].get("def", 0) == 0), "clearnegativeboost conserva positivos: %s" % str(m["boosts"]))
	scene._on_line("|-unboost|p1a: Blissey|spe|1")
	scene._on_line("|-invertboost|p1a: Blissey|[from] move: Topsy-Turvy")
	check(m["boosts"].get("atk") == -2 and m["boosts"].get("spe") == 1, "invertboost: %s" % str(m["boosts"]))
	scene._on_line("|-copyboost|p2a: Snorlax|p1a: Blissey|[from] move: Psych Up")
	check(_mon("p2")["boosts"].get("atk") == -2 and _mon("p2")["boosts"].get("spe") == 1, "copyboost: Snorlax copia a Blissey: %s" % str(_mon("p2")["boosts"]))
	scene._on_line("|-boost|p2a: Snorlax|atk|4")
	scene._on_line("|-swapboost|p1a: Blissey|p2a: Snorlax|atk, spa|[from] move: Power Swap")
	check(m["boosts"].get("atk") == 2 and _mon("p2")["boosts"].get("atk") == -2, "swapboost atk: %d / %d" % [m["boosts"].get("atk", 0), _mon("p2")["boosts"].get("atk", 0)])
	check(m["boosts"].get("spe") == 1, "swapboost no toca stats no listadas")
	scene._on_line("|-clearpositiveboost|p1a: Blissey|p2a: Snorlax|move: Spectral Thief")
	check(m["boosts"].get("atk", 0) == 0 and m["boosts"].get("spe", 0) == 0, "clearpositiveboost: %s" % str(m["boosts"]))
	scene.stop_battle()
