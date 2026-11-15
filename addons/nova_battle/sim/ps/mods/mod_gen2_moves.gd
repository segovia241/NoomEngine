class_name PSModGen2Moves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen2/moves.ts.

static var Moves: Dictionary = {
	"aeroblast": {"inherit": true, "critRatio": 3},
	"beatup": {"inherit": true, "onModifyMove": JSFunction.new(PSModGen2Moves._beatup_onModifyMove_1, true)},
	"bellydrum": {"inherit": true, "onHit": JSFunction.new(PSModGen2Moves._bellydrum_onHit_2, true)},
	"bide": {"inherit": true, "condition": {"inherit": true, "durationCallback": JSFunction.new(PSModGen2Moves._bide_durationCallback_3, true), "onLockMove": null, "onSemiLockMove": "bide"}},
	"conversion2": {"inherit": true, "onHit": JSFunction.new(PSModGen2Moves._conversion2_onHit_4, true)},
	"counter": {"inherit": true, "damageCallback": JSFunction.new(PSModGen2Moves._counter_damageCallback_5, true), "beforeTurnCallback": null, "onTry": null, "condition": {}, "priority": -1},
	"crabhammer": {"inherit": true, "critRatio": 3},
	"crosschop": {"inherit": true, "critRatio": 3},
	"curse": {"inherit": true, "condition": {"inherit": true, "onAfterMoveSelfPriority": 0, "onAfterMoveSelf": JSFunction.new(PSModGen2Moves._curse_onAfterMoveSelf_6, true), "onResidual": null}},
	"destinybond": {"inherit": true, "condition": {"inherit": true, "onFaint": JSFunction.new(PSModGen2Moves._destinybond_onFaint_7, true)}},
	"detect": {"inherit": true, "priority": 2},
	"dig": {"inherit": true, "onPrepareHit": JSFunction.new(PSModGen2Moves._dig_onPrepareHit_8, true), "condition": {"inherit": true, "onInvulnerability": JSFunction.new(PSModGen2Moves._dig_onInvulnerability_9, true), "onSourceModifyDamage": null, "onSourceBasePower": JSFunction.new(PSModGen2Moves._dig_onSourceBasePower_10, true)}},
	"doubleedge": {"inherit": true, "recoil": [25, 100]},
	"encore": {"inherit": true, "condition": {"inherit": true, "onStart": JSFunction.new(PSModGen2Moves._encore_onStart_11, true), "onResidualOrder": 13, "onResidualSubOrder": null}},
	"endure": {"inherit": true, "priority": 2},
	"explosion": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "metronome": 1, "noparentalbond": 1, "nosketch": 1}},
	"flail": {"inherit": true, "noDamageVariance": true, "willCrit": false},
	"fly": {"inherit": true, "onPrepareHit": JSFunction.new(PSModGen2Moves._fly_onPrepareHit_12, true), "condition": {"inherit": true, "onInvulnerability": JSFunction.new(PSModGen2Moves._fly_onInvulnerability_13, true), "onSourceModifyDamage": null, "onSourceBasePower": JSFunction.new(PSModGen2Moves._fly_onSourceBasePower_14, true)}},
	"focusenergy": {"inherit": true, "condition": {"inherit": true, "onModifyCritRatio": JSFunction.new(PSModGen2Moves._focusenergy_onModifyCritRatio_15, true)}},
	"foresight": {"inherit": true, "onTryHit": JSFunction.new(PSModGen2Moves._foresight_onTryHit_16, true), "condition": {"inherit": true, "noCopy": false}},
	"frustration": {"inherit": true, "basePowerCallback": JSFunction.new(PSModGen2Moves._frustration_basePowerCallback_17, true)},
	"healbell": {"inherit": true, "onHit": JSFunction.new(PSModGen2Moves._healbell_onHit_18, true)},
	"highjumpkick": {"inherit": true, "onMoveFail": JSFunction.new(PSModGen2Moves._highjumpkick_onMoveFail_19, true)},
	"jumpkick": {"inherit": true, "onMoveFail": JSFunction.new(PSModGen2Moves._jumpkick_onMoveFail_20, true)},
	"karatechop": {"inherit": true, "critRatio": 3},
	"leechseed": {"inherit": true, "onHit": null, "condition": {"inherit": true, "onResidual": null, "onAfterMoveSelfPriority": 2, "onAfterMoveSelf": JSFunction.new(PSModGen2Moves._leechseed_onAfterMoveSelf_21, true)}},
	"lightscreen": {"inherit": true, "condition": {"duration": 5, "onSideStart": JSFunction.new(PSModGen2Moves._lightscreen_onSideStart_22, true), "onSideResidualOrder": 9, "onSideEnd": JSFunction.new(PSModGen2Moves._lightscreen_onSideEnd_23, true)}},
	"lockon": {"inherit": true, "onTryHit": JSFunction.new(PSModGen2Moves._lockon_onTryHit_24, true), "condition": {"inherit": true, "onSourceInvulnerability": null}},
	"lowkick": {"inherit": true, "accuracy": 90, "basePower": 50, "basePowerCallback": null, "secondary": {"chance": 30, "volatileStatus": "flinch"}},
	"meanlook": {"inherit": true, "flags": {"reflectable": 1, "mirror": 1, "metronome": 1}},
	"metronome": {"inherit": true, "flags": {"failencore": 1, "nosketch": 1}},
	"mimic": {"inherit": true, "accuracy": 100, "flags": {"protect": 1, "bypasssub": 1, "allyanim": 1, "failencore": 1, "noassist": 1, "nosketch": 1}},
	"mindreader": {"inherit": true, "onTryHit": JSFunction.new(PSModGen2Moves._mindreader_onTryHit_25, true)},
	"mirrorcoat": {"inherit": true, "damageCallback": JSFunction.new(PSModGen2Moves._mirrorcoat_damageCallback_26, true), "beforeTurnCallback": null, "onTry": null, "condition": {}, "priority": -1},
	"mirrormove": {"inherit": true, "flags": {"metronome": 1, "failencore": 1, "nosketch": 1}, "onHit": JSFunction.new(PSModGen2Moves._mirrormove_onHit_27, true)},
	"mist": {"inherit": true, "volatileStatus": "mist", "sideCondition": null, "condition": {"onStart": JSFunction.new(PSModGen2Moves._mist_onStart_28, true), "onTryBoost": JSFunction.new(PSModGen2Moves._mist_onTryBoost_29, true)}, "target": "self"},
	"moonlight": {"inherit": true, "onHit": JSFunction.new(PSModGen2Moves._moonlight_onHit_30, true)},
	"morningsun": {"inherit": true, "onHit": JSFunction.new(PSModGen2Moves._morningsun_onHit_31, true)},
	"nightmare": {"inherit": true, "condition": {"inherit": true, "onResidual": null, "onAfterMoveSelfPriority": 1, "onAfterMoveSelf": JSFunction.new(PSModGen2Moves._nightmare_onAfterMoveSelf_32, true)}},
	"outrage": {"inherit": true, "onMoveFail": JSFunction.new(PSModGen2Moves._outrage_onMoveFail_33, true)},
	"painsplit": {"inherit": true, "accuracy": 100},
	"perishsong": {"inherit": true, "condition": {"inherit": true, "onResidualOrder": 4}},
	"petaldance": {"inherit": true, "onMoveFail": JSFunction.new(PSModGen2Moves._petaldance_onMoveFail_34, true)},
	"poisongas": {"inherit": true, "ignoreImmunity": false},
	"poisonpowder": {"inherit": true, "ignoreImmunity": false},
	"protect": {"inherit": true, "priority": 2},
	"psywave": {"inherit": true, "damageCallback": JSFunction.new(PSModGen2Moves._psywave_damageCallback_35, true)},
	"pursuit": {"inherit": true, "onModifyMove": null, "condition": {"inherit": true, "onFoeBeforeSwitchOut": JSFunction.new(PSModGen2Moves._pursuit_onFoeBeforeSwitchOut_36, true)}},
	"razorleaf": {"inherit": true, "critRatio": 3},
	"razorwind": {"inherit": true, "accuracy": 75, "critRatio": 3, "onPrepareHit": JSFunction.new(PSModGen2Moves._razorwind_onPrepareHit_37, true)},
	"reflect": {"inherit": true, "condition": {"duration": 5, "onSideStart": JSFunction.new(PSModGen2Moves._reflect_onSideStart_38, true), "onSideResidualOrder": 9, "onSideEnd": JSFunction.new(PSModGen2Moves._reflect_onSideEnd_39, true)}},
	"rest": {"inherit": true, "onTry": JSFunction.new(PSModGen2Moves._rest_onTry_40, true), "onHit": JSFunction.new(PSModGen2Moves._rest_onHit_41, true)},
	"return": {"inherit": true, "basePowerCallback": JSFunction.new(PSModGen2Moves._return_basePowerCallback_42, true)},
	"reversal": {"inherit": true, "noDamageVariance": true, "willCrit": false},
	"roar": {"inherit": true, "onTryHit": JSFunction.new(PSModGen2Moves._roar_onTryHit_43, true), "priority": -1},
	"safeguard": {"inherit": true, "condition": {"inherit": true, "onSideResidualOrder": 8}},
	"selfdestruct": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "metronome": 1, "noparentalbond": 1, "nosketch": 1}},
	"sketch": {"inherit": true, "flags": {"bypasssub": 1, "failencore": 1, "noassist": 1, "nosketch": 1}, "onHit": JSFunction.new(PSModGen2Moves._sketch_onHit_44, true)},
	"skullbash": {"inherit": true, "onPrepareHit": JSFunction.new(PSModGen2Moves._skullbash_onPrepareHit_45, true)},
	"skyattack": {"inherit": true, "critRatio": 1, "onPrepareHit": JSFunction.new(PSModGen2Moves._skyattack_onPrepareHit_46, true), "secondary": null},
	"slash": {"inherit": true, "critRatio": 3},
	"sleeptalk": {"inherit": true, "flags": {"failencore": 1, "nosleeptalk": 1, "nosketch": 1}, "onHit": JSFunction.new(PSModGen2Moves._sleeptalk_onHit_47, true)},
	"solarbeam": {"inherit": true, "onPrepareHit": JSFunction.new(PSModGen2Moves._solarbeam_onPrepareHit_48, true), "onBasePower": null},
	"spiderweb": {"inherit": true, "flags": {"reflectable": 1, "mirror": 1, "metronome": 1}},
	"spikes": {"inherit": true, "condition": {"inherit": true, "onSideRestart": null}},
	"substitute": {"inherit": true, "condition": {"inherit": true, "onTryPrimaryHit": JSFunction.new(PSModGen2Moves._substitute_onTryPrimaryHit_49, true)}},
	"swagger": {"inherit": true, "onTryHit": JSFunction.new(PSModGen2Moves._swagger_onTryHit_50, true)},
	"synthesis": {"inherit": true, "onHit": JSFunction.new(PSModGen2Moves._synthesis_onHit_51, true)},
	"thief": {"inherit": true, "onAfterHit": null, "secondary": {"chance": 100, "onHit": JSFunction.new(PSModGen2Moves._thief_onHit_52, true)}},
	"thrash": {"inherit": true, "onMoveFail": JSFunction.new(PSModGen2Moves._thrash_onMoveFail_53, true)},
	"toxic": {"inherit": true, "ignoreImmunity": false},
	"transform": {"inherit": true, "flags": {"bypasssub": 1, "metronome": 1, "failencore": 1, "nosketch": 1}},
	"triattack": {"inherit": true, "onHit": JSFunction.new(PSModGen2Moves._triattack_onHit_54, true), "secondary": {"chance": 20, "onHit": JSFunction.new(PSModGen2Moves._triattack_onHit_55, true)}},
	"triplekick": {"inherit": true, "multiaccuracy": false, "multihit": [1, 3]},
	"whirlwind": {"inherit": true, "onTryHit": JSFunction.new(PSModGen2Moves._whirlwind_onTryHit_56, true), "priority": -1},
}

