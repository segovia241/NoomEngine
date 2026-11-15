class_name PSModLinkedMoves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/linked/moves.ts.

static var Moves: Dictionary = {
	"pursuit": {"inherit": true, "beforeTurnCallback": JSFunction.new(PSModLinkedMoves._pursuit_beforeTurnCallback_1, true)},
	"mefirst": {"inherit": true, "onTryHit": JSFunction.new(PSModLinkedMoves._mefirst_onTryHit_2, true)},
	"suckerpunch": {"inherit": true, "onTry": JSFunction.new(PSModLinkedMoves._suckerpunch_onTry_3, true)},
	"thunderclap": {"inherit": true, "onTry": JSFunction.new(PSModLinkedMoves._thunderclap_onTry_4, true)},
	"upperhand": {"inherit": true, "onTry": JSFunction.new(PSModLinkedMoves._upperhand_onTry_5, true)},
	"encore": {"inherit": true, "condition": {"duration": 3, "noCopy": true, "onStart": JSFunction.new(PSModLinkedMoves._encore_onStart_6, true), "onOverrideAction": JSFunction.new(PSModLinkedMoves._encore_onOverrideAction_7, true), "onResidualOrder": 13, "onResidual": JSFunction.new(PSModLinkedMoves._encore_onResidual_8, true), "onEnd": JSFunction.new(PSModLinkedMoves._encore_onEnd_9, true), "onDisableMove": JSFunction.new(PSModLinkedMoves._encore_onDisableMove_10, true)}},
	"torment": {"inherit": true, "condition": {"noCopy": true, "onStart": JSFunction.new(PSModLinkedMoves._torment_onStart_11, true), "onEnd": JSFunction.new(PSModLinkedMoves._torment_onEnd_12, true), "onDisableMove": JSFunction.new(PSModLinkedMoves._torment_onDisableMove_13, true)}},
	"grudge": {"inherit": true, "condition": {"onStart": JSFunction.new(PSModLinkedMoves._grudge_onStart_14, true), "onFaint": JSFunction.new(PSModLinkedMoves._grudge_onFaint_15, true), "onBeforeMovePriority": 100, "onBeforeMove": JSFunction.new(PSModLinkedMoves._grudge_onBeforeMove_16, true)}},
	"destinybond": {"inherit": true, "condition": {"onStart": JSFunction.new(PSModLinkedMoves._destinybond_onStart_17, true), "onFaint": JSFunction.new(PSModLinkedMoves._destinybond_onFaint_18, true), "onBeforeMovePriority": -1, "onBeforeMove": JSFunction.new(PSModLinkedMoves._destinybond_onBeforeMove_19, true), "onMoveAborted": JSFunction.new(PSModLinkedMoves._destinybond_onMoveAborted_20, true)}},
}

static func _pursuit_beforeTurnCallback_1(battle, pokemon = null):
	var linkedMoves = JS.call_method(pokemon, "getLinkedMoves", [])
	if JS.truthy(linkedMoves.size()):
		if (((not JS.seq(JS.getp(JS.getp(linkedMoves, 0), "id"), "pursuit"))) and (JS.seq(JS.getp(JS.getp(linkedMoves, 1), "id"), "pursuit"))):
			return null
	pokemon.addVolatile("pursuit", pokemon, battle.dex.getActiveMove("pursuit"))

static func _mefirst_onTryHit_2(battle, target = null, pokemon = null):
	var action = battle.queue.willMove(target)
	if not (JS.truthy(action)):
		return false
	var move = battle.dex.getActiveMove(((null if JS.nullish(JS.getp(action, "linked")) else JS.getp(JS.getp(action, "linked"), 0)) if JS.truthy((null if JS.nullish(JS.getp(action, "linked")) else JS.getp(JS.getp(action, "linked"), 0))) else JS.getp(JS.getp(action, "move"), "id")))
	if ((((JS.getp(action, "zmove")) or (JS.getp(move, "isZ")))) or (JS.getp(move, "isMax"))):
		return false
	if JS.truthy(JS.getp(target.volatiles, "mustrecharge")):
		return false
	if (((JS.getp(move, "category") == "Status")) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "failmefirst")))):
		return false
	pokemon.addVolatile("mefirst")
	battle.actions.useMove(move, pokemon, {"target": target})
	return JS.NULL

