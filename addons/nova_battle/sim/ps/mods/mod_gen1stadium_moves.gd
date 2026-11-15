class_name PSModGen1stadiumMoves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen1stadium/moves.ts.

static var Moves: Dictionary = {
	"bide": {"inherit": true, "priority": 0, "accuracy": true, "condition": {"durationCallback": JSFunction.new(PSModGen1stadiumMoves._bide_durationCallback_1, true), "onStart": JSFunction.new(PSModGen1stadiumMoves._bide_onStart_2, true), "onHit": JSFunction.new(PSModGen1stadiumMoves._bide_onHit_3, true), "onDamage": JSFunction.new(PSModGen1stadiumMoves._bide_onDamage_4, true), "onAfterSetStatus": JSFunction.new(PSModGen1stadiumMoves._bide_onAfterSetStatus_5, true), "onBeforeMove": JSFunction.new(PSModGen1stadiumMoves._bide_onBeforeMove_6, true), "onDisableMove": JSFunction.new(PSModGen1stadiumMoves._bide_onDisableMove_7, true)}, "type": "???"},
	"bind": {"inherit": true},
	"clamp": {"inherit": true},
	"counter": {"inherit": true, "ignoreImmunity": true, "willCrit": false, "basePower": 1, "damageCallback": JSFunction.new(PSModGen1stadiumMoves._counter_damageCallback_8, true)},
	"firespin": {"inherit": true},
	"haze": {"inherit": true, "onHit": JSFunction.new(PSModGen1stadiumMoves._haze_onHit_9, true)},
	"hyperbeam": {"inherit": true, "onMoveFail": JSFunction.new(PSModGen1stadiumMoves._hyperbeam_onMoveFail_10, true)},
	"psywave": {"inherit": true, "basePower": 1, "damageCallback": JSFunction.new(PSModGen1stadiumMoves._psywave_damageCallback_11, true)},
	"rage": {"inherit": true, "self": {"volatileStatus": "rage"}, "condition": {"inherit": true, "onStart": JSFunction.new(PSModGen1stadiumMoves._rage_onStart_12, true), "onHit": JSFunction.new(PSModGen1stadiumMoves._rage_onHit_13, true)}},
	"recover": {"inherit": true, "onHit": JSFunction.new(PSModGen1stadiumMoves._recover_onHit_14, true)},
	"rest": {"inherit": true, "onHit": JSFunction.new(PSModGen1stadiumMoves._rest_onHit_15, true)},
	"softboiled": {"inherit": true, "onHit": JSFunction.new(PSModGen1stadiumMoves._softboiled_onHit_16, true)},
	"substitute": {"inherit": true, "onTryHit": JSFunction.new(PSModGen1stadiumMoves._substitute_onTryHit_17, true), "condition": {"inherit": true, "onTryHit": JSFunction.new(PSModGen1stadiumMoves._substitute_onTryHit_18, true)}, "target": "self", "type": "Normal"},
	"struggle": {"inherit": true, "ignoreImmunity": {"Normal": true}},
	"wrap": {"inherit": true},
}

static func _bide_durationCallback_1(battle, target = null, source = null, effect = null):
	return battle.random(3, 5)

static func _bide_onStart_2(battle, pokemon = null):
	JS.setp(battle.effectState, "totalDamage", 0)
	JS.setp(battle.effectState, "lastDamage", 0)
	battle.add("-start", pokemon, "Bide")

static func _bide_onHit_3(battle, target = null, source = null, move = null):
	if ((((((source) and ((not JS.seq(source, target))))) and ((not (JS.getp(move, "category") == "Physical"))))) and ((not (JS.getp(move, "category") == "Special")))):
		var damage = JS.getp(battle.effectState, "totalDamage")
		JS.setp(battle.effectState, "totalDamage", JS.add(JS.getp(battle.effectState, "totalDamage"), damage))
		JS.setp(battle.effectState, "lastDamage", damage)
		JS.setp(battle.effectState, "sourceSlot", source.getSlot())

static func _bide_onDamage_4(battle, damage = null, target = null, source = null, move = null):
	if ((not (source)) or (source.isAlly(target))):
		return null
	if (not ((null if JS.nullish(move) else JS.getp(move, "effectType")) == "Move")):
		return null
	if ((not (JS.truthy(damage))) and ((JS.to_num(JS.getp(battle.effectState, "lastDamage")) > 0))):
		damage = JS.getp(battle.effectState, "totalDamage")
	JS.setp(battle.effectState, "totalDamage", JS.add(JS.getp(battle.effectState, "totalDamage"), damage))
	JS.setp(battle.effectState, "lastDamage", damage)
	JS.setp(battle.effectState, "sourceSlot", source.getSlot())

