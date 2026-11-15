class_name PSModGen1Moves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen1/moves.ts.

static var Moves: Dictionary = {
	"acid": {"inherit": true, "secondary": {"chance": 33, "boosts": {"def": -1}}, "target": "normal"},
	"amnesia": {"inherit": true, "boosts": {"spa": 2, "spd": 2}},
	"aurorabeam": {"inherit": true, "secondary": {"chance": 33, "boosts": {"atk": -1}}},
	"bide": {"inherit": true, "accuracy": true, "condition": {"onStart": JSFunction.new(PSModGen1Moves._bide_onStart_1, true), "onBeforeMove": JSFunction.new(PSModGen1Moves._bide_onBeforeMove_2, true), "onSemiLockMove": "bide", "onDisableMove": JSFunction.new(PSModGen1Moves._bide_onDisableMove_3, true)}, "type": "???"},
	"bind": {"inherit": true, "ignoreImmunity": true, "self": {"volatileStatus": "partialtrappinglock"}, "onTryMove": JSFunction.new(PSModGen1Moves._bind_onTryMove_4, true)},
	"bite": {"inherit": true, "category": "Physical", "secondary": {"chance": 10, "volatileStatus": "flinch"}, "type": "Normal"},
	"blizzard": {"inherit": true, "accuracy": 90, "target": "normal"},
	"bubble": {"inherit": true, "secondary": {"chance": 33, "boosts": {"spe": -1}}, "target": "normal"},
	"bubblebeam": {"inherit": true, "secondary": {"chance": 33, "boosts": {"spe": -1}}},
	"clamp": {"inherit": true, "accuracy": 75, "pp": 10, "self": {"volatileStatus": "partialtrappinglock"}, "onTryMove": JSFunction.new(PSModGen1Moves._clamp_onTryMove_5, true)},
	"constrict": {"inherit": true, "secondary": {"chance": 33, "boosts": {"spe": -1}}},
	"conversion": {"inherit": true, "target": "normal", "onHit": JSFunction.new(PSModGen1Moves._conversion_onHit_6, true)},
	"counter": {"inherit": true, "ignoreImmunity": true, "willCrit": false, "basePower": 1, "damageCallback": JSFunction.new(PSModGen1Moves._counter_damageCallback_7, true), "flags": {"contact": 1, "protect": 1, "metronome": 1}},
	"crabhammer": {"inherit": true, "critRatio": 2},
	"dig": {"inherit": true, "basePower": 100, "condition": {}, "onTryMove": JSFunction.new(PSModGen1Moves._dig_onTryMove_8, true)},
	"disable": {"inherit": true, "onTryHit": JSFunction.new(PSModGen1Moves._disable_onTryHit_9, true), "condition": {"inherit": true, "durationCallback": null, "onStart": JSFunction.new(PSModGen1Moves._disable_onStart_10, true), "onBeforeMovePriority": 6, "onBeforeMove": JSFunction.new(PSModGen1Moves._disable_onBeforeMove_11, true), "onDisableMove": JSFunction.new(PSModGen1Moves._disable_onDisableMove_12, true)}},
	"dizzypunch": {"inherit": true, "secondary": null},
	"doubleedge": {"inherit": true, "basePower": 100},
	"dragonrage": {"inherit": true, "basePower": 1},
	"explosion": {"inherit": true, "basePower": 170, "target": "normal"},
	"fireblast": {"inherit": true, "secondary": {"chance": 30, "status": "brn"}},
	"firespin": {"inherit": true, "accuracy": 70, "basePower": 15, "self": {"volatileStatus": "partialtrappinglock"}, "onTryMove": JSFunction.new(PSModGen1Moves._firespin_onTryMove_13, true)},
	"fly": {"inherit": true, "condition": {}, "onTryMove": JSFunction.new(PSModGen1Moves._fly_onTryMove_14, true)},
	"focusenergy": {"inherit": true, "condition": {"inherit": true, "onModifyCritRatio": null}},
	"glare": {"inherit": true, "ignoreImmunity": true},
	"growth": {"inherit": true, "boosts": {"spa": 1, "spd": 1}},
	"gust": {"inherit": true, "type": "Normal"},
	"haze": {"inherit": true, "onHit": JSFunction.new(PSModGen1Moves._haze_onHit_15, true), "target": "self"},
	"highjumpkick": {"inherit": true, "onMoveFail": JSFunction.new(PSModGen1Moves._highjumpkick_onMoveFail_16, true)},
	"jumpkick": {"inherit": true, "onMoveFail": JSFunction.new(PSModGen1Moves._jumpkick_onMoveFail_17, true)},
	"karatechop": {"inherit": true, "critRatio": 2, "type": "Normal"},
	"leechseed": {"inherit": true, "onHit": null, "condition": {"inherit": true, "onAfterMoveSelfPriority": 1, "onAfterMoveSelf": JSFunction.new(PSModGen1Moves._leechseed_onAfterMoveSelf_18, true)}},
	"lightscreen": {"inherit": true, "volatileStatus": "lightscreen", "sideCondition": null, "onTryHit": JSFunction.new(PSModGen1Moves._lightscreen_onTryHit_19, true), "condition": {"onStart": JSFunction.new(PSModGen1Moves._lightscreen_onStart_20, true)}, "target": "self"},
	"metronome": {"inherit": true, "onHit": JSFunction.new(PSModGen1Moves._metronome_onHit_21, true)},
	"mimic": {"inherit": true, "flags": {"protect": 1, "bypasssub": 1, "metronome": 1}, "onHit": JSFunction.new(PSModGen1Moves._mimic_onHit_22, true)},
	"minimize": {"inherit": true, "condition": {"inherit": true, "onSourceModifyDamage": null}},
	"mirrormove": {"inherit": true, "onHit": JSFunction.new(PSModGen1Moves._mirrormove_onHit_23, true)},
	"mist": {"inherit": true, "condition": {"inherit": true, "onTryBoost": JSFunction.new(PSModGen1Moves._mist_onTryBoost_24, true)}},
	"nightshade": {"inherit": true, "ignoreImmunity": true, "basePower": 1},
	"petaldance": {"inherit": true, "onMoveFail": null},
	"poisonsting": {"inherit": true, "secondary": {"chance": 20, "status": "psn"}},
	"psychic": {"inherit": true, "secondary": {"chance": 33, "boosts": {"spa": -1, "spd": -1}}},
	"psywave": {"inherit": true, "basePower": 1, "damageCallback": JSFunction.new(PSModGen1Moves._psywave_damageCallback_25, true)},
	"rage": {"inherit": true, "self": {"volatileStatus": "rage"}, "condition": {"onStart": JSFunction.new(PSModGen1Moves._rage_onStart_26, true), "onLockMove": "rage", "onHit": JSFunction.new(PSModGen1Moves._rage_onHit_27, true)}},
	"razorleaf": {"inherit": true, "critRatio": 2, "target": "normal"},
	"razorwind": {"inherit": true, "critRatio": 1, "target": "normal", "onTryMove": JSFunction.new(PSModGen1Moves._razorwind_onTryMove_28, true)},
	"recover": {"inherit": true, "heal": null, "onHit": JSFunction.new(PSModGen1Moves._recover_onHit_29, true)},
	"reflect": {"inherit": true, "volatileStatus": "reflect", "sideCondition": null, "onTryHit": JSFunction.new(PSModGen1Moves._reflect_onTryHit_30, true), "condition": {"onStart": JSFunction.new(PSModGen1Moves._reflect_onStart_31, true)}, "target": "self"},
	"rest": {"inherit": true, "onTry": null, "onHit": JSFunction.new(PSModGen1Moves._rest_onHit_32, true)},
	"roar": {"inherit": true, "forceSwitch": false, "onTryHit": null, "priority": 0},
	"rockslide": {"inherit": true, "secondary": null, "target": "normal"},
	"rockthrow": {"inherit": true, "accuracy": 65},
	"sandattack": {"inherit": true, "ignoreImmunity": true, "type": "Normal"},
	"seismictoss": {"inherit": true, "ignoreImmunity": true, "basePower": 1},
	"selfdestruct": {"inherit": true, "basePower": 130, "target": "normal"},
	"skullbash": {"inherit": true, "onTryMove": JSFunction.new(PSModGen1Moves._skullbash_onTryMove_33, true)},
	"skyattack": {"inherit": true, "onTryMove": JSFunction.new(PSModGen1Moves._skyattack_onTryMove_34, true)},
	"slash": {"inherit": true, "critRatio": 2},
	"sludge": {"inherit": true, "secondary": {"chance": 40, "status": "psn"}},
	"solarbeam": {"inherit": true, "onTryMove": JSFunction.new(PSModGen1Moves._solarbeam_onTryMove_35, true)},
	"sonicboom": {"inherit": true, "ignoreImmunity": true, "basePower": 1},
	"softboiled": {"inherit": true, "heal": null, "onHit": JSFunction.new(PSModGen1Moves._softboiled_onHit_36, true)},
	"struggle": {"inherit": true, "pp": 10, "recoil": [1, 2], "onModifyMove": null},
	"substitute": {"inherit": true, "onTryHit": JSFunction.new(PSModGen1Moves._substitute_onTryHit_37, true), "onHit": JSFunction.new(PSModGen1Moves._substitute_onHit_38, true), "condition": {"inherit": true, "onStart": JSFunction.new(PSModGen1Moves._substitute_onStart_39, true), "onTryPrimaryHit": null, "onTryHitPriority": -1, "onTryHit": JSFunction.new(PSModGen1Moves._substitute_onTryHit_40, true)}},
	"superfang": {"inherit": true, "ignoreImmunity": true, "basePower": 1},
	"thrash": {"inherit": true, "onMoveFail": null},
	"thunder": {"inherit": true, "secondary": {"chance": 10, "status": "par"}},
	"triattack": {"inherit": true, "onHit": null, "secondary": null},
	"whirlwind": {"inherit": true, "accuracy": 85, "forceSwitch": false, "onTryHit": null, "priority": 0},
	"wingattack": {"inherit": true, "basePower": 35},
	"wrap": {"inherit": true, "accuracy": 85, "ignoreImmunity": true, "self": {"volatileStatus": "partialtrappinglock"}, "onTryMove": JSFunction.new(PSModGen1Moves._wrap_onTryMove_41, true)},
}