static func _beatup_onModifyMove_1(battle, move = null, pokemon = null):
	JS.setp(move, "type", "???")
	JS.setp(move, "category", "Special")
	var _f1 = func(ally = null):
		return ((not (ally.fainted)) and (not (JS.truthy(ally.status))))
	JS.setp(move, "allies", JS.filter(pokemon.side.pokemon, _f1))
	JS.setp(move, "multihit", JS.getp(move, "allies").size())

static func _bellydrum_onHit_2(battle, target = null):
	if (JS.to_num(JS.getp(target.boosts, "atk")) >= 6):
		return false
	if (JS.to_num(target.hp) <= JS.div(target.maxhp, 2)):
		battle.boost({"atk": 2}, JS.NULL, JS.NULL, battle.dex.conditions.get_("bellydrum2"))
		return false
	battle.directDamage(JS.div(target.maxhp, 2))
	var originalStage = JS.getp(target.boosts, "atk")
	var currentStage = originalStage
	var boosts = 0
	var loopStage = 0
	while (currentStage < 6):
		loopStage = currentStage
		currentStage = currentStage + 1
		if (currentStage < 6):
			currentStage = currentStage + 1
		JS.setp(target.boosts, "atk", loopStage)
		if (target.getStat("atk", false, true) < 999):
			JS.setp(target.boosts, "atk", currentStage)
			continue
		JS.setp(target.boosts, "atk", (currentStage - 1))
		break
	boosts = (JS.getp(target.boosts, "atk") - originalStage)
	JS.setp(target.boosts, "atk", originalStage)
	battle.boost({"atk": boosts})

