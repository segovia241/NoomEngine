class_name PSModGen1Conditions
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen1/conditions.ts.

static var Conditions: Dictionary = {
	"brn": {"name": "brn", "effectType": "Status", "onStart": JSFunction.new(PSModGen1Conditions._brn_onStart_1, true), "onAfterMoveSelfPriority": 2, "onAfterMoveSelf": JSFunction.new(PSModGen1Conditions._brn_onAfterMoveSelf_2, true), "onAfterSwitchInSelf": JSFunction.new(PSModGen1Conditions._brn_onAfterSwitchInSelf_3, true)},
	"par": {"name": "par", "effectType": "Status", "onStart": JSFunction.new(PSModGen1Conditions._par_onStart_4, true), "onBeforeMovePriority": 2, "onBeforeMove": JSFunction.new(PSModGen1Conditions._par_onBeforeMove_5, true)},
	"slp": {"name": "slp", "effectType": "Status", "onStart": JSFunction.new(PSModGen1Conditions._slp_onStart_6, true), "onBeforeMovePriority": 10, "onBeforeMove": JSFunction.new(PSModGen1Conditions._slp_onBeforeMove_7, true), "onAfterMoveSelfPriority": 3, "onAfterMoveSelf": JSFunction.new(PSModGen1Conditions._slp_onAfterMoveSelf_8, true), "onDisableMove": JSFunction.new(PSModGen1Conditions._slp_onDisableMove_9, true)},
	"frz": {"name": "frz", "effectType": "Status", "onStart": JSFunction.new(PSModGen1Conditions._frz_onStart_10, true), "onBeforeMovePriority": 12, "onBeforeMove": JSFunction.new(PSModGen1Conditions._frz_onBeforeMove_11, true), "onAfterMoveSecondary": JSFunction.new(PSModGen1Conditions._frz_onAfterMoveSecondary_12, true), "onDisableMove": JSFunction.new(PSModGen1Conditions._frz_onDisableMove_13, true)},
	"psn": {"name": "psn", "effectType": "Status", "onStart": JSFunction.new(PSModGen1Conditions._psn_onStart_14, true), "onAfterMoveSelfPriority": 2, "onAfterMoveSelf": JSFunction.new(PSModGen1Conditions._psn_onAfterMoveSelf_15, true), "onAfterSwitchInSelf": JSFunction.new(PSModGen1Conditions._psn_onAfterSwitchInSelf_16, true)},
	"tox": {"inherit": true, "onAfterMoveSelfPriority": 2},
	"confusion": {"name": "confusion", "onStart": JSFunction.new(PSModGen1Conditions._confusion_onStart_17, true), "onEnd": JSFunction.new(PSModGen1Conditions._confusion_onEnd_18, true), "onBeforeMovePriority": 3, "onBeforeMove": JSFunction.new(PSModGen1Conditions._confusion_onBeforeMove_19, true)},
	"flinch": {"name": "flinch", "duration": 1, "onStart": JSFunction.new(PSModGen1Conditions._flinch_onStart_20, true), "onBeforeMovePriority": 8, "onBeforeMove": JSFunction.new(PSModGen1Conditions._flinch_onBeforeMove_21, true)},
	"trapped": {"name": "trapped", "noCopy": true, "onTrapPokemon": JSFunction.new(PSModGen1Conditions._trapped_onTrapPokemon_22, true)},
	"partiallytrapped": {"name": "partiallytrapped", "duration": 2, "onBeforeMovePriority": 9, "onBeforeMove": JSFunction.new(PSModGen1Conditions._partiallytrapped_onBeforeMove_23, true), "onRestart": JSFunction.new(PSModGen1Conditions._partiallytrapped_onRestart_24, true), "onAccuracy": JSFunction.new(PSModGen1Conditions._partiallytrapped_onAccuracy_25, true), "onDisableMovePriority": 1, "onDisableMove": JSFunction.new(PSModGen1Conditions._partiallytrapped_onDisableMove_26, true)},
	"fakepartiallytrapped": {"name": "fakepartiallytrapped", "duration": 2, "onDisableMovePriority": 1, "onDisableMove": JSFunction.new(PSModGen1Conditions._fakepartiallytrapped_onDisableMove_27, true)},
	"partialtrappinglock": {"name": "partialtrappinglock", "durationCallback": JSFunction.new(PSModGen1Conditions._partialtrappinglock_durationCallback_28, true), "onStart": JSFunction.new(PSModGen1Conditions._partialtrappinglock_onStart_29, true), "onBeforeMove": JSFunction.new(PSModGen1Conditions._partialtrappinglock_onBeforeMove_30, true), "onAfterMove": JSFunction.new(PSModGen1Conditions._partialtrappinglock_onAfterMove_31, true), "onSemiLockMove": JSFunction.new(PSModGen1Conditions._partialtrappinglock_onSemiLockMove_32, true), "onDisableMove": JSFunction.new(PSModGen1Conditions._partialtrappinglock_onDisableMove_33, true)},
	"mustrecharge": {"inherit": true, "duration": 0, "onBeforeMovePriority": 7, "onStart": null, "onAfterMove": JSFunction.new(PSModGen1Conditions._mustrecharge_onAfterMove_34, true)},
	"lockedmove": {"name": "lockedmove", "onStart": JSFunction.new(PSModGen1Conditions._lockedmove_onStart_35, true), "onLockMove": JSFunction.new(PSModGen1Conditions._lockedmove_onLockMove_36, true), "onAfterMove": JSFunction.new(PSModGen1Conditions._lockedmove_onAfterMove_37, true)},
	"twoturnmove": {"name": "twoturnmove", "onStart": JSFunction.new(PSModGen1Conditions._twoturnmove_onStart_38, true), "onLockMove": JSFunction.new(PSModGen1Conditions._twoturnmove_onLockMove_39, true)},
	"invulnerability": {"name": "invulnerability", "onInvulnerability": JSFunction.new(PSModGen1Conditions._invulnerability_onInvulnerability_40, true)},
}