static func _bide_onStart_1(battle, pokemon = null):
	JS.setp(battle.effectState, "damage", 0)
	JS.setp(battle.effectState, "time", battle.random(2, 4))
	battle.add("-start", pokemon, "Bide")

static func _bide_onBeforeMove_2(battle, pokemon = null, t = null, move = null):
	var currentMove = battle.dex.getActiveMove("bide")
	JS.setp(battle.effectState, "damage", JS.add(JS.getp(battle.effectState, "damage"), battle.lastDamage))
	JS.setp(battle.effectState, "time", JS.to_num(JS.getp(battle.effectState, "time")) - 1)
	if not (JS.truthy(JS.getp(battle.effectState, "time"))):
		battle.add("-end", pokemon, currentMove)
		if not (JS.truthy(JS.getp(battle.effectState, "damage"))):
			battle.debug("Bide failed because no damage was stored")
			battle.add("-fail", pokemon)
			pokemon.removeVolatile("bide")
			return false
		var target = battle.getRandomTarget(pokemon, "Pound")
		battle.actions.moveHit(target, pokemon, currentMove, {"damage": (JS.to_num(JS.getp(battle.effectState, "damage")) * 2)})
		pokemon.removeVolatile("bide")
		return false
	battle.add("-activate", pokemon, "Bide")
	return false

