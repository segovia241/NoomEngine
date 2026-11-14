extends Node
## Compara el núcleo de nova_battle contra valores calculados por Showdown real.
##   node tools/battle/gen_fixtures.js        (regenera los fixtures)
##   godot --headless --path . res://tests/test_battle_core.tscn

var failures: int = 0
var ref: Dictionary


func check(cond: bool, label: String) -> void:
	if not cond:
		failures += 1
		print("  FAIL " + label)


func section(title: String, mismatches_before: int) -> void:
	print("  %s %s" % ["OK  " if failures == mismatches_before else "FAIL", title])


func _ready() -> void:
	ref = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/showdown_reference.json"))
	var f: int

	f = failures
	for row in ref["to_id"]:
		check(BattleUtils.to_id(row[0]) == row[1], "to_id(%s) = %s, esperado %s" % [row[0], BattleUtils.to_id(row[0]), row[1]])
	section("to_id (%d casos)" % ref["to_id"].size(), f)

	f = failures
	var names: Array = BattleDex.get_all_types().map(func(t): return t.name)
	names.sort()
	var expected_names: Array = ref["type_names"].duplicate()
	expected_names.sort()
	check(names == expected_names, "lista de tipos %s" % str(names))
	for row in ref["effectiveness"]:
		var eff: int = BattleType.get_effectiveness(row[0], row[1])
		var imm: bool = BattleType.get_immunity(row[0], row[1])
		check(eff == int(row[2]) and imm == row[3], "%s -> %s: (%d,%s) esperado (%d,%s)" % [row[0], str(row[1]), eff, imm, int(row[2]), row[3]])
	section("efectividad/inmunidad de tipos (%d casos)" % ref["effectiveness"].size(), f)

	f = failures
	check(BattleDex.get_all_natures().size() == ref["natures"].size(), "25 naturalezas")
	for row in ref["natures"]:
		var n: BattleNature = BattleDex.get_nature(row[0])
		check(n != null and n.plus == row[1] and n.minus == row[2], "naturaleza " + row[0])
	section("naturalezas", f)

	f = failures
	for row in ref["stats"]:
		var species: BattleSpecies = BattleDex.get_species(row["species"])
		check(species != null, "especie " + row["species"])
		if species == null:
			continue
		check(species.resolved().base_stats.hash() == (row["base_stats"] as Dictionary).hash() or _stats_equal(species.resolved().base_stats, row["base_stats"]),
			"base stats de " + row["species"])
		var nature: BattleNature = BattleDex.get_nature(row["nature"])
		var stats: Dictionary = BattleStats.calculate_all(species.resolved().base_stats, row["ivs"], row["evs"], int(row["level"]), nature)
		for s in BattleUtils.STAT_IDS:
			check(stats[s] == int(row["stats"][s]), "%s L%d %s %s: %d, esperado %d" % [row["species"], row["level"], row["nature"], s, stats[s], int(row["stats"][s])])
		for s in row["boosts"]:
			var b: int = BattleStats.with_boost(stats[s], int(row["boosts"][s]))
			check(b == int(row["boosted"][s]), "%s boost %s %+d: %d, esperado %d" % [row["species"], s, row["boosts"][s], b, int(row["boosted"][s])])
	section("stats + naturaleza + boosts (%d sets)" % ref["stats"].size(), f)

	f = failures
	for row in ref["modify"]:
		var got: int = BattleUtils.modify(row[0], row[1], row[2])
		check(got == int(row[3]), "modify(%s,%s,%s) = %d, esperado %d" % [row[0], row[1], row[2], got, int(row[3])])
	for row in ref["chain"]:
		var got: float = BattleUtils.chain(row[0], row[1])
		check(is_equal_approx(got, row[2]), "chain(%s,%s) = %s, esperado %s" % [row[0], row[1], got, row[2]])
	for row in ref["trunc"]:
		check(BattleUtils.trunc(row[0], int(row[1])) == int(row[2]), "trunc(%s,%s)" % [row[0], row[1]])
	section("modify / chain / trunc", f)

	f = failures
	for case in ref["prng"]:
		var p := BattlePRNG.new(case["seed"])
		for i in case["raw"].size():
			var got: int = p.next_u32()
			check(got == int(case["raw"][i]), "%s next[%d] = %d, esperado %d" % [case["seed"], i, got, int(case["raw"][i])])
		var q := BattlePRNG.new(case["seed"])
		for row in case["ints"]:
			check(q.random_int(6) == int(row[0]) and q.random_int(100) == int(row[1]) \
				and q.random_range(5, 9) == int(row[2]) and q.random_chance(217, 256) == row[3], "%s random()" % case["seed"])
		check(q.get_seed() == case["seed_after"], "%s seed final %s vs %s" % [case["seed"], q.get_seed(), case["seed_after"]])
		var arr: Array = [1, 2, 3, 4, 5, 6, 7, 8]
		BattlePRNG.new(case["seed"]).shuffle(arr)
		check(_ints(arr) == _ints(case["shuffle"]), "%s shuffle %s vs %s" % [case["seed"], arr, case["shuffle"]])
		var arr2: Array = ["a", "b", "c", "d", "e"]
		BattlePRNG.new(case["seed"]).shuffle(arr2, 1, 4)
		check(arr2 == case["shuffle_partial"], "%s shuffle parcial" % case["seed"])
	section("PRNG vs Showdown (%d semillas)" % ref["prng"].size(), f)

	f = failures
	var garchomp: BattleSpecies = BattleDex.get_species("Garchomp")
	check(garchomp.get_type_names() == ["Dragon", "Ground"] and garchomp.get_base_stat_total() == 600, "Garchomp")
	var tb: BattleMove = BattleDex.get_move("Thunderbolt")
	check(tb.get_type_name() == "Electric" and tb.base_power == 90 and tb.category == "Special" and tb.accuracy == 100 and tb.pp == 15, "Thunderbolt")
	check(tb.get_max_pp() == 24, "PP máx Thunderbolt = 24")
	check(BattleDex.get_move("Swift").always_hits and BattleDex.get_move("swift").accuracy == 0, "Swift nunca falla")
	check(BattleDex.get_ability("Intimidate").name == "Intimidate", "Intimidate")
	check(BattleDex.get_item("Leftovers").name == "Leftovers" and BattleDex.get_item("Sitrus Berry").is_berry, "objetos")
	check(BattleDex.get_condition("brn").name == "Burn" or BattleDex.get_condition("brn") != null, "condición brn")
	check(BattleDex.get_species("no existe") == null, "id inexistente -> null")
	check(BattleDex.get_species("Mr. Mime") == BattleDex.get_species("mrmime"), "caché por id")
	check(BattleDex.get_callback_names("abilities", "sandveil").is_empty(), "sandveil: callbacks portados")
	check(BattleDex.get_callback_names("abilities", "technician").is_empty(), "technician ya portado")
	section("Dex: especie, movimiento, habilidad, objeto, condición", f)

	f = failures
	var counts: Dictionary = {"species": 1518, "moves": 954, "abilities": 321, "items": 587, "conditions": 35}
	for table: String in counts:
		var ids := BattleDex.get_all_ids(table)
		check(ids.size() == counts[table], "%s: %d entradas" % [table, ids.size()])
		for id: String in ids:
			var entry: Variant = null
			match table:
				"species": entry = BattleDex.get_species(id)
				"moves": entry = BattleDex.get_move(id)
				"abilities": entry = BattleDex.get_ability(id)
				"items": entry = BattleDex.get_item(id)
				"conditions": entry = BattleDex.get_condition(id)
			check(entry != null and entry.id == id, "construir %s/%s" % [table, id])
	check(BattleDex.get_move("firiumz") == null and BattleDex.get_move("inferno overdrive").is_z, "movimiento Z (isZ string)")
	check(BattleDex.get_move("gmaxwildfire").is_max, "movimiento G-Max (isMax string)")
	section("construir TODAS las entradas del Dex", f)

	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _stats_equal(a: Dictionary, b: Dictionary) -> bool:
	for k in b:
		if int(a.get(k, -1)) != int(b[k]):
			return false
	return true


func _ints(a: Array) -> Array:
	return a.map(func(x): return int(x))
