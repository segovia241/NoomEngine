extends Node
## Todas las especies y formas del Dex (también las que no son de Gen 9) en combate: mismo
## nombre, detalles, PS, stats, tipos, habilidad y peso que Showdown, en Gen 9 y en su
## generación de origen.
## Fixtures: node tools/battle/gen_species_fixtures.js
##   godot --headless --path . res://tests/test_battle_species.tscn

var failures: int = 0


static func state(format: String, name: String) -> Array:
	JS.errors.clear()
	var dex: Variant = PSDexMod.Dex.forFormat(PSDexMod.Dex.formats.get_(format))
	var sp: Variant = dex.species.get_(name)
	var abilities: Variant = JS.getp(sp, "abilities")
	var ab: String = String(JS.getp(abilities, "0")) if JS.truthy(abilities) and JS.truthy(JS.getp(abilities, "0")) else "No Ability"
	var b := PSBattle.new({"formatid": format, "seed": [1, 2, 3, 4]})
	b.setPlayer("p1", {"name": "A", "team": [{"name": "", "species": name, "ability": ab, "moves": ["tackle"], "level": 100, "evs": {}, "ivs": {}, "nature": "", "item": "", "gender": ""}]})
	b.setPlayer("p2", {"name": "B", "team": [{"name": "", "species": "Blissey", "ability": "Natural Cure", "moves": ["tackle"], "level": 100, "evs": {}, "ivs": {}, "nature": "", "item": "", "gender": ""}]})
	if not JS.errors.is_empty():
		return ["ERROR", JS.errors[0]]
	var p: Variant = b.sides[0].pokemon[0]
	var stats: Dictionary = {}
	for k in ["atk", "def", "spa", "spd", "spe"]:
		stats[k] = int(JS.to_num(JS.getp(p.storedStats, k)))
	return [String(JS.getp(p.species, "name")), String(p.details), int(JS.to_num(p.maxhp)), stats,
		Array(p.getTypes()).map(func(t: Variant) -> String: return String(t)), String(p.ability),
		int(JS.to_num(p.getWeight())), 1 if b.sides[0].active[0] != null and not JS.nullish(b.sides[0].active[0]) else 0]


func _norm(v: Variant) -> String:
	return JSON.stringify(v, "", true).replace(".0", "")


func _ready() -> void:
	var want: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/species_battle.json"))
	var ok := 0
	var total := 0
	var shown := 0
	var t0 := Time.get_ticks_msec()
	for id in want:
		var name: String = String(want[id]["gen9"][0])
		for gen_key in want[id]:
			total += 1
			var exp: Array = want[id][gen_key]
			var got := state("%scustomgame" % gen_key, name if exp[0] != "ERROR" else id)
			if _norm(got) == _norm(exp):
				ok += 1
			else:
				failures += 1
				if shown < 10:
					shown += 1
					print("  FAIL %s (%s)\n      Showdown: %s\n      Nativo  : %s" % [id, gen_key, _norm(exp), _norm(got)])
	print("\n%d/%d especies/formas idénticas a Showdown en combate (%.1f s)" % [ok, total, (Time.get_ticks_msec() - t0) / 1000.0])
	print("RESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)