static func _bide_durationCallback_3(battle, target = null, source = null, effect = null):
	return battle.random(3, 5)

static func _conversion2_onHit_4(battle, target = null, source = null):
	if not (JS.truthy(target.lastMove)):
		return false
	var possibleTypes = []
	var lastMove = target.lastMove
	var attackType = ("Normal" if JS.seq(JS.getp(lastMove, "id"), "struggle") else JS.getp(lastMove, "type"))
	var _it1 = battle.dex.types.names()
	var _i2 = 0
	while _i2 < _it1.size():
		var typeName = _it1[_i2]
		_i2 += 1
		var typeCheck = JS.getp(JS.getp(battle.dex.types.get_(typeName), "damageTaken"), attackType)
		if ((JS.seq(typeCheck, 2)) or (JS.seq(typeCheck, 3))):
			possibleTypes.append(typeName)
	if not (JS.truthy(possibleTypes.size())):
		return false
	var randomType = battle.sample(possibleTypes)
	if not (source.setType(randomType)):
		return false
	battle.add("-start", source, "typechange", randomType)

static func _counter_damageCallback_5(battle, pokemon = null, target = null):
	var lastAttackedBy = pokemon.getLastAttackedBy()
	if ((not (JS.truthy((null if JS.nullish(lastAttackedBy) else JS.getp(lastAttackedBy, "move"))))) or (not (JS.getp(lastAttackedBy, "thisTurn")))):
		return false
	var lastMove = JS.getp(lastAttackedBy, "source").lastMove
	if (not JS.seq(JS.getp(lastAttackedBy, "move"), (null if JS.nullish(lastMove) else JS.getp(lastMove, "id")))):
		return false
	if (battle.getCategory(JS.getp(lastAttackedBy, "move")) == "Physical"):
		return (2 * JS.getp(lastAttackedBy, "damage"))
	return false

