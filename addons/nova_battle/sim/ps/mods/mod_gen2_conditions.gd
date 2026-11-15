class_name PSModGen2Conditions
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen2/conditions.ts.

static var Conditions: Dictionary = {
	"brn": {"name": "brn", "effectType": "Status", "onStart": JSFunction.new(PSModGen2Conditions._brn_onStart_1, true), "onAfterMoveSelfPriority": 3, "onAfterMoveSelf": JSFunction.new(PSModGen2Conditions._brn_onAfterMoveSelf_2, true), "onAfterSwitchInSelf": JSFunction.new(PSModGen2Conditions._brn_onAfterSwitchInSelf_3, true)},
	"par": {"name": "par", "inherit": true, "onBeforeMovePriority": 2, "onBeforeMove": JSFunction.new(PSModGen2Conditions._par_onBeforeMove_4, true)},
	"slp": {"name": "slp", "effectType": "Status", "onStart": JSFunction.new(PSModGen2Conditions._slp_onStart_5, true), "onBeforeMovePriority": 10, "onBeforeMove": JSFunction.new(PSModGen2Conditions._slp_onBeforeMove_6, true)},
	"frz": {"name": "frz", "inherit": true, "onBeforeMove": JSFunction.new(PSModGen2Conditions._frz_onBeforeMove_7, true), "onModifyMove": null, "onDamagingHit": null, "onAfterMoveSecondary": JSFunction.new(PSModGen2Conditions._frz_onAfterMoveSecondary_8, true), "onAfterMoveSecondarySelf": JSFunction.new(PSModGen2Conditions._frz_onAfterMoveSecondarySelf_9, true), "onResidualOrder": 7, "onResidual": JSFunction.new(PSModGen2Conditions._frz_onResidual_10, true)},
	"psn": {"name": "psn", "effectType": "Status", "onStart": JSFunction.new(PSModGen2Conditions._psn_onStart_11, true), "onAfterMoveSelfPriority": 3, "onAfterMoveSelf": JSFunction.new(PSModGen2Conditions._psn_onAfterMoveSelf_12, true), "onAfterSwitchInSelf": JSFunction.new(PSModGen2Conditions._psn_onAfterSwitchInSelf_13, true)},
	"tox": {"name": "tox", "effectType": "Status", "onStart": JSFunction.new(PSModGen2Conditions._tox_onStart_14, true), "onAfterMoveSelfPriority": 3, "onAfterMoveSelf": JSFunction.new(PSModGen2Conditions._tox_onAfterMoveSelf_15, true), "onSwitchOut": JSFunction.new(PSModGen2Conditions._tox_onSwitchOut_16, true), "onAfterSwitchInSelf": JSFunction.new(PSModGen2Conditions._tox_onAfterSwitchInSelf_17, true)},
	"confusion": {"inherit": true, "onStart": JSFunction.new(PSModGen2Conditions._confusion_onStart_18, true), "onBeforeMove": JSFunction.new(PSModGen2Conditions._confusion_onBeforeMove_19, true)},
	"partiallytrapped": {"inherit": true, "durationCallback": JSFunction.new(PSModGen2Conditions._partiallytrapped_durationCallback_20, true), "onResidualOrder": 3, "onResidualSubOrder": 1},
	"lockedmove": {"name": "lockedmove", "durationCallback": JSFunction.new(PSModGen2Conditions._lockedmove_durationCallback_21, true), "onResidual": JSFunction.new(PSModGen2Conditions._lockedmove_onResidual_22, true), "onStart": JSFunction.new(PSModGen2Conditions._lockedmove_onStart_23, true), "onAfterMove": JSFunction.new(PSModGen2Conditions._lockedmove_onAfterMove_24, true), "onEnd": JSFunction.new(PSModGen2Conditions._lockedmove_onEnd_25, true), "onLockMove": JSFunction.new(PSModGen2Conditions._lockedmove_onLockMove_26, true), "onMoveAborted": JSFunction.new(PSModGen2Conditions._lockedmove_onMoveAborted_27, true)},
	"futuremove": {"inherit": true, "onResidualOrder": 1},
	"raindance": {"inherit": true, "onFieldResidualOrder": 2},
	"sunnyday": {"inherit": true, "onFieldResidualOrder": 2},
	"sandstorm": {"inherit": true, "onFieldResidualOrder": 2, "onWeather": JSFunction.new(PSModGen2Conditions._sandstorm_onWeather_28, true)},
	"stall": {"name": "stall", "duration": 2, "onStart": JSFunction.new(PSModGen2Conditions._stall_onStart_29, true), "onStallMove": JSFunction.new(PSModGen2Conditions._stall_onStallMove_30, true), "onRestart": JSFunction.new(PSModGen2Conditions._stall_onRestart_31, true)},
	"residualdmg": {"name": "residualdmg", "onStart": JSFunction.new(PSModGen2Conditions._residualdmg_onStart_32, true), "onAfterMoveSelfPriority": 100, "onAfterMoveSelf": JSFunction.new(PSModGen2Conditions._residualdmg_onAfterMoveSelf_33, true), "onAfterSwitchInSelf": JSFunction.new(PSModGen2Conditions._residualdmg_onAfterSwitchInSelf_34, true)},
}