static func _brn_onStart_1(battle, target = null):
	battle.add("-status", target, "brn")

static func _brn_onAfterMoveSelf_2(battle, pokemon = null):
	var toxicCounter = (JS.getp(JS.getp(pokemon.volatiles, "residualdmg"), "counter") if JS.truthy(JS.getp(pokemon.volatiles, "residualdmg")) else 1)
	battle.damage((JS.call_fn(battle.clampIntRange, battle, [JS.floor_(JS.div(pokemon.maxhp, 16)), 1]) * JS.to_num(toxicCounter)), pokemon)
	if JS.truthy(JS.getp(pokemon.volatiles, "residualdmg")):
		battle.hint("In Gen 1, Toxic's counter is retained after Rest and applies to PSN/BRN.", true)

static func _brn_onAfterSwitchInSelf_3(battle, pokemon = null):
	battle.damage(JS.call_fn(battle.clampIntRange, battle, [JS.floor_(JS.div(pokemon.maxhp, 16)), 1]))

static func _par_onStart_4(battle, target = null):
	battle.add("-status", target, "par")

static func _par_onBeforeMove_5(battle, pokemon = null):
	if battle.randomChance(63, 256):
		battle.add("cant", pokemon, "par")
		pokemon.removeVolatile("bide")
		if pokemon.removeVolatile("twoturnmove"):
			if JS.truthy(JS.getp(pokemon.volatiles, "invulnerability")):
				battle.hint(("In Gen 1, when a Dig/Fly user is fully paralyzed while semi-invulnerable, " + "it will remain semi-invulnerable until it switches out or fully executes Dig/Fly"), true)
		pokemon.removeVolatile("partialtrappinglock")
		pokemon.removeVolatile("lockedmove")
		return false

