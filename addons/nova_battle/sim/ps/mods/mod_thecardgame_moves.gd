class_name PSModThecardgameMoves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/thecardgame/moves.ts.

static var Moves: Dictionary = {
	"camouflage": {"inherit": true, "onHit": JSFunction.new(PSModThecardgameMoves._camouflage_onHit_1, true)},
	"flyingpress": {"inherit": true, "onEffectiveness": JSFunction.new(PSModThecardgameMoves._flyingpress_onEffectiveness_2, true)},
	"ivycudgel": {"inherit": true, "onModifyType": JSFunction.new(PSModThecardgameMoves._ivycudgel_onModifyType_3, true)},
	"roost": {"inherit": true, "condition": {"duration": 1, "onResidualOrder": 25, "onStart": JSFunction.new(PSModThecardgameMoves._roost_onStart_4, true), "onTypePriority": -1, "onType": JSFunction.new(PSModThecardgameMoves._roost_onType_5, true)}},
	"terrainpulse": {"inherit": true, "onModifyType": JSFunction.new(PSModThecardgameMoves._terrainpulse_onModifyType_6, true)},
	"thousandarrows": {"inherit": true, "onEffectiveness": JSFunction.new(PSModThecardgameMoves._thousandarrows_onEffectiveness_7, true), "ignoreImmunity": {"Fighting": true}},
	"trickortreat": {"inherit": true, "onHit": JSFunction.new(PSModThecardgameMoves._trickortreat_onHit_8, true)},
	"weatherball": {"inherit": true, "onModifyType": JSFunction.new(PSModThecardgameMoves._weatherball_onModifyType_9, true)},
}

static func _camouflage_onHit_1(battle, target = null):
	var newType = "Normal"
	if battle.field.isTerrain("electricterrain"):
		newType = "Electric"
	elif battle.field.isTerrain("grassyterrain"):
		newType = "Grass"
	elif battle.field.isTerrain(["mistyterrain", "psychicterrain"]):
		newType = "Psychic"
	if ((JS.seq(JS.join(target.getTypes()), newType)) or (not (target.setType(newType)))):
		return false
	battle.add("-start", target, "typechange", newType)

static func _flyingpress_onEffectiveness_2(battle, typeMod = null, target = null, type = null, move = null):
	return (typeMod + battle.dex.getEffectiveness("Normal", type))

static func _ivycudgel_onModifyType_3(battle, move = null, pokemon = null):
	var _sw1 = JS.getp(pokemon.species, "name")
	if JS.seq(_sw1, "Ogerpon-Wellspring") or JS.seq(_sw1, "Ogerpon-Wellspring-Tera"):
		JS.setp(move, "type", "Water")
	elif JS.seq(_sw1, "Ogerpon-Hearthflame") or JS.seq(_sw1, "Ogerpon-Hearthflame-Tera"):
		JS.setp(move, "type", "Fire")
	elif JS.seq(_sw1, "Ogerpon-Cornerstone") or JS.seq(_sw1, "Ogerpon-Cornerstone-Tera"):
		JS.setp(move, "type", "Fighting")

static func _roost_onStart_4(battle, target = null):
	if not (target.terastallized):
		battle.add("-singleturn", target, "move: Roost")
	elif (target.terastallized == "Normal"):
		battle.add("-hint", "If a Normal Terastallized Pokemon uses Roost, it remains Normal-type.")

static func _roost_onType_5(battle, types = null, pokemon = null):
	JS.setp(battle.effectState, "typeWas", types)
	var _f1 = func(type = null):
		return (not (type == "Normal"))
	return JS.filter(types, _f1)

static func _terrainpulse_onModifyType_6(battle, move = null, pokemon = null):
	if not (pokemon.isGrounded()):
		return null
	var _sw1 = battle.field.terrain
	if JS.seq(_sw1, "electricterrain"):
		JS.setp(move, "type", "Electric")
	elif JS.seq(_sw1, "grassyterrain"):
		JS.setp(move, "type", "Grass")
	elif JS.seq(_sw1, "mistyterrain") or JS.seq(_sw1, "psychicterrain"):
		JS.setp(move, "type", "Psychic")

static func _thousandarrows_onEffectiveness_7(battle, typeMod = null, target = null, type = null, move = null):
	if (not (JS.getp(move, "type") == "Fighting")):
		return null
	if not (target):
		return null
	if not (target.runImmunity("Fighting")):
		if target.hasType("Normal"):
			return 0

static func _trickortreat_onHit_8(battle, target = null):
	if target.hasType("Psychic"):
		return false
	if not (target.addType("Psychic")):
		return false
	battle.add("-start", target, "typeadd", "Psychic", "[from] move: Trick-or-Treat")
	if ((JS.seq(target.side.active.size(), 2)) and (JS.seq(target.position, 1))):
		var action = battle.queue.willMove(target)
		if JS.seq((null if JS.nullish(action) else JS.getp(JS.getp(action, "move"), "id")), "curse"):
			JS.setp(action, "targetLoc", -1)

static func _weatherball_onModifyType_9(battle, move = null, pokemon = null):
	var _sw1 = pokemon.effectiveWeather()
	if JS.seq(_sw1, "sunnyday") or JS.seq(_sw1, "desolateland"):
		JS.setp(move, "type", "Fire")
	elif JS.seq(_sw1, "raindance") or JS.seq(_sw1, "primordialsea") or JS.seq(_sw1, "hail") or JS.seq(_sw1, "snowscape"):
		JS.setp(move, "type", "Water")
	elif JS.seq(_sw1, "sandstorm"):
		JS.setp(move, "type", "Fighting")