static func _curse_onAfterMoveSelf_6(battle, pokemon = null):
	battle.damage(JS.div(pokemon.baseMaxhp, 4))

static func _destinybond_onFaint_7(battle, target = null, source = null, effect = null):
	if ((((not (source)) or (not (JS.truthy(effect))))) or (target.isAlly(source))):
		return null
	if (((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(JS.getp(effect, "flags"), "futuremove"))))):
		if JS.truthy(JS.getp(source.volatiles, "dynamax")):
			battle.add("-hint", "Dynamaxed Pokémon are immune to Destiny Bond.")
			return null
		battle.add("-activate", target, "move: Destiny Bond")
		source.faint()

static func _dig_onPrepareHit_8(battle, target = null, source = null):
	return (not JS.seq(source.status, "slp"))

static func _dig_onInvulnerability_9(battle, target = null, source = null, move = null):
	if ((((JS.seq(JS.getp(move, "id"), "earthquake")) or (JS.seq(JS.getp(move, "id"), "magnitude")))) or (JS.seq(JS.getp(move, "id"), "fissure"))):
		return null
	if JS.includes(["attract", "curse", "foresight", "meanlook", "mimic", "nightmare", "spiderweb", "transform"], JS.getp(move, "id")):
		return false
	if JS.seq(target, (null if JS.nullish(JS.getp(source.volatiles, "lockon")) else JS.getp(JS.getp(source.volatiles, "lockon"), "source"))):
		return null
	return false

static func _dig_onSourceBasePower_10(battle, basePower = null, target = null, source = null, move = null):
	if ((JS.seq(JS.getp(move, "id"), "earthquake")) or (JS.seq(JS.getp(move, "id"), "magnitude"))):
		return battle.chainModify(2)