static func _bide_onDisableMove_3(battle, target = null):
	target.maybeLocked = false

static func _bind_onTryMove_4(battle, source = null, target = null):
	if JS.truthy(JS.getp(target.volatiles, "mustrecharge")):
		target.removeVolatile("mustrecharge")
		battle.hint("In Gen 1, partial trapping moves negate the recharge turn of Hyper Beam, even if they miss.", true)

static func _clamp_onTryMove_5(battle, source = null, target = null):
	if JS.truthy(JS.getp(target.volatiles, "mustrecharge")):
		target.removeVolatile("mustrecharge")
		battle.hint("In Gen 1, partial trapping moves negate the recharge turn of Hyper Beam, even if they miss.", true)

static func _conversion_onHit_6(battle, target = null, source = null):
	source.setType(target.getTypes(true))
	battle.add("-start", source, "typechange", JS.join(source.types, "/"), "[from] move: Conversion", ("[of] " + JS.string(target)))

static func _counter_damageCallback_7(battle, pokemon = null, target = null):
	var _f1 = func(move = null):
		if JS.nullish(move):
			move = {"basePower": 0, "type": "Normal"}
		return ((JS.includes(["Normal", "Fighting"], JS.getp(move, "type"))) and ((JS.to_num(JS.getp(move, "basePower")) > 0)))
	var isCounterable = _f1
	var isLastEnemySelectedMoveCounterable = (not JS.seq(target.side.lastEnemySelectedMove, "counter"))
	var isLastEnemyMoveCounterable = JS.invoke(isCounterable, [target.side.lastEnemyMove])
	var isLastSelectedMoveCounterable = (not JS.seq(target.side.lastSelectedMove, "counter"))
	var isLastMoveCounterable = JS.invoke(isCounterable, [target.side.lastMove])
	var isLastDamageNonZero = (JS.to_num(battle.lastDamage) > 0)
	var willCounterSucceed = ((((isLastEnemySelectedMoveCounterable) and (isLastEnemyMoveCounterable))) and (isLastDamageNonZero))
	if not (willCounterSucceed):
		if isLastDamageNonZero:
			if ((not (isLastEnemySelectedMoveCounterable)) and (isLastSelectedMoveCounterable)):
				if isLastEnemyMoveCounterable:
					battle.hint("Desync Clause Mod activated!")
					battle.hint((("In Gen 1, if Counter is used against a target that switched in and spent the turn sleeping, " + "from the Counter user's perspective, ") + "it will fail if the move in the target's first slot is also Counter."))
			elif ((not (isLastEnemyMoveCounterable)) and (isLastMoveCounterable)):
				battle.hint("Desync Clause Mod activated!", false, target.side)
				battle.hint(("In Gen 1, from the Counter user's perspective, " + "Counter uses the last announced move by the target's team to determine if it will succeed."), false, target.side)
		battle.add("-fail", pokemon)
		return false
	if not (isLastSelectedMoveCounterable):
		pass
	elif not (isLastMoveCounterable):
		battle.hint("Desync Clause Mod activated!", false, target.side)
		battle.hint(("In Gen 1, from the Counter user's perspective, " + "Counter uses the last announced move by the target's team to determine if it will succeed."), false, target.side)
	return (2 * battle.lastDamage)