static func _suckerpunch_onTry_3(battle, source = null, target = null):
	var action = battle.queue.willMove(target)
	if (not JS.seq((null if JS.nullish(action) else JS.getp(action, "choice")), "move")):
		return false
	if not (JS.truthy(JS.getp(action, "linked"))):
		var move = JS.getp(action, "move")
		if (((JS.getp(move, "category") == "Status")) and ((not JS.seq(JS.getp(move, "id"), "mefirst")))):
			return false
	else:
		var _f1 = func(move_2 = null):
			return ((JS.seq(JS.getp(move_2, "category"), "Status")) and ((not JS.seq(JS.getp(move_2, "id"), "mefirst"))))
		if JS.truthy(JS.call_method(JS.getp(action, "linked"), "every", [_f1])):
			return false
	if ((JS.truthy(JS.getp(target.volatiles, "mustrecharge"))) and ((JS.to_num(JS.getp(JS.getp(target.volatiles, "mustrecharge"), "duration")) < 2))):
		return false

static func _thunderclap_onTry_4(battle, source = null, target = null):
	var action = battle.queue.willMove(target)
	if (not JS.seq((null if JS.nullish(action) else JS.getp(action, "choice")), "move")):
		return false
	if not (JS.truthy(JS.getp(action, "linked"))):
		var move = JS.getp(action, "move")
		if (((JS.getp(move, "category") == "Status")) and ((not JS.seq(JS.getp(move, "id"), "mefirst")))):
			return false
	else:
		var _f1 = func(move_2 = null):
			return ((JS.seq(JS.getp(move_2, "category"), "Status")) and ((not JS.seq(JS.getp(move_2, "id"), "mefirst"))))
		if JS.truthy(JS.call_method(JS.getp(action, "linked"), "every", [_f1])):
			return false
	if ((JS.truthy(JS.getp(target.volatiles, "mustrecharge"))) and ((JS.to_num(JS.getp(JS.getp(target.volatiles, "mustrecharge"), "duration")) < 2))):
		return false

static func _upperhand_onTry_5(battle, source = null, target = null):
	var action = battle.queue.willMove(target)
	if (not JS.seq((null if JS.nullish(action) else JS.getp(action, "choice")), "move")):
		return false
	if not (JS.truthy(JS.getp(action, "linked"))):
		var move = JS.getp(action, "move")
		if (((JS.to_num(JS.getp(move, "priority")) < 0.1)) or ((JS.getp(move, "category") == "Status"))):
			return false
	else:
		var _f1 = func(move_2 = null):
			return (((JS.to_num(JS.getp(move_2, "priority")) < 0.1)) or (JS.seq(JS.getp(move_2, "category"), "Status")))
		if JS.truthy(JS.call_method(JS.getp(action, "linked"), "every", [_f1])):
			return false
	if ((JS.truthy(JS.getp(target.volatiles, "mustrecharge"))) and ((JS.to_num(JS.getp(JS.getp(target.volatiles, "mustrecharge"), "duration")) < 2))):
		return false

static func _encore_onStart_6(battle, target = null):
	var move = [target.lastMove]
	if ((not (JS.truthy(move[0]))) or (JS.truthy(JS.getp(target.volatiles, "dynamax")))):
		return false
	if ((JS.getp(move[0], "isMax")) and (JS.truthy(JS.getp(move[0], "baseMove")))):
		move[0] = battle.dex.moves.get_(JS.getp(move[0], "baseMove"))
	var linkedMoves = JS.call_method(target, "getLinkedMoves", [true])
	var moveSlot = target.getMoveData(JS.getp(move[0], "id"))
	var _f1 = func(x = null):
		return JS.seq(JS.getp(x, "id"), JS.getp(move[0], "id"))
	var isLinkedMove = JS.some(linkedMoves, _f1)
	var _f2 = func(m = null):
		return (not not (JS.truthy(JS.getp(JS.getp(m, "flags"), "failencore"))))
	if ((isLinkedMove) and (JS.every(linkedMoves, _f2))):
		JS.del(target.volatiles, "encore")
		return false
	if ((((((((JS.getp(move[0], "isZ")) or (JS.getp(move[0], "isMax")))) or (JS.truthy(JS.getp(JS.getp(move[0], "flags"), "failencore"))))) or (not (JS.truthy(moveSlot))))) or ((JS.to_num(JS.getp(moveSlot, "pp")) <= 0))):
		return false
	JS.setp(battle.effectState, "timesActivated", {})
	JS.setp(battle.effectState, "move", JS.getp(move[0], "id"))
	battle.add("-start", target, "Encore")
	if isLinkedMove:
		JS.setp(battle.effectState, "move", linkedMoves)
	if not (JS.truthy(battle.queue.willMove(target))):
		JS.setp(battle.effectState, "duration", JS.to_num(JS.getp(battle.effectState, "duration")) + 1)