static func _encore_onStart_11(battle, target = null):
	var lockedMove = ((null if JS.nullish(target.lastMoveEncore) else JS.getp(target.lastMoveEncore, "id")) if JS.truthy((null if JS.nullish(target.lastMoveEncore) else JS.getp(target.lastMoveEncore, "id"))) else "")
	var moveSlot = (target.getMoveData(lockedMove) if JS.truthy(lockedMove) else JS.NULL)
	if ((((not (JS.truthy(moveSlot))) or (JS.truthy((null if JS.nullish(target.lastMoveEncore) else JS.getp(JS.getp(target.lastMoveEncore, "flags"), "failencore")))))) or ((JS.to_num(JS.getp(moveSlot, "pp")) <= 0))):
		return false
	JS.setp(battle.effectState, "move", lockedMove)
	battle.add("-start", target, "Encore")
	if JS.seq(JS.getp(battle.effectState, "move"), "pursuit"):
		target.addVolatile("pursuit", target, battle.dex.getActiveMove("pursuit"))

static func _fly_onPrepareHit_12(battle, target = null, source = null):
	return (not JS.seq(source.status, "slp"))

static func _fly_onInvulnerability_13(battle, target = null, source = null, move = null):
	if ((((((JS.seq(JS.getp(move, "id"), "gust")) or (JS.seq(JS.getp(move, "id"), "twister")))) or (JS.seq(JS.getp(move, "id"), "thunder")))) or (JS.seq(JS.getp(move, "id"), "whirlwind"))):
		return null
	if ((((JS.seq(JS.getp(move, "id"), "earthquake")) or (JS.seq(JS.getp(move, "id"), "magnitude")))) or (JS.seq(JS.getp(move, "id"), "fissure"))):
		return false
	if JS.includes(["attract", "curse", "foresight", "meanlook", "mimic", "nightmare", "spiderweb", "transform"], JS.getp(move, "id")):
		return false
	if JS.seq(target, (null if JS.nullish(JS.getp(source.volatiles, "lockon")) else JS.getp(JS.getp(source.volatiles, "lockon"), "source"))):
		return null
	return false

static func _fly_onSourceBasePower_14(battle, basePower = null, target = null, source = null, move = null):
	if ((JS.seq(JS.getp(move, "id"), "gust")) or (JS.seq(JS.getp(move, "id"), "twister"))):
		return battle.chainModify(2)

static func _focusenergy_onModifyCritRatio_15(battle, critRatio = null):
	return (critRatio + 1)

static func _foresight_onTryHit_16(battle, target = null):
	if JS.truthy(JS.getp(target.volatiles, "foresight")):
		return false

static func _frustration_basePowerCallback_17(battle, pokemon = null):
	var _t1 = JS.floor_(JS.div(((((255 - pokemon.happiness)) * 10)), 25))
	return (_t1 if JS.truthy(_t1) else JS.NULL)

static func _healbell_onHit_18(battle, target = null, source = null):
	battle.add("-cureteam", source, "[from] move: Heal Bell")
	var _it1 = target.side.pokemon
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		pokemon.clearStatus()

static func _highjumpkick_onMoveFail_19(battle, target = null, source = null, move = null):
	if target.runImmunity("Fighting"):
		var damage = battle.actions.getDamage(source, target, move, true)
		if (not (JS.type_of(damage) == "number")):
			JS.throw_error(JS.error("Couldn't get High Jump Kick recoil", "Error"))
			return null
		battle.damage(JS.call_fn(battle.clampIntRange, battle, [JS.div(damage, 8), 1]), source, source, move)

static func _jumpkick_onMoveFail_20(battle, target = null, source = null, move = null):
	if target.runImmunity("Fighting"):
		var damage = battle.actions.getDamage(source, target, move, true)
		if (not (JS.type_of(damage) == "number")):
			JS.throw_error(JS.error("Couldn't get Jump Kick recoil", "Error"))
			return null
		battle.damage(JS.call_fn(battle.clampIntRange, battle, [JS.div(damage, 8), 1]), source, source, move)

static func _leechseed_onAfterMoveSelf_21(battle, pokemon = null):
	if not (JS.truthy(pokemon.hp)):
		return null
	var leecher = battle.getAtSlot(JS.getp(JS.getp(pokemon.volatiles, "leechseed"), "sourceSlot"))
	if ((((not (leecher)) or (leecher.fainted))) or ((JS.to_num(leecher.hp) <= 0))):
		return null
	var toLeech = JS.call_fn(battle.clampIntRange, battle, [JS.div(pokemon.maxhp, 8), 1])
	var damage = battle.damage(toLeech, pokemon, leecher)
	if JS.truthy(damage):
		battle.heal(damage, leecher, pokemon)

