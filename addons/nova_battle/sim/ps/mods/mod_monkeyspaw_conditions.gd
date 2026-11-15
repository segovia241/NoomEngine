class_name PSModMonkeyspawConditions
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/monkeyspaw/conditions.ts.

static var Conditions: Dictionary = {
	"monkeyspaw": {"name": "Monkey's Paw"},
	"confusion": {"inherit": true, "name": "confusion", "onStart": JSFunction.new(PSModMonkeyspawConditions._confusion_onStart_1, true), "onEnd": JSFunction.new(PSModMonkeyspawConditions._confusion_onEnd_2, true), "onBeforeMovePriority": 3, "onBeforeMove": JSFunction.new(PSModMonkeyspawConditions._confusion_onBeforeMove_3, true)},
}

static func _confusion_onStart_1(battle, target = null, source = null, sourceEffect = null):
	if JS.seq((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "id")), "lockedmove"):
		battle.add("-start", target, "confusion", "[fatigue]")
	elif ((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")) == "Ability"):
		battle.add("-start", target, "confusion", ("[from] ability: " + JS.getp(sourceEffect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-start", target, "confusion")
	var min_ = (3 if JS.seq((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "id")), "axekick") else 2)
	if not (JS.truthy(JS.getp(target.m, "monkeyPawLuck"))):
		JS.setp(battle.effectState, "time", battle.random(min_, 6))

static func _confusion_onEnd_2(battle, target = null):
	battle.add("-end", target, "confusion")

static func _confusion_onBeforeMove_3(battle, pokemon = null):
	if JS.truthy(JS.getp(pokemon.m, "monkeyPawLuck")):
		JS.setp(JS.getp(pokemon.volatiles, "confusion"), "time", JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "confusion"), "time")) - 1)
	if ((not (JS.truthy(JS.getp(JS.getp(pokemon.volatiles, "confusion"), "time")))) and (not (JS.truthy(JS.getp(pokemon.m, "monkeyPawLuck"))))):
		pokemon.removeVolatile("confusion")
		return null
	battle.add("-activate", pokemon, "confusion")
	if not (battle.randomChance(33, 100)):
		return null
	battle.activeTarget = pokemon
	var damage = battle.actions.getConfusionDamage(pokemon, 40)
	if (not (JS.type_of(damage) == "number")):
		JS.throw_error(JS.error("Confusion damage not dealt", "Error"))
		return null
	var activeMove = {"id": JS.call_fn(battle.toID, battle, ["confused"]), "effectType": "Move", "type": "???"}
	battle.damage(damage, pokemon, pokemon, activeMove)
	return false

