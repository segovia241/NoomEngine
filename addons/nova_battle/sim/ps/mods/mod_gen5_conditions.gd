class_name PSModGen5Conditions
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen5/conditions.ts.

static var Conditions: Dictionary = {
	"slp": {"inherit": true, "onSwitchIn": JSFunction.new(PSModGen5Conditions._slp_onSwitchIn_1, true)},
	"partiallytrapped": {"inherit": true, "onStart": JSFunction.new(PSModGen5Conditions._partiallytrapped_onStart_2, true), "onResidual": JSFunction.new(PSModGen5Conditions._partiallytrapped_onResidual_3, true)},
	"stall": {"duration": 2, "counterMax": 256, "onStart": JSFunction.new(PSModGen5Conditions._stall_onStart_4, true), "onStallMove": JSFunction.new(PSModGen5Conditions._stall_onStallMove_5, true), "onRestart": JSFunction.new(PSModGen5Conditions._stall_onRestart_6, true)},
	"gem": {"duration": 1, "affectsFainted": true, "onBasePower": JSFunction.new(PSModGen5Conditions._gem_onBasePower_7, true)},
}

static func _slp_onSwitchIn_1(battle, target = null):
	JS.setp(battle.effectState, "time", JS.getp(battle.effectState, "startTime"))

static func _partiallytrapped_onStart_2(battle, pokemon = null, source = null):
	battle.add("-activate", pokemon, ("move: " + JS.string(JS.getp(battle.effectState, "sourceEffect"))), ("[of] " + JS.string(source)))
	JS.setp(battle.effectState, "boundDivisor", (8 if source.hasItem("bindingband") else 16))

static func _partiallytrapped_onResidual_3(battle, pokemon = null):
	var trapper = JS.getp(battle.effectState, "source")
	if ((JS.truthy(trapper)) and (((((not (JS.truthy(JS.getp(trapper, "isActive")))) or ((JS.to_num(JS.getp(trapper, "hp")) <= 0)))) or (not (JS.truthy(JS.getp(trapper, "activeTurns"))))))):
		JS.del(pokemon.volatiles, "partiallytrapped")
		battle.add("-end", pokemon, JS.getp(battle.effectState, "sourceEffect"), "[partiallytrapped]", "[silent]")
		return null
	battle.damage(JS.div(pokemon.baseMaxhp, JS.getp(battle.effectState, "boundDivisor")))

static func _stall_onStart_4(battle):
	JS.setp(battle.effectState, "counter", 2)

static func _stall_onStallMove_5(battle):
	var counter = (JS.getp(battle.effectState, "counter") if JS.truthy(JS.getp(battle.effectState, "counter")) else 1)
	if (JS.to_num(counter) >= 256):
		return battle.randomChance(1, JS.num(pow(2, 32)))
	battle.debug(("Success chance: " + JS.string(JS.round_(JS.div(100, counter))) + "%"))
	return battle.randomChance(1, counter)

static func _stall_onRestart_6(battle):
	if (JS.to_num(JS.getp(battle.effectState, "counter")) < JS.to_num(JS.getp((battle.effect), "counterMax"))):
		JS.setp(battle.effectState, "counter", JS.to_num(JS.getp(battle.effectState, "counter")) * 2)
	JS.setp(battle.effectState, "duration", 2)

static func _gem_onBasePower_7(battle, basePower = null, user = null, target = null, move = null):
	battle.debug("Gem Boost")
	return battle.chainModify(1.5)