static func _encore_onOverrideAction_7(battle, pokemon = null, target = null, move = null):
	if not (JS.truthy(JS.getp(JS.getp(battle.effectState, "timesActivated"), battle.turn))):
		JS.setp(JS.getp(battle.effectState, "timesActivated"), battle.turn, 0)
	elif (JS.to_num(JS.getp(JS.getp(battle.effectState, "timesActivated"), battle.turn)) >= JS.to_num(((JS.getp(battle.effectState, "move").size() if (JS.getp(battle.effectState, "move") is Array) else 1)))):
		return null
	JS.setp(JS.getp(battle.effectState, "timesActivated"), battle.turn, JS.to_num(JS.getp(JS.getp(battle.effectState, "timesActivated"), battle.turn)) + 1)
	if not ((JS.getp(battle.effectState, "move") is Array)):
		battle.queue.cancelAction(pokemon)
		if (not JS.seq(JS.getp(move, "id"), JS.getp(battle.effectState, "move"))):
			return JS.getp(battle.effectState, "move")
	else:
		var _sw1 = JS.getp(JS.getp(battle.effectState, "timesActivated"), battle.turn)
		if JS.seq(_sw1, 1):
			if true:
				if (not JS.seq(JS.getp(JS.getp(battle.effectState, "move"), 0), JS.getp(move, "id"))):
					return JS.getp(JS.getp(battle.effectState, "move"), 0)
				return null
		elif JS.seq(_sw1, 2):
			if (not JS.seq(JS.getp(JS.getp(battle.effectState, "move"), 1), JS.getp(move, "id"))):
				return JS.getp(JS.getp(battle.effectState, "move"), 1)
			return null

static func _encore_onResidual_8(battle, target = null):
	if (JS.getp(battle.effectState, "move") is Array):
		var _f1 = func(move = null):
			return target.getMoveData(move)
		var _f2 = func(moveSlot = null):
			return ((not (JS.truthy(moveSlot))) or ((JS.to_num(JS.getp(moveSlot, "pp")) <= 0)))
		if JS.some(JS.map(JS.getp(battle.effectState, "move"), _f1), _f2):
			target.removeVolatile("encore")
	else:
		var moveSlot_2 = target.getMoveData(JS.getp(battle.effectState, "move"))
		if ((not (JS.truthy(moveSlot_2))) or ((JS.to_num(JS.getp(moveSlot_2, "pp")) <= 0))):
			target.removeVolatile("encore")

static func _encore_onEnd_9(battle, target = null):
	battle.add("-end", target, "Encore")

static func _encore_onDisableMove_10(battle, pokemon = null):
	if not (JS.truthy(JS.getp(battle.effectState, "move"))):
		return null
	if (JS.getp(battle.effectState, "move") is Array):
		var _f1 = func(move = null):
			return (not pokemon.hasMove(move))
		if JS.every(JS.getp(battle.effectState, "move"), _f1):
			return null
		var _it2 = pokemon.moveSlots
		var _i3 = 0
		while _i3 < _it2.size():
			var moveSlot = _it2[_i3]
			_i3 += 1
			var _f4 = func(move_2 = null):
				return JS.getp(move_2, "id")
			if not (JS.includes(JS.map(JS.getp(battle.effectState, "move"), _f4), JS.getp(moveSlot, "id"))):
				pokemon.disableMove(JS.getp(moveSlot, "id"))
	else:
		if not (pokemon.hasMove(JS.getp(battle.effectState, "move"))):
			return null
		var _it5 = pokemon.moveSlots
		var _i6 = 0
		while _i6 < _it5.size():
			var moveSlot_2 = _it5[_i6]
			_i6 += 1
			if (not JS.seq(JS.getp(moveSlot_2, "id"), JS.getp(battle.effectState, "move"))):
				pokemon.disableMove(JS.getp(moveSlot_2, "id"))

