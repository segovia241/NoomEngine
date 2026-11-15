class_name PSModAfdAbilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/afd/abilities.ts.

static var Abilities: Dictionary = {
	"chaossaliva": {"onSourceDamagingHit": JSFunction.new(PSModAfdAbilities._chaossaliva_onSourceDamagingHit_1, true), "flags": {}, "name": "Chaos Saliva", "gen": 9, "shortDesc": "Contact moves have a 20% chance to paralyze and a 20% chance to confuse."},
	"faststart": {"onStart": JSFunction.new(PSModAfdAbilities._faststart_onStart_2, true), "onResidualOrder": 28, "onResidualSubOrder": 2, "onResidual": JSFunction.new(PSModAfdAbilities._faststart_onResidual_3, true), "onModifyAtkPriority": 5, "onModifyAtk": JSFunction.new(PSModAfdAbilities._faststart_onModifyAtk_4, true), "onModifySpe": JSFunction.new(PSModAfdAbilities._faststart_onModifySpe_5, true), "onEnd": JSFunction.new(PSModAfdAbilities._faststart_onEnd_6, true), "flags": {}, "name": "Fast Start", "rating": -1, "gen": 9},
	"ironfist": {"inherit": true, "onBasePower": JSFunction.new(PSModAfdAbilities._ironfist_onBasePower_7, true)},
	"supermegalauncher": {"onBasePowerPriority": 19, "onBasePower": JSFunction.new(PSModAfdAbilities._supermegalauncher_onBasePower_8, true), "flags": {}, "name": "Mega Launcher", "desc": "This Pokemon's pulse moves have their power multiplied by 4. Heal Pulse restores 8/4 of a target's maximum HP, rounded half down.", "shortDesc": "This Pokemon's pulse moves have 4x power. Heal Pulse heals 8/4 target's max HP.", "rating": 3, "gen": 9},
	"discourage": {"onStart": JSFunction.new(PSModAfdAbilities._discourage_onStart_9, true), "flags": {}, "name": "Discourage", "rating": 3.5, "num": 999, "gen": 9},
	"adaptability": {"inherit": true, "onModifySTAB": JSFunction.new(PSModAfdAbilities._adaptability_onModifySTAB_10, true)},
	"icebody": {"inherit": true, "onDamagingHit": JSFunction.new(PSModAfdAbilities._icebody_onDamagingHit_11, true)},
	"noretreat": {"onStart": JSFunction.new(PSModAfdAbilities._noretreat_onStart_12, true), "onFoeBeforeSwitchOut": JSFunction.new(PSModAfdAbilities._noretreat_onFoeBeforeSwitchOut_13, true), "name": "No Retreat", "flags": {"breakable": 1}},
	"itsexcadrillintime": {"onModifySpe": JSFunction.new(PSModAfdAbilities._itsexcadrillintime_onModifySpe_14, true), "onImmunity": JSFunction.new(PSModAfdAbilities._itsexcadrillintime_onImmunity_15, true), "onBasePowerPriority": 21, "onBasePower": JSFunction.new(PSModAfdAbilities._itsexcadrillintime_onBasePower_16, true), "name": "It's Excadrillin' Time!", "flags": {}},
	"goodasgold": {"inherit": true, "onTryHit": JSFunction.new(PSModAfdAbilities._goodasgold_onTryHit_17, true)},
	"intimidate2": {"onStart": JSFunction.new(PSModAfdAbilities._intimidate2_onStart_18, true), "flags": {}, "name": "Intimidate 2", "rating": 3.5, "num": 22},
	"asonemonarch": {"onSwitchInPriority": 1, "onStart": JSFunction.new(PSModAfdAbilities._asonemonarch_onStart_19, true), "onEnd": JSFunction.new(PSModAfdAbilities._asonemonarch_onEnd_20, true), "onFoeTryEatItem": JSFunction.new(PSModAfdAbilities._asonemonarch_onFoeTryEatItem_21, true), "flags": {"failroleplay": 1, "noreceiver": 1, "noentrain": 1, "notrace": 1, "failskillswap": 1, "cantsuppress": 1}, "name": "As One (Monarch)", "rating": 3.5, "num": 266},
	"intimidate": {"inherit": true, "onStart": JSFunction.new(PSModAfdAbilities._intimidate_onStart_22, true)},
}

static func _chaossaliva_onSourceDamagingHit_1(battle, damage = null, target = null, source = null, move = null):
	if ((target.hasAbility("shielddust")) or (target.hasItem("covertcloak"))):
		return null
	if battle.checkMoveMakesContact(move, target, source):
		if battle.randomChance(2, 10):
			target.trySetStatus("par", source)
		if battle.randomChance(2, 10):
			target.addVolatile("confusion", source)

static func _faststart_onStart_2(battle, pokemon = null):
	battle.add("-start", pokemon, "ability: Fast Start")
	JS.setp(battle.effectState, "counter", 5)

static func _faststart_onResidual_3(battle, pokemon = null):
	if ((JS.truthy(pokemon.activeTurns)) and (JS.truthy(JS.getp(battle.effectState, "counter")))):
		JS.setp(battle.effectState, "counter", JS.to_num(JS.getp(battle.effectState, "counter")) - 1)
		if not (JS.truthy(JS.getp(battle.effectState, "counter"))):
			battle.add("-end", pokemon, "Fast Start")
			JS.del(battle.effectState, "counter")