static func _dig_onTryMove_8(battle, attacker = null, defender = null, move = null):
	if attacker.removeVolatile("twoturnmove"):
		attacker.removeVolatile("invulnerability")
		return null
	battle.add("-prepare", attacker, JS.getp(move, "name"))
	attacker.addVolatile("twoturnmove", defender)
	attacker.addVolatile("invulnerability", defender)
	return JS.NULL

static func _disable_onTryHit_9(battle, target = null):
	var _f1 = func(ms = null):
		return (JS.to_num(JS.getp(ms, "pp")) > 0)
	return JS.some(target.moveSlots, _f1)

static func _disable_onStart_10(battle, pokemon = null):
	var _f2 = func(_p1 = null):
		var i = JS.getp(_p1, 0)
		var ms = JS.getp(_p1, 1)
		return (JS.to_num(JS.getp(ms, "pp")) > 0)
	var _t3 = battle.sample(JS.filter(JS.array_from(JS.entries_of(pokemon.moveSlots)), _f2))
	var slotIndex = JS.getp(_t3, 0)
	var moveSlot = JS.getp(_t3, 1)
	battle.debug(("Disable: disabling move " + JS.getp(moveSlot, "move") + " in slot " + JS.string(slotIndex)))
	battle.add("-start", pokemon, "Disable", JS.getp(moveSlot, "move"))
	JS.setp(battle.effectState, "move", JS.getp(moveSlot, "id"))
	JS.setp(battle.effectState, "slotIndex", slotIndex)
	JS.setp(battle.effectState, "time", battle.random(1, 9))

static func _disable_onBeforeMove_11(battle, pokemon = null, target = null, move = null):
	JS.setp(JS.getp(pokemon.volatiles, "disable"), "time", JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "disable"), "time")) - 1)
	if not (JS.truthy(JS.getp(JS.getp(pokemon.volatiles, "disable"), "time"))):
		pokemon.removeVolatile("disable")
		return null
	if JS.truthy(JS.getp(pokemon.volatiles, "bide")):
		move = battle.dex.getActiveMove("bide")
	if JS.seq(JS.getp(move, "id"), JS.getp(battle.effectState, "move")):
		battle.add("cant", pokemon, "Disable", move)
		pokemon.removeVolatile("twoturnmove")
		return false