static func _lightscreen_onSideStart_22(battle, side = null):
	battle.add("-sidestart", side, "move: Light Screen")

static func _lightscreen_onSideEnd_23(battle, side = null):
	battle.add("-sideend", side, "move: Light Screen")

static func _lockon_onTryHit_24(battle, target = null):
	if ((JS.truthy(JS.getp(target.volatiles, "foresight"))) or (JS.truthy(JS.getp(target.volatiles, "lockon")))):
		return false

static func _mindreader_onTryHit_25(battle, target = null):
	if ((JS.truthy(JS.getp(target.volatiles, "foresight"))) or (JS.truthy(JS.getp(target.volatiles, "lockon")))):
		return false

static func _mirrorcoat_damageCallback_26(battle, pokemon = null, target = null):
	var lastAttackedBy = pokemon.getLastAttackedBy()
	if ((not (JS.truthy((null if JS.nullish(lastAttackedBy) else JS.getp(lastAttackedBy, "move"))))) or (not (JS.getp(lastAttackedBy, "thisTurn")))):
		return false
	var lastMove = JS.getp(lastAttackedBy, "source").lastMove
	if (not JS.seq(JS.getp(lastAttackedBy, "move"), (null if JS.nullish(lastMove) else JS.getp(lastMove, "id")))):
		return false
	if (battle.getCategory(JS.getp(lastAttackedBy, "move")) == "Special"):
		return (2 * JS.getp(lastAttackedBy, "damage"))
	return false

static func _mirrormove_onHit_27(battle, pokemon = null):
	var noMirror = ["metronome", "mimic", "mirrormove", "sketch", "sleeptalk", "transform"]
	var target = JS.getp(pokemon.side.foe.active, 0)
	var lastMove = (null if JS.nullish(target.lastMove) else JS.getp(target.lastMove, "id"))
	if ((((not (JS.truthy(lastMove))) or (JS.includes(noMirror, lastMove)))) or (JS.includes(pokemon.moves, lastMove))):
		return false
	battle.actions.useMove(lastMove, pokemon)

static func _mist_onStart_28(battle, pokemon = null):
	battle.add("-start", pokemon, "Mist")

static func _mist_onTryBoost_29(battle, boost = null, target = null, source = null, effect = null):
	if ((source) and ((not JS.seq(target, source)))):
		var showMsg = false
		var i = null
		for _k1 in JS.keys(boost):
			i = _k1
			if (JS.to_num(JS.getp(boost, i)) < 0):
				JS.del(boost, i)
				showMsg = true
		if ((showMsg) and (not (JS.truthy(JS.getp((effect), "secondaries"))))):
			battle.add("-activate", target, "move: Mist")

static func _moonlight_onHit_30(battle, pokemon = null):
	if battle.field.isWeather(["sunnyday", "desolateland"]):
		battle.heal(pokemon.maxhp)
	elif battle.field.isWeather(["raindance", "primordialsea", "sandstorm", "hail"]):
		battle.heal(JS.div(pokemon.baseMaxhp, 4))
	else:
		battle.heal(JS.div(pokemon.baseMaxhp, 2))

static func _morningsun_onHit_31(battle, pokemon = null):
	if battle.field.isWeather(["sunnyday", "desolateland"]):
		battle.heal(pokemon.maxhp)
	elif battle.field.isWeather(["raindance", "primordialsea", "sandstorm", "hail"]):
		battle.heal(JS.div(pokemon.baseMaxhp, 4))
	else:
		battle.heal(JS.div(pokemon.baseMaxhp, 2))

static func _nightmare_onAfterMoveSelf_32(battle, pokemon = null):
	if JS.seq(pokemon.status, "slp"):
		battle.damage(JS.div(pokemon.baseMaxhp, 4))

static func _outrage_onMoveFail_33(battle, target = null, source = null, move = null):
	source.addVolatile("lockedmove")

static func _petaldance_onMoveFail_34(battle, target = null, source = null, move = null):
	source.addVolatile("lockedmove")

static func _psywave_damageCallback_35(battle, pokemon = null):
	return battle.random(1, (pokemon.level + JS.floor_(JS.div(pokemon.level, 2))))

