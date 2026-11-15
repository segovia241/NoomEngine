class_name PSModGen6Conditions
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen6/conditions.ts.

static var Conditions: Dictionary = {
	"brn": {"inherit": true, "onResidual": JSFunction.new(PSModGen6Conditions._brn_onResidual_1, true)},
	"par": {"inherit": true, "onModifySpe": JSFunction.new(PSModGen6Conditions._par_onModifySpe_2, true)},
	"confusion": {"inherit": true, "onBeforeMove": JSFunction.new(PSModGen6Conditions._confusion_onBeforeMove_3, true)},
	"choicelock": {"inherit": true, "onBeforeMove": null},
}

static func _brn_onResidual_1(battle, pokemon = null):
	battle.damage(JS.div(pokemon.baseMaxhp, 8))

static func _par_onModifySpe_2(battle, spe = null, pokemon = null):
	spe = battle.finalModify(spe)
	if not (pokemon.hasAbility("quickfeet")):
		spe = JS.floor_(JS.div((spe * 25), 100))
	return spe

static func _confusion_onBeforeMove_3(battle, pokemon = null):
	JS.setp(JS.getp(pokemon.volatiles, "confusion"), "time", JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "confusion"), "time")) - 1)
	if not (JS.truthy(JS.getp(JS.getp(pokemon.volatiles, "confusion"), "time"))):
		pokemon.removeVolatile("confusion")
		return null
	battle.add("-activate", pokemon, "confusion")
	if battle.randomChance(1, 2):
		return null
	var damage = battle.actions.getConfusionDamage(pokemon, 40)
	if (not (JS.type_of(damage) == "number")):
		JS.throw_error(JS.error("Confusion damage not dealt", "Error"))
		return null
	battle.damage(damage, pokemon, pokemon, {"id": "confused", "effectType": "Move", "type": "???"})
	return false

