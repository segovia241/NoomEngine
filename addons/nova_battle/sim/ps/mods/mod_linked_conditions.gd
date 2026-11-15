class_name PSModLinkedConditions
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/linked/conditions.ts.

static var Conditions: Dictionary = {
	"slp": {"inherit": true, "onBeforeMove": JSFunction.new(PSModLinkedConditions._slp_onBeforeMove_1, true)},
	"frz": {"inherit": true, "onBeforeMove": JSFunction.new(PSModLinkedConditions._frz_onBeforeMove_2, true)},
	"confusion": {"inherit": true, "onBeforeMove": JSFunction.new(PSModLinkedConditions._confusion_onBeforeMove_3, true)},
	"gem": {"inherit": true, "onBeforeMove": JSFunction.new(PSModLinkedConditions._gem_onBeforeMove_4, true)},
	"lockedmove": {"inherit": true, "onStart": JSFunction.new(PSModLinkedConditions._lockedmove_onStart_5, true)},
	"twoturnmove": {"inherit": true, "onOverrideAction": JSFunction.new(PSModLinkedConditions._twoturnmove_onOverrideAction_6, true)},
}

static func _slp_onBeforeMove_1(battle, pokemon = null, target = null, move = null):
	if (not JS.seq(JS.getp(battle.effectState, "timerDecreased"), battle.turn)):
		JS.setp(battle.effectState, "timerDecreased", battle.turn)
		if pokemon.hasAbility("earlybird"):
			JS.setp(pokemon.statusState, "time", JS.to_num(JS.getp(pokemon.statusState, "time")) - 1)
		JS.setp(pokemon.statusState, "time", JS.to_num(JS.getp(pokemon.statusState, "time")) - 1)
		if (JS.to_num(JS.getp(pokemon.statusState, "time")) <= 0):
			pokemon.cureStatus()
			return null
		battle.add("cant", pokemon, "slp")
	if JS.getp(move, "sleepUsable"):
		return null
	return false

static func _frz_onBeforeMove_2(battle, pokemon = null, target = null, move = null):
	if ((JS.truthy(JS.getp(JS.getp(move, "flags"), "defrost"))) and (not (((JS.seq(JS.getp(move, "id"), "burnup")) and (not (pokemon.hasType("Fire"))))))):
		return null
	if (((not JS.seq(JS.getp(battle.effectState, "durationRolled"), battle.turn))) and (battle.randomChance(1, 5))):
		pokemon.cureStatus()
		return null
	if (not JS.seq(JS.getp(battle.effectState, "durationRolled"), battle.turn)):
		JS.setp(battle.effectState, "durationRolled", battle.turn)
		battle.add("cant", pokemon, "frz")
	return false

static func _confusion_onBeforeMove_3(battle, pokemon = null):
	if (not JS.seq(JS.getp(battle.effectState, "timerDecreased"), battle.turn)):
		JS.setp(battle.effectState, "timerDecreased", battle.turn)
		JS.setp(JS.getp(pokemon.volatiles, "confusion"), "time", JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "confusion"), "time")) - 1)
		if not (JS.truthy(JS.getp(JS.getp(pokemon.volatiles, "confusion"), "time"))):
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

static func _gem_onBeforeMove_4(battle, pokemon = null):
	if pokemon.moveThisTurn:
		pokemon.removeVolatile("gem")

static func _lockedmove_onStart_5(battle, target = null, source = null, effect = null):
	JS.setp(battle.effectState, "trueDuration", battle.random(2, 4))
	JS.setp(battle.effectState, "move", JS.getp(effect, "id"))
	battle.queue.cancelMove(source)

static func _twoturnmove_onOverrideAction_6(battle, pokemon = null, target = null, move = null):
	return JS.getp(battle.effectState, "move")