static func _brn_onStart_1(battle, target = null):
	battle.add("-status", target, "brn")

static func _brn_onAfterMoveSelf_2(battle, pokemon = null):
	PSModGen2Conditions.residualdmg(battle, pokemon)

static func _brn_onAfterSwitchInSelf_3(battle, pokemon = null):
	PSModGen2Conditions.residualdmg(battle, pokemon)

static func _par_onBeforeMove_4(battle, pokemon = null):
	if battle.randomChance(63, 256):
		battle.add("cant", pokemon, "par")
		return false

static func _slp_onStart_5(battle, target = null, source = null, sourceEffect = null):
	if ((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")) == "Move"):
		battle.add("-status", target, "slp", ("[from] move: " + JS.getp(sourceEffect, "name")))
	else:
		battle.add("-status", target, "slp")
	JS.setp(battle.effectState, "time", battle.random(2, 8))
	if target.removeVolatile("nightmare"):
		battle.add("-end", target, "Nightmare", "[silent]")

static func _slp_onBeforeMove_6(battle, pokemon = null, target = null, move = null):
	JS.setp(pokemon.statusState, "time", JS.to_num(JS.getp(pokemon.statusState, "time")) - 1)
	if (JS.to_num(JS.getp(pokemon.statusState, "time")) <= 0):
		pokemon.cureStatus()
		return null
	battle.add("cant", pokemon, "slp")
	if JS.getp(move, "sleepUsable"):
		return null
	return false

static func _frz_onBeforeMove_7(battle, pokemon = null, target = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "defrost")):
		return null
	battle.add("cant", pokemon, "frz")
	return false

static func _frz_onAfterMoveSecondary_8(battle, target = null, source = null, move = null):
	if ((JS.seq((null if JS.nullish(JS.getp(move, "secondary")) else JS.getp(JS.getp(move, "secondary"), "status")), "brn")) or (JS.seq(JS.getp(move, "statusRoll"), "brn"))):
		target.cureStatus()

static func _frz_onAfterMoveSecondarySelf_9(battle, pokemon = null, target = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "defrost")):
		pokemon.cureStatus()

static func _frz_onResidual_10(battle, pokemon = null):
	if battle.randomChance(25, 256):
		pokemon.cureStatus()

static func _psn_onStart_11(battle, target = null):
	battle.add("-status", target, "psn")

static func _psn_onAfterMoveSelf_12(battle, pokemon = null):
	PSModGen2Conditions.residualdmg(battle, pokemon)

static func _psn_onAfterSwitchInSelf_13(battle, pokemon = null):
	PSModGen2Conditions.residualdmg(battle, pokemon)

static func _tox_onStart_14(battle, target = null):
	battle.add("-status", target, "tox")
	if not (JS.truthy(JS.getp(target.volatiles, "residualdmg"))):
		target.addVolatile("residualdmg")
	JS.setp(JS.getp(target.volatiles, "residualdmg"), "counter", 0)

static func _tox_onAfterMoveSelf_15(battle, pokemon = null):
	var damage = (JS.call_fn(battle.clampIntRange, battle, [JS.floor_(JS.div(pokemon.maxhp, 16)), 1]) * JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "residualdmg"), "counter")))
	battle.damage(damage, pokemon, pokemon)

static func _tox_onSwitchOut_16(battle, pokemon = null):
	pokemon.status = "psn"

static func _tox_onAfterSwitchInSelf_17(battle, pokemon = null):
	battle.damage(JS.call_fn(battle.clampIntRange, battle, [JS.floor_(JS.div(pokemon.maxhp, 16)), 1]))

static func _confusion_onStart_18(battle, target = null, source = null, sourceEffect = null):
	if JS.seq((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "id")), "lockedmove"):
		battle.add("-start", target, "confusion", "[silent]")
	else:
		battle.add("-start", target, "confusion")
	if JS.seq((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "id")), "berserkgene"):
		JS.setp(battle.effectState, "time", 256)
	else:
		JS.setp(battle.effectState, "time", battle.random(2, 6))