static func _pursuit_onFoeBeforeSwitchOut_36(battle, pokemon = null):
	var source = JS.getp(battle.effectState, "source")
	battle.debug("Pursuit start")
	if (((((((((not JS.seq(JS.getp(battle.effectState, "targetLoc"), source.getLocOf(pokemon)))) or (not (source.isAdjacent(pokemon))))) or (not (JS.truthy(source.hp))))) or (((JS.truthy(JS.getp(source.volatiles, "encore"))) and ((not JS.seq(JS.getp(JS.getp(source.volatiles, "encore"), "move"), "pursuit"))))))) or (not (battle.queue.cancelMove(source)))):
		return null
	if not (pokemon.pursuitActivated):
		battle.add("-activate", pokemon, "move: Pursuit")
		pokemon.pursuitActivated = true
	if ((source.canMegaEvo) or (source.canUltraBurst)):
		var _it1 = JS.iter(battle.queue.entries())
		var _i2 = 0
		while _i2 < _it1.size():
			var _t3 = _it1[_i2]
			var actionIndex = JS.getp(_t3, 0)
			var action = JS.getp(_t3, 1)
			_i2 += 1
			if ((JS.seq(JS.getp(action, "pokemon"), source)) and ((JS.getp(action, "choice") == "megaEvo"))):
				battle.actions.runMegaEvo(source)
				JS.splice(battle.queue.list, actionIndex, 1, [])
				break
	if (((JS.to_num(source.speed) < JS.to_num(pokemon.speed))) or (((JS.seq(source.speed, pokemon.speed)) and (battle.randomChance(1, 2))))):
		pokemon.removeVolatile("destinybond")
	battle.actions.runMove("pursuit", source, source.getLocOf(pokemon), {"sourceEffect": JS.getp(battle.effectState, "sourceEffect")})

static func _razorwind_onPrepareHit_37(battle, target = null, source = null):
	return (not JS.seq(source.status, "slp"))

static func _reflect_onSideStart_38(battle, side = null):
	battle.add("-sidestart", side, "Reflect")

static func _reflect_onSideEnd_39(battle, side = null):
	battle.add("-sideend", side, "Reflect")

static func _rest_onTry_40(battle, pokemon = null):
	if (JS.to_num(pokemon.hp) < JS.to_num(pokemon.maxhp)):
		return null
	battle.add("-fail", pokemon)
	return JS.NULL

static func _rest_onHit_41(battle, target = null, source = null, move = null):
	if (not JS.seq(target.status, "slp")):
		if not (target.setStatus("slp", source, move)):
			return null
	else:
		battle.add("-status", target, "slp", "[from] move: Rest")
	JS.setp(target.statusState, "time", 3)
	JS.setp(target.statusState, "startTime", 3)
	JS.setp(target.statusState, "source", target)
	battle.heal(target.maxhp)

static func _return_basePowerCallback_42(battle, pokemon = null):
	var _t1 = JS.floor_(JS.div(((pokemon.happiness * 10)), 25))
	return (_t1 if JS.truthy(_t1) else JS.NULL)

static func _roar_onTryHit_43(battle):
	var _it1 = JS.iter(battle.queue)
	var _i2 = 0
	while _i2 < _it1.size():
		var action = _it1[_i2]
		_i2 += 1
		if (((JS.getp(action, "choice") == "move")) or ((JS.getp(action, "choice") == "switch"))):
			return false

static func _sketch_onHit_44(battle):
	battle.add("-nothing")

static func _skullbash_onPrepareHit_45(battle, target = null, source = null):
	return (not JS.seq(source.status, "slp"))

static func _skyattack_onPrepareHit_46(battle, target = null, source = null):
	return (not JS.seq(source.status, "slp"))

static func _sleeptalk_onHit_47(battle, pokemon = null):
	var moves = []
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		var moveid = JS.getp(moveSlot, "id")
		var move = battle.dex.moves.get_(moveid)
		if ((((JS.truthy(moveid)) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "nosleeptalk")))))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "charge"))))):
			moves.append(moveid)
	var randomMove = ""
	if JS.truthy(moves.size()):
		randomMove = battle.sample(moves)
	if not (randomMove):
		return false
	battle.actions.useMove(randomMove, pokemon)

static func _solarbeam_onPrepareHit_48(battle, target = null, source = null):
	return (not JS.seq(source.status, "slp"))