static func _disable_onDisableMove_12(battle, pokemon = null):
	if (pokemon.moveSlots.size() > JS.to_num(JS.getp(battle.effectState, "slotIndex"))):
		JS.setp(JS.getp(pokemon.moveSlots, JS.getp(battle.effectState, "slotIndex")), "disabled", true)
		JS.setp(JS.getp(pokemon.moveSlots, JS.getp(battle.effectState, "slotIndex")), "disabledSource", JS.getp(battle.effect, "name"))

static func _firespin_onTryMove_13(battle, source = null, target = null):
	if JS.truthy(JS.getp(target.volatiles, "mustrecharge")):
		target.removeVolatile("mustrecharge")
		battle.hint("In Gen 1, partial trapping moves negate the recharge turn of Hyper Beam, even if they miss.", true)

static func _fly_onTryMove_14(battle, attacker = null, defender = null, move = null):
	if attacker.removeVolatile("twoturnmove"):
		attacker.removeVolatile("invulnerability")
		return null
	battle.add("-prepare", attacker, JS.getp(move, "name"))
	attacker.addVolatile("twoturnmove", defender)
	attacker.addVolatile("invulnerability", defender)
	return JS.NULL

static func _haze_onHit_15(battle, target = null, source = null):
	battle.add("-activate", target, "move: Haze")
	battle.add("-clearallboost", "[silent]")
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		pokemon.clearBoosts()
		if (not JS.seq(pokemon, source)):
			if JS.includes(["frz", "slp"], pokemon.status):
				pokemon.side.lastSelectedMove = "cannotmove"
				pokemon.side.lastEnemySelectedMove = "cannotmove"
				if JS.truthy(battle.queue.willMove(pokemon)):
					battle.queue.changeAction(pokemon, {"choice": "move", "pokemon": pokemon, "moveid": "cannotmove"})
			pokemon.cureStatus(true)
		if JS.seq(pokemon.status, "tox"):
			pokemon.setStatus("psn", JS.NULL, JS.NULL, true)
		pokemon.updateSpeed()
		var silentHack = "|[silent]"
		var silentHackVolatiles = ["disable", "confusion"]
		var hazeVolatiles = {"disable": "", "confusion": "", "mist": "Mist", "focusenergy": "move: Focus Energy", "leechseed": "move: Leech Seed", "lightscreen": "Light Screen", "reflect": "Reflect", "residualdmg": "Toxic counter"}
		for _k3 in JS.keys(hazeVolatiles):
			var v = _k3
			if not (pokemon.removeVolatile(v)):
				continue
			if JS.includes(silentHackVolatiles, v):
				JS.setp(battle.log, (battle.log.size() - 1), JS.getp(battle.log, (battle.log.size() - 1)) + silentHack)
			else:
				battle.add("-end", pokemon, JS.getp(hazeVolatiles, v), "[silent]")

static func _highjumpkick_onMoveFail_16(battle, target = null, source = null, move = null):
	battle.directDamage(1, source, target)

static func _jumpkick_onMoveFail_17(battle, target = null, source = null, move = null):
	battle.directDamage(1, source, target)

static func _leechseed_onAfterMoveSelf_18(battle, pokemon = null):
	var leecher = battle.getAtSlot(JS.getp(JS.getp(pokemon.volatiles, "leechseed"), "sourceSlot"))
	if ((((not (leecher)) or (leecher.fainted))) or ((JS.to_num(leecher.hp) <= 0))):
		battle.debug("Nothing to leech into")
		return null
	var toxicCounter = 1
	var residualdmg = JS.getp(pokemon.volatiles, "residualdmg")
	if JS.truthy(residualdmg):
		JS.setp(residualdmg, "counter", JS.to_num(JS.getp(residualdmg, "counter")) + 1)
		toxicCounter = JS.getp(residualdmg, "counter")
	var toLeech = (JS.call_fn(battle.clampIntRange, battle, [JS.floor_(JS.div(pokemon.baseMaxhp, 16)), 1]) * toxicCounter)
	var damage = battle.damage(toLeech, pokemon, leecher)
	if JS.truthy(residualdmg):
		battle.hint("In Gen 1, Leech Seed's damage is affected by Toxic's counter.", true)
	if ((not (JS.truthy(damage))) or ((toLeech > damage))):
		battle.hint("In Gen 1, Leech Seed recovery is not limited by the remaining HP of the seeded Pokemon.", true)
	battle.heal(toLeech, leecher, pokemon)