static func _bide_onAfterSetStatus_5(battle, status = null, pokemon = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "flinch")):
		JS.setp(battle.effectState, "duration", JS.to_num(JS.getp(battle.effectState, "duration")) + 1)
	elif JS.truthy(JS.getp(pokemon.volatiles, "partiallytrapped")):
		JS.setp(battle.effectState, "duration", JS.to_num(JS.getp(battle.effectState, "duration")) + 1)
	else:
		var _sw1 = JS.getp(status, "id")
		if JS.seq(_sw1, "slp") or JS.seq(_sw1, "frz"):
			JS.setp(battle.effectState, "duration", JS.to_num(JS.getp(battle.effectState, "duration")) + 1)

static func _bide_onBeforeMove_6(battle, pokemon = null, t = null, move = null):
	if JS.seq(JS.getp(battle.effectState, "duration"), 1):
		battle.add("-end", pokemon, "Bide")
		if not (JS.truthy(JS.getp(battle.effectState, "totalDamage"))):
			battle.debug("Bide failed because no damage was taken")
			battle.add("-fail", pokemon)
			return false
		var target = battle.getAtSlot(JS.getp(battle.effectState, "sourceSlot"))
		if JS.truthy(target.isSemiInvulnerable()):
			battle.add("-message", (("The foe " + target.name) + " can't be hit while flying!"))
			pokemon.removeVolatile("bide")
			return false
		battle.actions.moveHit(target, pokemon, move, {"damage": (JS.to_num(JS.getp(battle.effectState, "totalDamage")) * 2)})
		pokemon.removeVolatile("bide")
		return false
	battle.add("-activate", pokemon, "Bide")
	return false

static func _bide_onDisableMove_7(battle, pokemon = null):
	if not (pokemon.hasMove("bide")):
		return null
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		if (not JS.seq(JS.getp(moveSlot, "id"), "bide")):
			pokemon.disableMove(JS.getp(moveSlot, "id"))

static func _counter_damageCallback_8(battle, pokemon = null, target = null):
	var _t1 = ((JS.seq((null if JS.nullish(target.side.lastMove) else JS.getp(target.side.lastMove, "id")), target.side.lastSelectedMove)) and (not (JS.truthy(battle.queue.willMove(target)))))
	var lastMoveThisTurn = (battle.dex.moves.get_(JS.getp(target.side.lastMove, "id")) if (_t1) else _t1)
	if not (JS.truthy(lastMoveThisTurn)):
		battle.debug("Stadium 1 Counter: last move was not this turn")
		battle.add("-fail", pokemon)
		return false
	var lastMoveThisTurnIsCounterable = ((((((JS.truthy(lastMoveThisTurn)) and ((JS.to_num(JS.getp(lastMoveThisTurn, "basePower")) > 0)))) and (JS.includes(["Normal", "Fighting"], JS.getp(lastMoveThisTurn, "type"))))) and ((not JS.seq(JS.getp(lastMoveThisTurn, "id"), "counter"))))
	if not (lastMoveThisTurnIsCounterable):
		battle.debug(("Stadium 1 Counter: last move " + JS.getp(lastMoveThisTurn, "name") + " was not Counterable"))
		battle.add("-fail", pokemon)
		return false
	if (JS.to_num(battle.lastDamage) <= 0):
		battle.debug("Stadium 1 Counter: no previous damage exists")
		battle.add("-fail", pokemon)
		return false
	return (2 * battle.lastDamage)

static func _haze_onHit_9(battle, target = null, source = null):
	battle.add("-activate", target, "move: Haze")
	battle.add("-clearallboost", "[silent]")
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		pokemon.clearBoosts()
		pokemon.cureStatus(true)
		var _it3 = JS.keys(pokemon.volatiles)
		var _i4 = 0
		while _i4 < _it3.size():
			var id = _it3[_i4]
			_i4 += 1
			pokemon.removeVolatile(id)
			battle.add("-end", pokemon, id, "[silent]")
		JS.call_fn(pokemon.recalculateStats, pokemon, [])

static func _hyperbeam_onMoveFail_10(battle, target = null, source = null, move = null):
	source.addVolatile("mustrecharge")

static func _psywave_damageCallback_11(battle, pokemon = null):
	return battle.random(1, JS.call_fn(battle.trunc, battle, [(1.5 * pokemon.level)]))