static func _faststart_onModifyAtk_4(battle, atk = null, pokemon = null):
	if JS.truthy(JS.getp(battle.effectState, "counter")):
		return battle.chainModify(2)

static func _faststart_onModifySpe_5(battle, spe = null, pokemon = null):
	if JS.truthy(JS.getp(battle.effectState, "counter")):
		return battle.chainModify(2)

static func _faststart_onEnd_6(battle, pokemon = null):
	if JS.getp(pokemon, "beingCalledBack"):
		return null
	battle.add("-end", pokemon, "Fast Start", "[silent]")

static func _ironfist_onBasePower_7(battle, basePower = null, attacker = null, defender = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "punch")):
		battle.debug("Iron Fist boost")
		return battle.chainModify([8192, 4096])

static func _supermegalauncher_onBasePower_8(battle, basePower = null, attacker = null, defender = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "pulse")):
		return battle.chainModify(4)

static func _discourage_onStart_9(battle, pokemon = null):
	var activated = false
	var _it1 = pokemon.adjacentFoes()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if not (activated):
			battle.add("-ability", pokemon, "Discourage", "boost")
			activated = true
		if JS.truthy(JS.getp(target.volatiles, "substitute")):
			battle.add("-immune", target)
		else:
			battle.boost({"spa": -1}, target, pokemon, JS.NULL, true)

static func _adaptability_onModifySTAB_10(battle, stab = null, source = null, target = null, move = null):
	if ((JS.getp(move, "forceSTAB")) or (source.hasType(JS.getp(move, "type")))):
		var types = source.getTypes()
		if JS.seq(JS.getp(types, 0), JS.getp(move, "type")):
			return 2.3
		if ((JS.getp(types, 1)) and (JS.seq(JS.getp(types, 1), JS.getp(move, "type")))):
			return 1.6
		if JS.seq(stab, 2.3):
			return 2.55
		return 2.7

static func _icebody_onDamagingHit_11(battle, damage = null, target = null, source = null, move = null):
	if battle.checkMoveMakesContact(move, source, target):
		if battle.randomChance(1, 10):
			source.trySetStatus("frz", target)

static func _noretreat_onStart_12(battle, target = null):
	battle.add("-start", target, "move: No Retreat")

static func _noretreat_onFoeBeforeSwitchOut_13(battle, pokemon = null):
	if ((((((not (pokemon)) or (pokemon.fainted))) or ((JS.to_num(pokemon.hp) <= 0)))) or (pokemon.hasAbility("noretreat"))):
		return null
	var success = (not not (JS.truthy(battle.damage(JS.div(pokemon.maxhp, 4), pokemon, JS.getp(battle.effectState, "target")))))
	if not (JS.truthy(pokemon.hp)):
		battle.resolveFaints()
		return null
	if success:
		pokemon.tryTrap()

static func _itsexcadrillintime_onModifySpe_14(battle, spe = null, pokemon = null):
	if battle.field.isWeather("sandstorm"):
		return battle.chainModify(2)

static func _itsexcadrillintime_onImmunity_15(battle, type = null, pokemon = null):
	if (type == "sandstorm"):
		return false

static func _itsexcadrillintime_onBasePower_16(battle, basePower = null, attacker = null, defender = null, move = null):
	if battle.field.isWeather("sandstorm"):
		if (((((JS.getp(move, "type") == "Rock")) or ((JS.getp(move, "type") == "Ground")))) or ((JS.getp(move, "type") == "Steel"))):
			battle.debug("Sand Force boost")
			return battle.chainModify([5325, 4096])

static func _goodasgold_onTryHit_17(battle, target = null, source = null, move = null):
	if (((not (JS.getp(move, "category") == "Special"))) and ((not JS.seq(target, source)))):
		battle.add("-immune", target, "[from] ability: Good as Gold")
		return JS.NULL

static func _intimidate2_onStart_18(battle, pokemon = null):
	var activated = false
	var timesActivated = 0
	var _it1 = pokemon.adjacentFoes()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if not (activated):
			battle.add("-ability", pokemon, "Intimidate 2", "boost")
			activated = true
		if JS.truthy(JS.getp(target.volatiles, "substitute")):
			battle.add("-immune", target)
		else:
			battle.boost({"atk": -1}, target, pokemon, JS.NULL, true)
			timesActivated = timesActivated + 1
	if (timesActivated > 0):
		var i = 0
		while (i < timesActivated):
			battle.boost({"atk": 1}, pokemon, pokemon, JS.NULL, true)
			i = i + 1

static func _asonemonarch_onStart_19(battle, pokemon = null):
	if JS.truthy(JS.getp(battle.effectState, "unnerved")):
		return null
	battle.add("-ability", pokemon, "As One")
	battle.add("-ability", pokemon, "Unnerve")
	JS.setp(battle.effectState, "unnerved", true)

static func _asonemonarch_onEnd_20(battle):
	JS.setp(battle.effectState, "unnerved", false)

static func _asonemonarch_onFoeTryEatItem_21(battle):
	return (not JS.truthy(JS.getp(battle.effectState, "unnerved")))

static func _intimidate_onStart_22(battle, pokemon = null):
	var activated = false
	var _it1 = pokemon.adjacentFoes()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if not (activated):
			battle.add("-ability", pokemon, "Intimidate", "boost")
			activated = true
		if JS.truthy(JS.getp(target.volatiles, "substitute")):
			battle.add("-immune", target)
		else:
			battle.boost({"atk": -2}, target, pokemon, JS.NULL, true)

