class_name PSModThecardgameConditions
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/thecardgame/conditions.ts.

static var Conditions: Dictionary = {
	"deltastream": {"inherit": true, "onEffectiveness": JSFunction.new(PSModThecardgameConditions._deltastream_onEffectiveness_1, true)},
	"arceus": {"inherit": true, "onType": JSFunction.new(PSModThecardgameConditions._arceus_onType_2, true)},
	"silvally": {"inherit": true, "onType": JSFunction.new(PSModThecardgameConditions._silvally_onType_3, true)},
}

static func _deltastream_onEffectiveness_1(battle, typeMod = null, target = null, type = null, move = null):
	if ((((((((null if JS.nullish(move) else JS.getp(move, "effectType")) == "Move")) and ((not (JS.getp(move, "category") == "Status"))))) and ((type == "Normal")))) and ((typeMod > 0))):
		battle.add("-fieldactivate", "Delta Stream")
		return 0

static func _arceus_onType_2(battle, types = null, pokemon = null):
	if ((pokemon.transformed) or ((((not JS.seq(pokemon.ability, "multitype"))) and ((JS.to_num(battle.gen) >= 8))))):
		return types
	var type = "Normal"
	if JS.seq(pokemon.ability, "multitype"):
		type = JS.getp(pokemon.getItem(), "onPlate")
		if not (type):
			type = "Normal"
	type = JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(type, JS.regex("(Ghost|Fairy)", "g"), "Psychic"), JS.regex("Bug", "g"), "Grass"), JS.regex("Ice", "g"), "Water"), JS.regex("(Rock|Ground)", "g"), "Fighting"), JS.regex("Flying", "g"), "Normal"), JS.regex("Poison", "g"), "Dark")
	return [type]

static func _silvally_onType_3(battle, types = null, pokemon = null):
	if ((pokemon.transformed) or ((((not JS.seq(pokemon.ability, "rkssystem"))) and ((JS.to_num(battle.gen) >= 8))))):
		return types
	var type = "Normal"
	if JS.seq(pokemon.ability, "rkssystem"):
		type = JS.getp(pokemon.getItem(), "onMemory")
		if not (type):
			type = "Normal"
	type = JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(type, JS.regex("(Ghost|Fairy)", "g"), "Psychic"), JS.regex("Bug", "g"), "Grass"), JS.regex("Ice", "g"), "Water"), JS.regex("(Rock|Ground)", "g"), "Fighting"), JS.regex("Flying", "g"), "Normal"), JS.regex("Poison", "g"), "Dark")
	return [type]