static func _confusion_onBeforeMove_19(battle, pokemon = null, target = null, move = null):
	JS.setp(JS.getp(pokemon.volatiles, "confusion"), "time", JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "confusion"), "time")) - 1)
	if not (JS.truthy(JS.getp(JS.getp(pokemon.volatiles, "confusion"), "time"))):
		pokemon.removeVolatile("confusion")
		return null
	battle.add("-activate", pokemon, "confusion")
	if battle.randomChance(1, 2):
		return null
	move = {"basePower": 40, "type": "???", "baseMoveType": JS.getp(move, "type"), "category": "Physical", "willCrit": false, "isConfusionSelfHit": true, "noDamageVariance": true, "flags": {}, "selfdestruct": JS.getp(move, "selfdestruct")}
	var damage = battle.actions.getDamage(pokemon, pokemon, move)
	if (not (JS.type_of(damage) == "number")):
		JS.throw_error(JS.error("Confusion damage not dealt", "Error"))
		return null
	battle.directDamage(damage)
	return false

static func _partiallytrapped_durationCallback_20(battle, target = null, source = null):
	return battle.random(3, 6)

static func _lockedmove_durationCallback_21(battle):
	return battle.random(2, 4)

static func _lockedmove_onResidual_22(battle, target = null):
	if ((JS.seq((null if JS.nullish(target.lastMove) else JS.getp(target.lastMove, "id")), "struggle")) or (JS.seq(target.status, "slp"))):
		JS.del(target.volatiles, "lockedmove")

static func _lockedmove_onStart_23(battle, target = null, source = null, effect = null):
	JS.setp(battle.effectState, "move", JS.getp(effect, "id"))

static func _lockedmove_onAfterMove_24(battle, pokemon = null):
	if JS.seq(JS.getp(battle.effectState, "duration"), 1):
		pokemon.removeVolatile("lockedmove")

static func _lockedmove_onEnd_25(battle, target = null):
	JS.del(target.volatiles, "confusion")
	if not (JS.truthy(target.side.getSideCondition("safeguard"))):
		target.addVolatile("confusion")

static func _lockedmove_onLockMove_26(battle):
	return JS.getp(battle.effectState, "move")

static func _lockedmove_onMoveAborted_27(battle, pokemon = null):
	JS.del(pokemon.volatiles, "lockedmove")

static func _sandstorm_onWeather_28(battle, target = null):
	battle.damage(JS.div(target.baseMaxhp, 8))

static func _stall_onStart_29(battle):
	JS.setp(battle.effectState, "counter", 127)

static func _stall_onStallMove_30(battle):
	var _t1 = JS.floor_(JS.getp(battle.effectState, "counter"))
	var counter = (_t1 if JS.truthy(_t1) else 127)
	battle.debug(("Success chance: " + JS.string(JS.div(JS.round_(JS.div((counter * 1000), 255)), 10)) + "% (" + JS.string(counter) + "/255)"))
	return battle.randomChance(counter, 255)

static func _stall_onRestart_31(battle):
	JS.setp(battle.effectState, "counter", JS.div(JS.getp(battle.effectState, "counter"), 2))
	JS.setp(battle.effectState, "duration", 2)

static func _residualdmg_onStart_32(battle, target = null):
	JS.setp(JS.getp(target.volatiles, "residualdmg"), "counter", 0)

static func _residualdmg_onAfterMoveSelf_33(battle, pokemon = null):
	if JS.includes(["brn", "psn", "tox"], pokemon.status):
		JS.setp(JS.getp(pokemon.volatiles, "residualdmg"), "counter", JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "residualdmg"), "counter")) + 1)

static func _residualdmg_onAfterSwitchInSelf_34(battle, pokemon = null):
	if JS.includes(["brn", "psn", "tox"], pokemon.status):
		JS.setp(JS.getp(pokemon.volatiles, "residualdmg"), "counter", JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "residualdmg"), "counter")) + 1)

static func residualdmg(battle = null, pokemon = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "residualdmg")):
		var residualDmg = JS.call_fn(battle.clampIntRange, battle, [(JS.floor_(JS.div(pokemon.maxhp, 16)) * JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "residualdmg"), "counter"))), 1])
		battle.damage(residualDmg, pokemon)
		battle.hint("In Gen 2, Toxic's counter is retained through Baton Pass/Heal Bell and applies to PSN/BRN.", true)
	else:
		battle.damage(JS.call_fn(battle.clampIntRange, battle, [JS.floor_(JS.div(pokemon.maxhp, 8)), 1]), pokemon)