static func _lightscreen_onTryHit_19(battle, pokemon = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "lightscreen")):
		return false

static func _lightscreen_onStart_20(battle, pokemon = null):
	battle.add("-start", pokemon, "Light Screen")

static func _metronome_onHit_21(battle, pokemon = null):
	var _f2 = func(move = null):
		var _t1 = (((not (JS.getp(move, "isNonstandard"))) or ((JS.getp(move, "isNonstandard") == "Unobtainable"))))
		return ((JS.getp(JS.getp(move, "flags"), "metronome") if (_t1) else _t1))
	var moves = JS.filter(battle.dex.moves.all(), _f2)
	var randomMove = ""
	if JS.truthy(moves.size()):
		var _f3 = func(a = null, b = null):
			return (JS.getp(a, "num") - JS.getp(b, "num"))
		JS.sort(moves, _f3)
		randomMove = JS.getp(battle.sample(moves), "id")
	if not (randomMove):
		return false
	pokemon.side.lastSelectedMove = JS.call_fn(battle.toID, battle, [randomMove])
	pokemon.side.lastEnemySelectedMove = pokemon.side.lastSelectedMove
	battle.actions.useMove(randomMove, pokemon)

static func _mimic_onHit_22(battle, target = null, source = null):
	var moveslot = source.side.lastSelectedMoveSlot
	var moves = target.moves
	var moveid = battle.sample(moves)
	if not (moveid):
		return false
	var move = battle.dex.moves.get_(moveid)
	JS.setp(source.moveSlots, moveslot, {"move": JS.getp(move, "name"), "id": JS.getp(move, "id"), "pp": JS.getp(JS.getp(source.moveSlots, moveslot), "pp"), "maxpp": battle.calculatePP(move, (JS.getp(source.ppUps, moveslot) if JS.truthy(JS.getp(source.ppUps, moveslot)) else 0)), "target": JS.getp(move, "target"), "disabled": false, "used": false, "virtual": true})
	battle.add("-start", source, "Mimic", JS.getp(move, "name"))

static func _mirrormove_onHit_23(battle, pokemon = null):
	var foe = JS.getp(pokemon.side.foe.active, 0)
	if ((not (JS.truthy((null if JS.nullish(foe) else foe.lastMove)))) or (JS.seq(JS.getp(foe.lastMove, "id"), "mirrormove"))):
		return false
	pokemon.side.lastSelectedMove = JS.getp(foe.lastMove, "id")
	pokemon.side.lastEnemySelectedMove = pokemon.side.lastSelectedMove
	battle.actions.useMove(JS.getp(foe.lastMove, "id"), pokemon)

static func _mist_onTryBoost_24(battle, boost = null, target = null, source = null, effect = null):
	if (((JS.getp(effect, "effectType") == "Move")) and ((not (JS.getp(effect, "category") == "Status")))):
		return null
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

static func _psywave_damageCallback_25(battle, pokemon = null):
	if (JS.to_num((JS.bit_and(((pokemon.level + (JS.rshift(pokemon.level, 1)))), 255))) < 2):
		battle.hint("In Gen 1, if a Pokémon at level 0, 1 or 171 uses Psywave, the game softlocks.")
		return false
	var psywaveDamage = battle.random(1, JS.call_fn(battle.trunc, battle, [(1.5 * pokemon.level)]))
	return psywaveDamage

static func _rage_onStart_26(battle, target = null, source = null, effect = null):
	JS.setp(battle.effectState, "move", "rage")
	JS.setp(battle.effectState, "accuracy", 255)

static func _rage_onHit_27(battle, target = null, source = null, move = null):
	if (((JS.to_num(JS.getp(target.boosts, "atk")) < 6)) and ((((not (JS.getp(move, "category") == "Status"))) and (not (JS.getp(move, "selfdestruct")))))):
		battle.boost({"atk": 1})

static func _razorwind_onTryMove_28(battle, attacker = null, defender = null, move = null):
	if attacker.removeVolatile("twoturnmove"):
		attacker.removeVolatile("invulnerability")
		return null
	battle.add("-prepare", attacker, JS.getp(move, "name"))
	attacker.addVolatile("twoturnmove", defender)
	return JS.NULL

