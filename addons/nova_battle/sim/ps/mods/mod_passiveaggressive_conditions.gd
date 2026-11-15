class_name PSModPassiveaggressiveConditions
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/passiveaggressive/conditions.ts.

static var Conditions: Dictionary = {
	"tox": {"inherit": true, "onResidual": JSFunction.new(PSModPassiveaggressiveConditions._tox_onResidual_1, true)},
	"brn": {"inherit": true, "onResidual": JSFunction.new(PSModPassiveaggressiveConditions._brn_onResidual_2, true)},
	"psn": {"inherit": true, "onResidual": JSFunction.new(PSModPassiveaggressiveConditions._psn_onResidual_3, true)},
	"partiallytrapped": {"inherit": true, "onResidual": JSFunction.new(PSModPassiveaggressiveConditions._partiallytrapped_onResidual_4, true)},
	"sandstorm": {"inherit": true, "onWeather": JSFunction.new(PSModPassiveaggressiveConditions._sandstorm_onWeather_5, true)},
}

static func _tox_onResidual_1(battle, pokemon = null):
	if (JS.to_num(JS.getp(battle.effectState, "stage")) < 15):
		JS.setp(battle.effectState, "stage", JS.to_num(JS.getp(battle.effectState, "stage")) + 1)
	var calc = PSModPassiveaggressiveConditions.calculate(battle, JS.getp(battle.effectState, "source"), pokemon)
	battle.damage(((calc * JS.call_fn(battle.clampIntRange, battle, [JS.div(pokemon.baseMaxhp, 16), 1])) * JS.to_num(JS.getp(battle.effectState, "stage"))))

static func _brn_onResidual_2(battle, pokemon = null):
	var calc = PSModPassiveaggressiveConditions.calculate(battle, JS.getp(battle.effectState, "source"), pokemon)
	battle.damage(JS.div((calc * pokemon.baseMaxhp), 16))

static func _psn_onResidual_3(battle, pokemon = null):
	var calc = PSModPassiveaggressiveConditions.calculate(battle, JS.getp(battle.effectState, "source"), pokemon)
	battle.damage(JS.div((calc * pokemon.baseMaxhp), 8))

static func _partiallytrapped_onResidual_4(battle, pokemon = null):
	var source = JS.getp(battle.effectState, "source")
	var gmaxEffect = JS.includes(["gmaxcentiferno", "gmaxsandblast"], JS.getp(JS.getp(battle.effectState, "sourceEffect"), "id"))
	if ((((JS.truthy(source)) and (((((not (JS.truthy(JS.getp(source, "isActive")))) or ((JS.to_num(JS.getp(source, "hp")) <= 0)))) or (not (JS.truthy(JS.getp(source, "activeTurns")))))))) and (not (gmaxEffect))):
		JS.del(pokemon.volatiles, "partiallytrapped")
		battle.add("-end", pokemon, JS.getp(battle.effectState, "sourceEffect"), "[partiallytrapped]", "[silent]")
		return null
	var calc = PSModPassiveaggressiveConditions.calculate(battle, source, pokemon)
	battle.damage(JS.div((calc * pokemon.baseMaxhp), JS.getp(battle.effectState, "boundDivisor")))

static func _sandstorm_onWeather_5(battle, target = null):
	var calc = PSModPassiveaggressiveConditions.calculate(battle, JS.getp(battle.effectState, "source"), target)
	battle.damage(JS.div((calc * target.baseMaxhp), 16))

static func calculate(battle = null, source = null, pokemon = null):
	var move = battle.dex.getActiveMove("tackle")
	JS.setp(move, "type", JS.getp(source.getTypes(), 0))
	var typeMod = JS.num(pow(2, JS.call_fn(battle.clampIntRange, battle, [pokemon.runEffectiveness(move), -6, 6])))
	if not (pokemon.runImmunity(move)):
		return 0
	return typeMod