static func _rage_onStart_12(battle, target = null, source = null, effect = null):
	JS.setp(battle.effectState, "move", "rage")

static func _rage_onHit_13(battle, target = null, source = null, move = null):
	if (((JS.to_num(JS.getp(target.boosts, "atk")) < 6)) and ((((not (JS.getp(move, "category") == "Status"))) or (JS.seq(JS.getp(move, "id"), "disable"))))):
		battle.boost({"atk": 1})

static func _recover_onHit_14(battle, target = null):
	if JS.seq(target.hp, target.maxhp):
		return false
	battle.heal(JS.floor_(JS.div(target.maxhp, 2)), target, target)

static func _rest_onHit_15(battle, target = null, source = null, move = null):
	if (JS.to_num(target.hp) >= JS.to_num(target.maxhp)):
		return false
	if not (target.setStatus("slp", source, move)):
		return false
	JS.setp(target.statusState, "time", 2)
	JS.setp(target.statusState, "startTime", 2)
	JS.call_fn(target.recalculateStats, target, [])
	battle.heal(target.maxhp)

static func _softboiled_onHit_16(battle, target = null):
	if JS.seq(target.hp, target.maxhp):
		return false
	battle.heal(JS.floor_(JS.div(target.maxhp, 2)), target, target)

static func _substitute_onTryHit_17(battle, target = null):
	if JS.truthy(JS.getp(target.volatiles, "substitute")):
		battle.add("-fail", target, "move: Substitute")
		return JS.NULL
	if (JS.to_num(target.hp) <= JS.div(target.maxhp, 4)):
		battle.add("-fail", target, "move: Substitute", "[weak]")
		return JS.NULL

static func _substitute_onTryHit_18(battle, target = null, source = null, move = null):
	if JS.seq(target, source):
		battle.debug("sub bypass: self hit")
		return null
	if JS.truthy(JS.getp(move, "drain")):
		battle.add("-miss", source)
		return JS.NULL
	if (JS.getp(move, "category") == "Status"):
		var SubBlocked = ["leechseed", "lockon", "mindreader", "nightmare"]
		if ((((((JS.truthy(JS.getp(move, "status"))) or (JS.truthy(JS.getp(move, "boosts"))))) or (JS.seq(JS.getp(move, "volatileStatus"), "confusion")))) or (JS.includes(SubBlocked, JS.getp(move, "id")))):
			battle.add("-activate", target, "Substitute", ("[block] " + JS.getp(move, "name")))
			return JS.NULL
		return null
	if ((JS.getp(move, "volatileStatus")) and (JS.seq(target, source))):
		return null
	var damage = battle.actions.getDamage(source, target, move)
	if ((JS.truthy(damage)) and ((damage > JS.to_num(JS.getp(JS.getp(target.volatiles, "substitute"), "hp"))))):
		damage = JS.getp(JS.getp(target.volatiles, "substitute"), "hp")
	if ((not (JS.truthy(damage))) and ((not JS.seq(damage, 0)))):
		return JS.NULL
	JS.setp(JS.getp(target.volatiles, "substitute"), "hp", JS.to_num(JS.getp(JS.getp(target.volatiles, "substitute"), "hp")) - damage)
	battle.lastDamage = damage
	if (JS.to_num(JS.getp(JS.getp(target.volatiles, "substitute"), "hp")) <= 0):
		battle.debug("Substitute broke")
		target.removeVolatile("substitute")
		target.subFainted = true
	else:
		battle.add("-activate", target, "Substitute", "[damage]")
	if JS.truthy(JS.getp(target.volatiles, "substitute")):
		if JS.truthy(JS.getp(move, "recoil")):
			battle.damage(JS.call_fn(battle.clampIntRange, battle, [JS.floor_(JS.div((damage * JS.to_num(JS.getp(JS.getp(move, "recoil"), 0))), JS.getp(JS.getp(move, "recoil"), 1))), 1]), source, target, "recoil")
	battle.runEvent("AfterSubDamage", target, source, move, damage)
	var lastAttackedBy = target.getLastAttackedBy()
	if not (JS.truthy(lastAttackedBy)):
		target.attackedBy.append({"source": source, "move": JS.getp(move, "id"), "damage": damage, "slot": source.getSlot(), "thisTurn": true})
	else:
		JS.setp(lastAttackedBy, "move", JS.getp(move, "id"))
		JS.setp(lastAttackedBy, "damage", damage)
	return 0