static func _recover_onHit_29(battle, target = null):
	if JS.seq(target.hp, target.maxhp):
		return false
	if ((JS.seq(target.hp, target.maxhp)) or (((((JS.seq(target.hp, ((target.maxhp - 255)))) or (JS.seq(target.hp, ((target.maxhp - 511)))))) and ((not JS.seq(JS.mod(target.hp, 256), 0)))))):
		battle.hint(("In Gen 1, recovery moves fail if (user's maximum HP - user's current HP + 1) is divisible by 256, " + "unless the current hp is also divisible by 256."))
		return false
	battle.heal(JS.floor_(JS.div(target.maxhp, 2)), target, target)

static func _reflect_onTryHit_30(battle, pokemon = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "reflect")):
		return false

static func _reflect_onStart_31(battle, pokemon = null):
	battle.add("-start", pokemon, "Reflect")

static func _rest_onHit_32(battle, target = null, source = null, move = null):
	if JS.seq(target.hp, target.maxhp):
		return false
	if ((JS.seq(target.hp, target.maxhp)) or (((((JS.seq(target.hp, ((target.maxhp - 255)))) or (JS.seq(target.hp, ((target.maxhp - 511)))))) and ((not JS.seq(JS.mod(target.hp, 256), 0)))))):
		battle.hint(("In Gen 1, recovery moves fail if (user's maximum HP - user's current HP + 1) is divisible by 256, " + "unless the current hp is also divisible by 256."))
		return false
	if not (target.setStatus("slp", source, move)):
		return false
	JS.setp(target.statusState, "time", 2)
	JS.setp(target.statusState, "startTime", 2)
	battle.heal(target.maxhp)

static func _skullbash_onTryMove_33(battle, attacker = null, defender = null, move = null):
	if attacker.removeVolatile("twoturnmove"):
		attacker.removeVolatile("invulnerability")
		return null
	battle.add("-prepare", attacker, JS.getp(move, "name"))
	attacker.addVolatile("twoturnmove", defender)
	return JS.NULL

static func _skyattack_onTryMove_34(battle, attacker = null, defender = null, move = null):
	if attacker.removeVolatile("twoturnmove"):
		attacker.removeVolatile("invulnerability")
		return null
	battle.add("-prepare", attacker, JS.getp(move, "name"))
	attacker.addVolatile("twoturnmove", defender)
	return JS.NULL

static func _solarbeam_onTryMove_35(battle, attacker = null, defender = null, move = null):
	if attacker.removeVolatile("twoturnmove"):
		attacker.removeVolatile("invulnerability")
		return null
	battle.add("-prepare", attacker, JS.getp(move, "name"))
	attacker.addVolatile("twoturnmove", defender)
	return JS.NULL

static func _softboiled_onHit_36(battle, target = null):
	if JS.seq(target.hp, target.maxhp):
		return false
	if ((JS.seq(target.hp, target.maxhp)) or (((((JS.seq(target.hp, ((target.maxhp - 255)))) or (JS.seq(target.hp, ((target.maxhp - 511)))))) and ((not JS.seq(JS.mod(target.hp, 256), 0)))))):
		battle.hint(("In Gen 1, recovery moves fail if (user's maximum HP - user's current HP + 1) is divisible by 256, " + "unless the current hp is also divisible by 256."))
		return false
	battle.heal(JS.floor_(JS.div(target.maxhp, 2)), target, target)

static func _substitute_onTryHit_37(battle, target = null):
	if JS.truthy(JS.getp(target.volatiles, "substitute")):
		battle.add("-fail", target, "move: Substitute")
		return JS.NULL
	if (JS.to_num(target.hp) < JS.div(target.maxhp, 4)):
		battle.add("-fail", target, "move: Substitute", "[weak]")
		return JS.NULL

static func _substitute_onHit_38(battle, target = null):
	if (JS.to_num(target.maxhp) > 3):
		battle.directDamage(JS.div(target.maxhp, 4), target, target)

static func _substitute_onStart_39(battle, target = null):
	battle.add("-start", target, "Substitute")
	JS.setp(battle.effectState, "hp", (JS.floor_(JS.div(target.maxhp, 4)) + 1))
	if JS.truthy(JS.getp(target.volatiles, "partiallytrapped")):
		battle.add("-end", target, JS.getp(JS.getp(target.volatiles, "partiallytrapped"), "sourceEffect"), "[partiallytrapped]", "[silent]")
		JS.del(target.volatiles, "partiallytrapped")