static func _torment_onStart_11(battle, pokemon = null, source = null, effect = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "dynamax")):
		JS.del(pokemon.volatiles, "torment")
		return false
	if JS.seq((null if JS.nullish(effect) else JS.getp(effect, "id")), "gmaxmeltdown"):
		JS.setp(battle.effectState, "duration", 3)
	battle.add("-start", pokemon, "Torment")

static func _torment_onEnd_12(battle, pokemon = null):
	battle.add("-end", pokemon, "Torment")

static func _torment_onDisableMove_13(battle, pokemon = null):
	var lastMove = pokemon.lastMove
	if ((not (JS.truthy(lastMove))) or (JS.seq(JS.getp(lastMove, "id"), "struggle"))):
		return null
	pokemon.disableMove(JS.getp(lastMove, "id"))
	var _t1 = JS.call_method(pokemon, "queryLinkMove", [lastMove])
	var linkIndex = JS.getp(_t1, "linkIndex")
	var linkedMoves = JS.getp(_t1, "linkedMoves")
	if (JS.to_num(linkIndex) >= 0):
		pokemon.disableMove(JS.getp(JS.getp(linkedMoves, (1 - JS.to_num(linkIndex))), "id"))

static func _grudge_onStart_14(battle, pokemon = null):
	battle.add("-singlemove", pokemon, "Grudge")

static func _grudge_onFaint_15(battle, target = null, source = null, effect = null):
	if ((((not (source)) or (source.fainted))) or (not (JS.truthy(effect)))):
		return null
	var move = source.lastMove
	if (((((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(JS.getp(effect, "flags"), "futuremove")))))) and (JS.truthy(move))):
		if ((JS.getp(move, "isMax")) and (JS.truthy(JS.getp(move, "baseMove")))):
			move = battle.dex.moves.get_(JS.getp(move, "baseMove"))
		var _it1 = source.moveSlots
		var _i2 = 0
		while _i2 < _it1.size():
			var moveSlot = _it1[_i2]
			_i2 += 1
			if JS.seq(JS.getp(moveSlot, "id"), JS.getp(move, "id")):
				JS.setp(moveSlot, "pp", 0)
				battle.add("-activate", source, "move: Grudge", JS.getp(move, "name"))

static func _grudge_onBeforeMove_16(battle, pokemon = null):
	if pokemon.moveThisTurn:
		return null
	battle.debug("removing Grudge before attack")
	pokemon.removeVolatile("grudge")

static func _destinybond_onStart_17(battle, pokemon = null):
	battle.add("-singlemove", pokemon, "Destiny Bond")

static func _destinybond_onFaint_18(battle, target = null, source = null, effect = null):
	if ((((not (source)) or (not (JS.truthy(effect))))) or (target.isAlly(source))):
		return null
	if (((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(JS.getp(effect, "flags"), "futuremove"))))):
		if JS.truthy(JS.getp(source.volatiles, "dynamax")):
			battle.add("-hint", "Dynamaxed Pokémon are immune to Destiny Bond.")
			return null
		battle.add("-activate", target, "move: Destiny Bond")
		source.faint()

static func _destinybond_onBeforeMove_19(battle, pokemon = null, target = null, move = null):
	if ((pokemon.moveThisTurn) or (JS.seq(JS.getp(move, "id"), "destinybond"))):
		return null
	battle.debug("removing Destiny Bond before attack")
	pokemon.removeVolatile("destinybond")

static func _destinybond_onMoveAborted_20(battle, pokemon = null, target = null, move = null):
	pokemon.removeVolatile("destinybond")