static func _slp_onStart_6(battle, target = null, source = null, sourceEffect = null):
	if ((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")) == "Move"):
		battle.add("-status", target, "slp", ("[from] move: " + JS.getp(sourceEffect, "name")))
	else:
		battle.add("-status", target, "slp")
	JS.setp(battle.effectState, "startTime", battle.random(1, 8))
	JS.setp(battle.effectState, "time", JS.getp(battle.effectState, "startTime"))
	if target.removeVolatile("nightmare"):
		battle.add("-end", target, "Nightmare", "[silent]")

static func _slp_onBeforeMove_7(battle, pokemon = null, target = null, move = null):
	JS.setp(pokemon.statusState, "time", JS.to_num(JS.getp(pokemon.statusState, "time")) - 1)
	if (JS.to_num(JS.getp(pokemon.statusState, "time")) > 0):
		battle.add("cant", pokemon, "slp")
	pokemon.lastMove = JS.NULL
	return false

static func _slp_onAfterMoveSelf_8(battle, pokemon = null):
	if (JS.to_num(JS.getp(pokemon.statusState, "time")) <= 0):
		pokemon.cureStatus()

static func _slp_onDisableMove_9(battle, target = null):
	target.maybeLocked = false

static func _frz_onStart_10(battle, target = null):
	battle.add("-status", target, "frz")

static func _frz_onBeforeMove_11(battle, pokemon = null, target = null, move = null):
	battle.add("cant", pokemon, "frz")
	pokemon.lastMove = JS.NULL
	return false

static func _frz_onAfterMoveSecondary_12(battle, target = null, source = null, move = null):
	if JS.seq((null if JS.nullish(JS.getp(move, "secondary")) else JS.getp(JS.getp(move, "secondary"), "status")), "brn"):
		target.cureStatus()

static func _frz_onDisableMove_13(battle, target = null):
	target.maybeLocked = false

static func _psn_onStart_14(battle, target = null):
	battle.add("-status", target, "psn")

static func _psn_onAfterMoveSelf_15(battle, pokemon = null):
	var toxicCounter = (JS.getp(JS.getp(pokemon.volatiles, "residualdmg"), "counter") if JS.truthy(JS.getp(pokemon.volatiles, "residualdmg")) else 1)
	battle.damage((JS.call_fn(battle.clampIntRange, battle, [JS.floor_(JS.div(pokemon.maxhp, 16)), 1]) * JS.to_num(toxicCounter)), pokemon)
	if JS.truthy(JS.getp(pokemon.volatiles, "residualdmg")):
		battle.hint("In Gen 1, Toxic's counter is retained after Rest and applies to PSN/BRN.", true)

static func _psn_onAfterSwitchInSelf_16(battle, pokemon = null):
	battle.damage(JS.call_fn(battle.clampIntRange, battle, [JS.floor_(JS.div(pokemon.maxhp, 16)), 1]))

static func _confusion_onStart_17(battle, target = null, source = null, sourceEffect = null):
	if JS.seq((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "id")), "lockedmove"):
		battle.add("-start", target, "confusion", "[silent]")
	else:
		battle.add("-start", target, "confusion")
	JS.setp(battle.effectState, "time", battle.random(2, 6))

static func _confusion_onEnd_18(battle, target = null):
	battle.add("-end", target, "confusion")

static func _confusion_onBeforeMove_19(battle, pokemon = null, target = null):
	JS.setp(JS.getp(pokemon.volatiles, "confusion"), "time", JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "confusion"), "time")) - 1)
	if not (JS.truthy(JS.getp(JS.getp(pokemon.volatiles, "confusion"), "time"))):
		pokemon.removeVolatile("confusion")
		return null
	battle.add("-activate", pokemon, "confusion")
	if not (battle.randomChance(128, 256)):
		var damage = (JS.floor_(JS.div(JS.floor_(JS.div((((((JS.floor_(JS.div((2 * pokemon.level), 5)) + 2)) * pokemon.getStat("atk")) * 40)), pokemon.getStat("def", false))), 50)) + 2)
		battle.directDamage(damage, pokemon, target)
		pokemon.removeVolatile("bide")
		pokemon.removeVolatile("twoturnmove")
		pokemon.removeVolatile("invulnerability")
		pokemon.removeVolatile("partialtrappinglock")
		pokemon.removeVolatile("lockedmove")
		return false

static func _flinch_onStart_20(battle, target = null):
	target.removeVolatile("mustrecharge")

static func _flinch_onBeforeMove_21(battle, pokemon = null):
	if not (JS.truthy(battle.runEvent("Flinch", pokemon))):
		return null
	battle.add("cant", pokemon, "flinch")
	return false

static func _trapped_onTrapPokemon_22(battle, pokemon = null):
	if not (JS.truthy((null if JS.nullish(JS.getp(battle.effectState, "source")) else JS.getp(JS.getp(battle.effectState, "source"), "isActive")))):
		JS.del(pokemon.volatiles, "trapped")
		return null
	pokemon.trapped = true

static func _partiallytrapped_onBeforeMove_23(battle, pokemon = null):
	battle.add("cant", pokemon, "partiallytrapped")
	return false

static func _partiallytrapped_onRestart_24(battle):
	JS.setp(battle.effectState, "duration", 2)

static func _partiallytrapped_onAccuracy_25(battle, accuracy = null, target = null, source = null, move = null):
	if JS.seq(source, JS.getp(battle.effectState, "source")):
		return true