static func _substitute_onTryHit_40(battle, target = null, source = null, move = null):
	if (JS.getp(move, "category") == "Status"):
		var SubBlocked = ["lockon", "meanlook", "mindreader", "nightmare"]
		if ((((((((JS.seq(JS.getp(move, "status"), "psn")) or (JS.seq(JS.getp(move, "status"), "tox")))) or (((JS.truthy(JS.getp(move, "boosts"))) and ((not JS.seq(target, source))))))) or (JS.seq(JS.getp(move, "volatileStatus"), "confusion")))) or (JS.includes(SubBlocked, JS.getp(move, "id")))):
			return false
		return null
	if ((JS.getp(move, "volatileStatus")) and (JS.seq(target, source))):
		return null
	var uncappedDamage = (battle.lastDamage if (JS.to_num(JS.getp(move, "hit")) > 1) else battle.actions.getDamage(source, target, move))
	if JS.seq(JS.getp(move, "id"), "bide"):
		uncappedDamage = (JS.to_num(JS.getp(JS.getp(source.volatiles, "bide"), "damage")) * 2)
	if ((not (JS.truthy(uncappedDamage))) and ((not JS.seq(uncappedDamage, 0)))):
		return JS.NULL
	battle.lastDamage = uncappedDamage
	JS.setp(JS.getp(target.volatiles, "substitute"), "hp", JS.to_num(JS.getp(JS.getp(target.volatiles, "substitute"), "hp")) - JS.to_num((JS.getp(JS.getp(target.volatiles, "substitute"), "hp") if (uncappedDamage > JS.to_num(JS.getp(JS.getp(target.volatiles, "substitute"), "hp"))) else uncappedDamage)))
	if (JS.to_num(JS.getp(JS.getp(target.volatiles, "substitute"), "hp")) <= 0):
		target.removeVolatile("substitute")
		target.subFainted = true
	else:
		battle.add("-activate", target, "Substitute", "[damage]")
	if JS.truthy(JS.getp(target.volatiles, "substitute")):
		if JS.truthy(uncappedDamage):
			battle.actions.applyRecoilDamage(uncappedDamage, move, source)
		if JS.truthy(JS.getp(move, "drain")):
			var amount = JS.call_fn(battle.clampIntRange, battle, [JS.floor_(JS.div((uncappedDamage * JS.to_num(JS.getp(JS.getp(move, "drain"), 0))), JS.getp(JS.getp(move, "drain"), 1))), 1])
			battle.lastDamage = amount
			battle.heal(amount, source, target, "drain")
		if JS.seq((null if JS.nullish(JS.getp(move, "secondary")) else JS.getp(JS.getp(move, "secondary"), "volatileStatus")), "confusion"):
			var secondary = JS.getp(move, "secondary")
			if (((JS.getp(secondary, "chance") == null)) or (battle.randomChance((JS.ceil_(JS.div((JS.getp(secondary, "chance") * 256), 100)) - 1), 256))):
				target.addVolatile(JS.getp(JS.getp(move, "secondary"), "volatileStatus"), source, move)
				battle.hint(("In Gen 1, moves that inflict confusion as a secondary effect can confuse targets with a Substitute, " + "as long as the move does not break the Substitute."))
	battle.runEvent("AfterSubDamage", target, source, move, uncappedDamage)
	var lastAttackedBy = target.getLastAttackedBy()
	if not (JS.truthy(lastAttackedBy)):
		target.attackedBy.append({"source": source, "move": JS.getp(move, "id"), "damage": uncappedDamage, "slot": source.getSlot(), "thisTurn": true})
	else:
		JS.setp(lastAttackedBy, "move", JS.getp(move, "id"))
		JS.setp(lastAttackedBy, "damage", uncappedDamage)
	return 0

static func _wrap_onTryMove_41(battle, source = null, target = null):
	if JS.truthy(JS.getp(target.volatiles, "mustrecharge")):
		target.removeVolatile("mustrecharge")
		battle.hint("In Gen 1, partial trapping moves negate the recharge turn of Hyper Beam, even if they miss.", true)

