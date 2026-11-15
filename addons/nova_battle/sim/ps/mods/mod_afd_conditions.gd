class_name PSModAfdConditions
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/afd/conditions.ts.

static var Conditions: Dictionary = {
	"sandstorm": {"inherit": true, "onWeatherModifyDamage": JSFunction.new(PSModAfdConditions._sandstorm_onWeatherModifyDamage_1, true)},
	"snowscape": {"inherit": true, "onModifySpePriority": 10, "onModifySpe": JSFunction.new(PSModAfdConditions._snowscape_onModifySpe_2, true)},
}

static func _sandstorm_onWeatherModifyDamage_1(battle, damage = null, attacker = null, defender = null, move = null):
	if defender.hasItem("utilityumbrella"):
		return null
	if (JS.getp(move, "type") == "Rock"):
		battle.debug("Sandstorm rock boost")
		return battle.chainModify(1.5)

static func _snowscape_onModifySpe_2(battle, spe = null, pokemon = null):
	if ((((((not (JS.includes(pokemon.getTypes(false, true), "Ice"))) and (not (JS.includes(pokemon.getTypes(false, true), "Steel"))))) and (not (pokemon.hasAbility(["slushrush", "snowcloak", "iceface", "icebody"]))))) and (JS.seq(pokemon.effectiveWeather(), "snowscape"))):
		return battle.modify(spe, 0.5)

