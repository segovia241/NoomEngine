class_name PSModMonkeyspawAbilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/monkeyspaw/abilities.ts.

static var Abilities: Dictionary = {
	"slowstart": {"inherit": true, "condition": {"duration": 5, "durationCallback": JSFunction.new(PSModMonkeyspawAbilities._slowstart_durationCallback_1, true), "onResidualOrder": 28, "onResidualSubOrder": 2, "onStart": JSFunction.new(PSModMonkeyspawAbilities._slowstart_onStart_2, true), "onModifyAtkPriority": 5, "onModifyAtk": JSFunction.new(PSModMonkeyspawAbilities._slowstart_onModifyAtk_3, true), "onModifySpe": JSFunction.new(PSModMonkeyspawAbilities._slowstart_onModifySpe_4, true), "onEnd": JSFunction.new(PSModMonkeyspawAbilities._slowstart_onEnd_5, true)}},
}

static func _slowstart_durationCallback_1(battle, target = null, source = null, effect = null):
	if JS.truthy(JS.getp(target.m, "revivedByMonkeysPaw")):
		return 0
	return 5

static func _slowstart_onStart_2(battle, target = null, source = null, effect = null):
	if JS.truthy(JS.getp(target.m, "revivedByMonkeysPaw")):
		JS.setp(battle.effectState, "duration", 0)
	battle.add("-start", target, "ability: Slow Start")

static func _slowstart_onModifyAtk_3(battle, atk = null, pokemon = null):
	return battle.chainModify(0.5)

static func _slowstart_onModifySpe_4(battle, spe = null, pokemon = null):
	return battle.chainModify(0.5)

static func _slowstart_onEnd_5(battle, target = null):
	battle.add("-end", target, "Slow Start")

