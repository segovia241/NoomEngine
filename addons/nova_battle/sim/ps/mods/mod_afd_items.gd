class_name PSModAfdItems
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/afd/items.ts.

static var Items: Dictionary = {
	"hoots": {"name": "Hoots", "spritenum": 715, "fling": {"basePower": 80}, "num": 1120, "gen": 8},
	"luckycharm": {"name": "Lucky Charm", "onModifyMovePriority": -2, "onModifyMove": JSFunction.new(PSModAfdItems._luckycharm_onModifyMove_1, true), "spritenum": 707, "fling": {"basePower": 120}, "num": 9999, "gen": 9},
	"onikaburger": {"name": "Onika Burger", "desc": "PP and damage of every move is halved. Gain 25% max HP at the end of each turn.", "shortDesc": "PP and damage of every move is halved. Gain 25% max HP at the end of each turn.", "onStart": JSFunction.new(PSModAfdItems._onikaburger_onStart_2, true), "onModifyDamage": JSFunction.new(PSModAfdItems._onikaburger_onModifyDamage_3, true), "onResidualOrder": 5, "onResidualSubOrder": 4, "onResidual": JSFunction.new(PSModAfdItems._onikaburger_onResidual_4, true)},
	"wardtag": {"name": "Ward Tag", "desc": "Reflects back 125% of the damage that would've been dealt. One-time use.", "shortDesc": "Reflects back 125% of the damage that would've been dealt. One-time use.", "onDamage": JSFunction.new(PSModAfdItems._wardtag_onDamage_5, true)},
	"strengthpolicy": {"name": "Strength Policy", "spritenum": 609, "fling": {"basePower": 80}, "onDamagingHit": JSFunction.new(PSModAfdItems._strengthpolicy_onDamagingHit_6, true), "boosts": {"def": 2, "spd": 2}, "num": 639, "gen": 6},
}

static func _luckycharm_onModifyMove_1(battle, move = null, pokemon = null, target = null):
	var trigger = false
	if JS.truthy(JS.getp(move, "secondaries")):
		battle.debug("doubling secondary chance")
		var _it1 = JS.getp(move, "secondaries")
		var _i2 = 0
		while _i2 < _it1.size():
			var secondary = _it1[_i2]
			_i2 += 1
			if ((JS.truthy(JS.getp(secondary, "chance"))) and ((JS.to_num(JS.getp(secondary, "chance")) < 100))):
				JS.setp(secondary, "chance", 100)
				if not (trigger):
					trigger = true
	if JS.truthy((null if JS.nullish(JS.getp(move, "self")) else JS.getp(JS.getp(move, "self"), "chance"))):
		JS.setp(JS.getp(move, "self"), "chance", 100)
		trigger = true
	if trigger:
		pokemon.useItem()

static func _onikaburger_onStart_2(battle, target = null):
	if JS.truthy(JS.getp(target.m, "onikaBurger")):
		return null
	JS.setp(target.m, "onikaBurger", true)
	var _it1 = target.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		var deductPP = target.deductPP(JS.getp(moveSlot, "id"), JS.div(JS.getp(moveSlot, "maxpp"), 2), target)
		if not (JS.truthy(deductPP)):
			continue
		battle.add("-activate", target, "item: Onika Burger", JS.getp(moveSlot, "move"), deductPP)

static func _onikaburger_onModifyDamage_3(battle):
	return battle.chainModify(0.5)

static func _onikaburger_onResidual_4(battle, pokemon = null):
	battle.heal(JS.div(pokemon.baseMaxhp, 4))

static func _wardtag_onDamage_5(battle, damage = null, target = null, source = null, effect = null):
	if ((((((source) and ((not JS.seq(target, source))))) and (((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move")))) and (target.useItem())):
		battle.add("-activate", target, "item: Ward Tag")
		battle.damage(JS.div((damage * 5), 4), source, target)
		return 0

static func _strengthpolicy_onDamagingHit_6(battle, damage = null, target = null, source = null, move = null):
	if ((((not (JS.truthy(JS.getp(move, "damage")))) and (not (JS.truthy(JS.getp(move, "damageCallback")))))) and ((JS.to_num(JS.getp(target.getMoveHitData(move), "typeMod")) < 0))):
		target.useItem()

