class_name PSModGen1stadiumConditions
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen1stadium/conditions.ts.

static var Conditions: Dictionary = {
	"brn": {"name": "brn", "effectType": "Status", "onStart": JSFunction.new(PSModGen1stadiumConditions._brn_onStart_1, true), "onAfterMoveSelfPriority": 2, "onAfterMoveSelf": JSFunction.new(PSModGen1stadiumConditions._brn_onAfterMoveSelf_2, true), "onAfterSwitchInSelf": JSFunction.new(PSModGen1stadiumConditions._brn_onAfterSwitchInSelf_3, true)},
	"par": {"name": "par", "effectType": "Status", "onStart": JSFunction.new(PSModGen1stadiumConditions._par_onStart_4, true), "onBeforeMovePriority": 2, "onBeforeMove": JSFunction.new(PSModGen1stadiumConditions._par_onBeforeMove_5, true)},
	"slp": {"name": "slp", "effectType": "Status", "onStart": JSFunction.new(PSModGen1stadiumConditions._slp_onStart_6, true), "onBeforeMovePriority": 2, "onBeforeMove": JSFunction.new(PSModGen1stadiumConditions._slp_onBeforeMove_7, true), "onAfterMoveSelf": JSFunction.new(PSModGen1stadiumConditions._slp_onAfterMoveSelf_8, true)},
	"frz": {"name": "frz", "effectType": "Status", "onStart": JSFunction.new(PSModGen1stadiumConditions._frz_onStart_9, true), "onBeforeMovePriority": 2, "onBeforeMove": JSFunction.new(PSModGen1stadiumConditions._frz_onBeforeMove_10, true), "onHit": JSFunction.new(PSModGen1stadiumConditions._frz_onHit_11, true)},
	"psn": {"name": "psn", "effectType": "Status", "onStart": JSFunction.new(PSModGen1stadiumConditions._psn_onStart_12, true), "onAfterMoveSelfPriority": 2, "onAfterMoveSelf": JSFunction.new(PSModGen1stadiumConditions._psn_onAfterMoveSelf_13, true), "onAfterSwitchInSelf": JSFunction.new(PSModGen1stadiumConditions._psn_onAfterSwitchInSelf_14, true)},
	"confusion": {"inherit": true, "onStart": JSFunction.new(PSModGen1stadiumConditions._confusion_onStart_15, true)},
	"flinch": {"inherit": true, "onStart": null},
	"partiallytrapped": {"name": "partiallytrapped", "duration": 2, "onBeforeMovePriority": 1, "onStart": JSFunction.new(PSModGen1stadiumConditions._partiallytrapped_onStart_16, true), "onBeforeMove": JSFunction.new(PSModGen1stadiumConditions._partiallytrapped_onBeforeMove_17, true), "onEnd": JSFunction.new(PSModGen1stadiumConditions._partiallytrapped_onEnd_18, true)},
}

static func _brn_onStart_1(battle, target = null):
	battle.add("-status", target, "brn")

static func _brn_onAfterMoveSelf_2(battle, pokemon = null):
	battle.damage(JS.call_fn(battle.clampIntRange, battle, [JS.floor_(JS.div(pokemon.maxhp, 16)), 1]))

static func _brn_onAfterSwitchInSelf_3(battle, pokemon = null):
	battle.damage(JS.call_fn(battle.clampIntRange, battle, [JS.floor_(JS.div(pokemon.maxhp, 16)), 1]))

static func _par_onStart_4(battle, target = null):
	battle.add("-status", target, "par")

static func _par_onBeforeMove_5(battle, pokemon = null):
	if battle.randomChance(63, 256):
		battle.add("cant", pokemon, "par")
		pokemon.removeVolatile("bide")
		pokemon.removeVolatile("lockedmove")
		pokemon.removeVolatile("twoturnmove")
		pokemon.removeVolatile("invulnerability")
		pokemon.removeVolatile("partialtrappinglock")
		return false

static func _slp_onStart_6(battle, target = null, source = null, sourceEffect = null):
	if ((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")) == "Move"):
		battle.add("-status", target, "slp", ("[from] move: " + JS.getp(sourceEffect, "name")))
	else:
		battle.add("-status", target, "slp")
	JS.setp(battle.effectState, "startTime", battle.random(1, 4))
	JS.setp(battle.effectState, "time", JS.getp(battle.effectState, "startTime"))
	if target.removeVolatile("nightmare"):
		battle.add("-end", target, "Nightmare", "[silent]")

static func _slp_onBeforeMove_7(battle, pokemon = null, target = null, move = null):
	JS.setp(pokemon.statusState, "time", JS.to_num(JS.getp(pokemon.statusState, "time")) - 1)
	battle.add("cant", pokemon, "slp")
	pokemon.lastMove = JS.NULL
	return false

static func _slp_onAfterMoveSelf_8(battle, pokemon = null):
	if (JS.to_num(JS.getp(pokemon.statusState, "time")) <= 0):
		pokemon.cureStatus()

static func _frz_onStart_9(battle, target = null):
	battle.add("-status", target, "frz")

static func _frz_onBeforeMove_10(battle, pokemon = null, target = null, move = null):
	battle.add("cant", pokemon, "frz")
	pokemon.lastMove = JS.NULL
	return false

static func _frz_onHit_11(battle, target = null, source = null, move = null):
	if (((JS.getp(move, "type") == "Fire")) and ((not (JS.getp(move, "category") == "Status")))):
		target.cureStatus()

static func _psn_onStart_12(battle, target = null):
	battle.add("-status", target, "psn")

static func _psn_onAfterMoveSelf_13(battle, pokemon = null):
	battle.damage(JS.call_fn(battle.clampIntRange, battle, [JS.floor_(JS.div(pokemon.maxhp, 16)), 1]))

static func _psn_onAfterSwitchInSelf_14(battle, pokemon = null):
	battle.damage(JS.call_fn(battle.clampIntRange, battle, [JS.floor_(JS.div(pokemon.maxhp, 16)), 1]))

static func _confusion_onStart_15(battle, target = null):
	battle.add("-start", target, "confusion")
	JS.setp(battle.effectState, "time", battle.random(2, 6))

static func _partiallytrapped_onStart_16(battle, target = null, source = null, effect = null):
	battle.add("-activate", target, ("move: " + JS.string(effect)), ("[of] " + JS.string(source)))

static func _partiallytrapped_onBeforeMove_17(battle, pokemon = null):
	if ((JS.truthy(JS.getp(battle.effectState, "source"))) and (((not (JS.truthy(JS.getp(JS.getp(battle.effectState, "source"), "isActive")))) or ((JS.to_num(JS.getp(JS.getp(battle.effectState, "source"), "hp")) <= 0))))):
		pokemon.removeVolatile("partiallytrapped")
		return null
	battle.add("cant", pokemon, "partiallytrapped")
	return false

static func _partiallytrapped_onEnd_18(battle, pokemon = null):
	battle.add("-end", pokemon, JS.getp(battle.effectState, "sourceEffect"), "[partiallytrapped]")

