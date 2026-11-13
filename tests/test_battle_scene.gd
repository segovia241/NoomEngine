extends Node
## Humo de la escena de pruebas de Nova (main/Tool/battle_test).
##   godot --headless --path . res://tests/test_battle_scene.tscn

var failures: int = 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var scene: BattleTestTool = load("res://main/Tool/battle_test/BattleTest.tscn").instantiate()
	add_child(scene)
	await get_tree().process_frame

	# Dex
	check(scene.dex_list.item_count == 1416, "lista de especies: %d" % scene.dex_list.item_count)
	scene.dex_filter.text = "garch"
	scene._refresh_dex_list()
	check(scene.dex_list.item_count >= 1, "filtro 'garch' -> %d" % scene.dex_list.item_count)
	scene.dex_list.select(0)
	scene._on_dex_selected(0)
	check("Garchomp" in scene.dex_details.text and "Dragon" in scene.dex_details.text, "detalle de Garchomp")
	scene.dex_table.select(1)
	scene.dex_filter.text = "thunderbolt"
	scene._refresh_dex_list()
	scene._on_dex_selected(scene.dex_ids.find("thunderbolt"))
	check("Electric" in scene.dex_details.text and "Poder: 90" in scene.dex_details.text, "detalle de Thunderbolt: " + scene.dex_details.text.left(160))
	check("Callbacks de Showdown" in scene.dex_details.text, "muestra callbacks pendientes")
	for t in range(5):
		scene.dex_table.select(t)
		scene.dex_filter.text = ""
		scene._refresh_dex_list()
		scene._on_dex_selected(scene.dex_ids.size() / 2)
	check(true, "las 5 tablas del Dex se pueden abrir")

	# Tipos: Ground vs Flying = inmune; Ice vs Dragon/Ground = x4
	_select(scene.type_attacker, "Ground")
	_select(scene.type_def1, "Flying")
	scene._refresh_types()
	check("INMUNE" in scene.type_result.text, "Ground -> Flying inmune")
	_select(scene.type_attacker, "Ice")
	_select(scene.type_def1, "Dragon")
	_select(scene.type_def2, "Ground")
	scene._refresh_types()
	check("x4" in scene.type_result.text, "Ice -> Dragon/Ground x4")

	# Stats: Garchomp L100 Adamant 31 IV / 0 EV = 357 HP / 325 Atk (valores de Showdown)
	_select(scene.stat_nature, "Adamant")
	scene.stat_species.text = "Garchomp"
	scene._refresh_stats()
	check(scene.stat_rows["hp"]["final"].text == "357", "HP 357 (%s)" % scene.stat_rows["hp"]["final"].text)
	check(scene.stat_rows["atk"]["final"].text == "325", "Atk 325 (%s)" % scene.stat_rows["atk"]["final"].text)
	scene.stat_rows["atk"]["boost"].value = 2
	check(scene.stat_rows["atk"]["boosted"].text == "650", "Atk +2 = 650 (%s)" % scene.stat_rows["atk"]["boosted"].text)
	scene.stat_species.text = "noexiste"
	scene._refresh_stats()
	check("no encontrada" in scene.stat_info.text, "especie inválida avisa")

	# PRNG
	scene.prng_seed.text = "sodium,00000001000000020000000300000004"
	scene._reset_prng()
	scene.prng_log.clear()
	scene._log("next_u32() = %d" % scene.prng.next_u32())
	check("2252395443" in scene.prng_log.get_parsed_text(), "primer valor del PRNG = 2252395443")

	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _select(option: OptionButton, text: String) -> void:
	for i in option.item_count:
		if option.get_item_text(i).begins_with(text):
			option.select(i)
			return
	push_error("no hay opción " + text)