static func _substitute_onTryPrimaryHit_49(battle, target = null, source = null, move = null):
	if JS.getp(move, "stallingMove"):
		battle.add("-fail", source)
		return JS.NULL
	if JS.seq(target, source):
		battle.debug("sub bypass: self hit")
		return null
	if JS.seq(JS.getp(move, "id"), "twineedle"):
		var _f1 = func(p = null):
			return (not JS.getp(p, "kingsrock"))
		JS.setp(move, "secondaries", JS.filter(JS.getp(move, "secondaries"), _f1))
	if JS.truthy(JS.getp(move, "drain")):
		battle.add("-miss", source)
		battle.hint("In Gen 2, draining moves always miss against Substitute.")
		return JS.NULL
	if (JS.getp(move, "category") == "Status"):
		var SubBlocked = ["leechseed", "lockon", "mindreader", "nightmare", "painsplit", "sketch"]
		if JS.seq(JS.getp(move, "id"), "swagger"):
			JS.del(move, "volatileStatus")
		if ((((((JS.truthy(JS.getp(move, "status"))) or (((JS.truthy(JS.getp(move, "boosts"))) and ((not JS.seq(JS.getp(move, "id"), "swagger"))))))) or (JS.seq(JS.getp(move, "volatileStatus"), "confusion")))) or (JS.includes(SubBlocked, JS.getp(move, "id")))):
			battle.add("-activate", target, "Substitute", ("[block] " + JS.getp(move, "name")))
			return JS.NULL
		return null
	var damage = battle.actions.getDamage(source, target, move)
	if not (JS.truthy(damage)):
		return JS.NULL
	if (damage > JS.to_num(JS.getp(JS.getp(target.volatiles, "substitute"), "hp"))):
		damage = JS.getp(JS.getp(target.volatiles, "substitute"), "hp")
	JS.setp(JS.getp(target.volatiles, "substitute"), "hp", JS.to_num(JS.getp(JS.getp(target.volatiles, "substitute"), "hp")) - damage)
	source.lastDamage = damage
	if (JS.to_num(JS.getp(JS.getp(target.volatiles, "substitute"), "hp")) <= 0):
		target.removeVolatile("substitute")
	else:
		battle.add("-activate", target, "Substitute", "[damage]")
	if JS.truthy(JS.getp(move, "recoil")):
		battle.damage(1, source, target, "recoil")
	battle.runEvent("AfterSubDamage", target, source, move, damage)
	return battle.HIT_SUBSTITUTE

static func _swagger_onTryHit_50(battle, target = null, pokemon = null):
	if (((JS.to_num(JS.getp(target.boosts, "atk")) >= 6)) or (JS.seq(target.getStat("atk", false, true), 999))):
		battle.add("-miss", pokemon)
		return JS.NULL

static func _synthesis_onHit_51(battle, pokemon = null):
	if battle.field.isWeather(["sunnyday", "desolateland"]):
		battle.heal(pokemon.maxhp)
	elif battle.field.isWeather(["raindance", "primordialsea", "sandstorm", "hail"]):
		battle.heal(JS.div(pokemon.baseMaxhp, 4))
	else:
		battle.heal(JS.div(pokemon.baseMaxhp, 2))

static func _thief_onHit_52(battle, target = null, source = null):
	if ((JS.truthy(source.item)) or (JS.truthy(JS.getp(source.volatiles, "gem")))):
		return null
	var yourItem = target.takeItem(source)
	if not (yourItem):
		return null
	if not (source.setItem(yourItem)):
		target.item = JS.getp(yourItem, "id")
		return null
	battle.add("-item", source, yourItem, "[from] move: Thief", ("[of] " + JS.string(target)))

static func _thrash_onMoveFail_53(battle, target = null, source = null, move = null):
	source.addVolatile("lockedmove")

static func _triattack_onHit_54(battle, target = null, source = null, move = null):
	JS.setp(move, "statusRoll", battle.sample(["par", "frz", "brn"]))

static func _triattack_onHit_55(battle, target = null, source = null, move = null):
	if JS.getp(move, "statusRoll"):
		target.trySetStatus(JS.getp(move, "statusRoll"), source)

static func _whirlwind_onTryHit_56(battle):
	var _it1 = JS.iter(battle.queue)
	var _i2 = 0
	while _i2 < _it1.size():
		var action = _it1[_i2]
		_i2 += 1
		if (((JS.getp(action, "choice") == "move")) or ((JS.getp(action, "choice") == "switch"))):
			return false