static func _partiallytrapped_onDisableMove_26(battle, target = null):
	if JS.truthy(JS.getp(battle.effectState, "maybeLocked")):
		target.maybeLocked = true

static func _fakepartiallytrapped_onDisableMove_27(battle, target = null):
	target.maybeLocked = true

static func _partialtrappinglock_durationCallback_28(battle):
	return battle.sample([2, 2, 2, 3, 3, 3, 4, 5])

static func _partialtrappinglock_onStart_29(battle, target = null, source = null, effect = null):
	var foe = JS.getp(target.foes(), 0)
	if not (foe):
		return false
	JS.setp(battle.effectState, "move", JS.getp(effect, "id"))
	JS.setp(battle.effectState, "totalDuration", JS.getp(battle.effectState, "duration"))
	JS.setp(battle.effectState, "damage", battle.lastDamage)
	JS.setp(battle.effectState, "locked", foe)
	foe.addVolatile("partiallytrapped", target, effect)

static func _partialtrappinglock_onBeforeMove_30(battle, pokemon = null, target = null, move = null):
	if (not JS.seq(target, JS.getp(battle.effectState, "locked"))):
		pokemon.removeVolatile("partialtrappinglock")

static func _partialtrappinglock_onAfterMove_31(battle, pokemon = null, target = null, move = null):
	if ((target) and ((JS.to_num(target.hp) <= 0))):
		JS.del(pokemon.volatiles, "partialtrappinglock")
		return null
	if JS.seq(JS.getp(battle.effectState, "duration"), 1):
		if (not JS.seq(JS.getp(battle.effectState, "totalDuration"), 5)):
			pokemon.addVolatile("fakepartiallytrapped")
			JS.setp(JS.getp(pokemon.volatiles, "fakepartiallytrapped"), "counterpart", target)
			target.addVolatile("fakepartiallytrapped")
			JS.setp(JS.getp(target.volatiles, "fakepartiallytrapped"), "counterpart", pokemon)
	else:
		target.addVolatile("partiallytrapped", pokemon, move)
		if ((JS.to_num(JS.getp(battle.effectState, "totalDuration")) - JS.getp(battle.effectState, "duration")) > 0):
			JS.setp(JS.getp(target.volatiles, "partiallytrapped"), "maybeLocked", true)

static func _partialtrappinglock_onSemiLockMove_32(battle):
	return JS.getp(battle.effectState, "move")

static func _partialtrappinglock_onDisableMove_33(battle, pokemon = null):
	if ((JS.to_num(JS.getp(battle.effectState, "totalDuration")) - JS.getp(battle.effectState, "duration")) > 1):
		pokemon.maybeLocked = true

static func _mustrecharge_onAfterMove_34(battle, pokemon = null, target = null, move = null):
	if ((target) and ((JS.to_num(target.hp) <= 0))):
		JS.del(pokemon.volatiles, "mustrecharge")
		return null
	battle.add("-mustrecharge", pokemon)

static func _lockedmove_onStart_35(battle, target = null, source = null, effect = null):
	JS.setp(battle.effectState, "move", JS.getp(effect, "id"))
	JS.setp(battle.effectState, "time", battle.random(2, 4))
	JS.setp(battle.effectState, "accuracy", 255)

static func _lockedmove_onLockMove_36(battle):
	return JS.getp(battle.effectState, "move")

static func _lockedmove_onAfterMove_37(battle, pokemon = null):
	if (JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "lockedmove"), "time")) <= 0):
		pokemon.removeVolatile("lockedmove")

static func _twoturnmove_onStart_38(battle, attacker = null, defender = null, effect = null):
	JS.setp(battle.effectState, "move", JS.getp(effect, "id"))
	JS.setp(battle.effectState, "sourceEffect", JS.getp(effect, "sourceEffect"))
	battle.attrLastMove("[still]")

static func _twoturnmove_onLockMove_39(battle):
	return JS.getp(battle.effectState, "move")

static func _invulnerability_onInvulnerability_40(battle, target = null, source = null, move = null):
	if JS.seq(target, source):
		return true
	if ((JS.seq(JS.getp(move, "id"), "swift")) or (JS.seq(JS.getp(move, "id"), "transform"))):
		return true
	battle.add("-message", (("The foe " + target.name) + " can't be hit while invulnerable!"))
	return false

