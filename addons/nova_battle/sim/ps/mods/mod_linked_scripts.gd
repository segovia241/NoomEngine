class_name PSModLinkedScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/linked/scripts.ts.

static var Scripts: Dictionary = {
	"gen": 9,
	"init": JSFunction.new(PSModLinkedScripts._Scripts_init_1, true),
	"getActionSpeed": JSFunction.new(PSModLinkedScripts._Scripts_getActionSpeed_2, true),
	"runAction": JSFunction.new(PSModLinkedScripts._Scripts_runAction_3, true),
	"resolveTargetLoc": JSFunction.new(PSModLinkedScripts._Scripts_resolveTargetLoc_4, true),
	"actions": {"runMove": JSFunction.new(PSModLinkedScripts._actions_runMove_5, true)},
	"queue": {"resolveAction": JSFunction.new(PSModLinkedScripts._queue_resolveAction_6, true)},
	"pokemon": {"moveUsed": JSFunction.new(PSModLinkedScripts._pokemon_moveUsed_7, true), "getLinkedMoves": JSFunction.new(PSModLinkedScripts._pokemon_getLinkedMoves_8, true), "hasLinkedMove": JSFunction.new(PSModLinkedScripts._pokemon_hasLinkedMove_9, true), "getIsMoveLocked": JSFunction.new(PSModLinkedScripts._pokemon_getIsMoveLocked_10, true), "getWillLockMove": JSFunction.new(PSModLinkedScripts._pokemon_getWillLockMove_11, true), "getCanLinkMove": JSFunction.new(PSModLinkedScripts._pokemon_getCanLinkMove_12, true), "queryLinkMove": JSFunction.new(PSModLinkedScripts._pokemon_queryLinkMove_13, true)},
}

static func _Scripts_init_1(this_):
	var _f1 = func(target = null):
		JS.del(target.volatiles, "twoturnmove")
	var removeTwoTurnMove = _f1
	for _k2 in JS.keys(JS.getp(this_.data, "Moves")):
		var id = _k2
		if ((JS.truthy(JS.getp(JS.getp(JS.getp(JS.getp(this_.data, "Moves"), id), "flags"), "charge"))) and ((not (id == "skydrop")))):
			if not JS.truthy(JS.getp(this_.modData("Moves", id), "condition")):
				JS.setp(this_.modData("Moves", id), "condition", {})
			if JS.has_key(JS.getp(this_.modData("Moves", id), "condition"), "onEnd"):
				JS.throw_error(JS.error(("onEnd needs manual override for move " + id), "Error"))
				return null
			JS.setp(JS.getp(this_.modData("Moves", id), "condition"), "onEnd", removeTwoTurnMove)

static func _Scripts_getActionSpeed_2(this_, action = null):
	if JS.seq(JS.getp(action, "choice"), "move"):
		var move = JS.getp(action, "move")
		if JS.truthy(JS.getp(action, "zmove")):
			var zMoveName = this_.actions.getZMove(JS.getp(action, "move"), JS.getp(action, "pokemon"), true)
			if zMoveName:
				var zMove = this_.dex.getActiveMove(zMoveName)
				if ((JS.getp(zMove, "exists")) and (JS.getp(zMove, "isZ"))):
					move = zMove
		if JS.truthy(JS.getp(action, "maxMove")):
			var maxMoveName = this_.actions.getMaxMove(JS.getp(action, "maxMove"), JS.getp(action, "pokemon"))
			if JS.truthy(maxMoveName):
				var maxMove = this_.actions.getActiveMaxMove(JS.getp(action, "move"), JS.getp(action, "pokemon"))
				if ((JS.getp(maxMove, "exists")) and (JS.getp(maxMove, "isMax"))):
					move = maxMove
		var _t1 = JS.call_method(JS.getp(action, "pokemon"), "queryLinkMove", [JS.getp(action, "move")])
		var linkIndex = JS.getp(_t1, "linkIndex")
		var linkedMoves = JS.getp(_t1, "linkedMoves")
		if (((JS.to_num(linkIndex) >= 0)) and (JS.truthy(JS.call_method(JS.getp(action, "pokemon"), "getCanLinkMove", [JS.getp(action, "move")])))):
			var linkedActions = (JS.getp(action, "linked") if JS.truthy(JS.getp(action, "linked")) else linkedMoves)
			var originalMove = JS.getp(linkedActions, linkIndex)
			var altMove = JS.getp(linkedActions, (1 - JS.to_num(linkIndex)))
			var thisPriority = JS.getp(this_.dex.moves.get_(JS.getp(originalMove, "id")), "priority")
			thisPriority = this_.singleEvent("ModifyPriority", originalMove, JS.NULL, JS.getp(action, "pokemon"), JS.NULL, JS.NULL, thisPriority)
			thisPriority = this_.runEvent("ModifyPriority", JS.getp(action, "pokemon"), JS.NULL, originalMove, thisPriority)
			var thatPriority = JS.getp(this_.dex.moves.get_(JS.getp(altMove, "id")), "priority")
			thatPriority = this_.singleEvent("ModifyPriority", altMove, JS.NULL, JS.getp(action, "pokemon"), JS.NULL, JS.NULL, thatPriority)
			thatPriority = this_.runEvent("ModifyPriority", JS.getp(action, "pokemon"), JS.NULL, altMove, thatPriority)
			var priority = JS.min_(thisPriority, thatPriority)
			JS.setp(action, "priority", JS.add(priority, JS.getp(action, "fractionalPriority")))
			if (JS.to_num(this_.gen) > 5):
				JS.setp(originalMove, "priority", priority)
				JS.setp(altMove, "priority", priority)
		else:
			var priority_2 = JS.getp(this_.dex.moves.get_(JS.getp(move, "id")), "priority")
			priority_2 = this_.singleEvent("ModifyPriority", move, JS.NULL, JS.getp(action, "pokemon"), JS.NULL, JS.NULL, priority_2)
			priority_2 = this_.runEvent("ModifyPriority", JS.getp(action, "pokemon"), JS.NULL, move, priority_2)
			JS.setp(action, "priority", JS.add(priority_2, JS.getp(action, "fractionalPriority")))
			if (JS.to_num(this_.gen) > 5):
				JS.setp(JS.getp(action, "move"), "priority", priority_2)
	if not (JS.truthy(JS.getp(action, "pokemon"))):
		JS.setp(action, "speed", 1)
	else:
		JS.setp(action, "speed", JS.call_method(JS.getp(action, "pokemon"), "getActionSpeed", []))

static func _Scripts_runAction_3(this_, action = null):
	var pokemonOriginalHP = (null if JS.nullish(JS.getp(action, "pokemon")) else JS.getp(action, "pokemon").hp)
	var residualPokemon = []
	var _sw1 = JS.getp(action, "choice")
	var _ft2 = false
	var _cont3 = false
	while true:
		if _ft2 or JS.seq(_sw1, "start"):
			_ft2 = true
			if true:
				var _it4 = this_.sides
				var _i5 = 0
				while _i5 < _it4.size():
					var side = _it4[_i5]
					_i5 += 1
					if JS.truthy(side.pokemonLeft):
						side.pokemonLeft = side.pokemon.size()
					this_.add("teamsize", side.id, side.pokemon.size())
				this_.add("start")
				var _it6 = this_.getAllPokemon()
				var _i7 = 0
				while _i7 < _it6.size():
					var pokemon = _it6[_i7]
					_i7 += 1
					this_.singleEvent("BattleStart", this_.dex.conditions.getByID(JS.getp(pokemon.species, "id")), pokemon.speciesState, pokemon)
				(null if JS.nullish(JS.getp(this_.format, "onBattleStart")) else JS.call_fn(JS.getp(this_.format, "onBattleStart"), this_, []))
				var _it8 = JS.iter(JS.call_method(this_.ruleTable, "keys", []))
				var _i9 = 0
				while _i9 < _it8.size():
					var rule = _it8[_i9]
					_i9 += 1
					if "+*-!".contains(JS.char_at(rule, 0)):
						continue
					var subFormat = this_.dex.formats.get_(rule)
					(null if JS.nullish(JS.getp(subFormat, "onBattleStart")) else JS.call_fn(JS.getp(subFormat, "onBattleStart"), this_, []))
				var _it10 = this_.sides
				var _i11 = 0
				while _i11 < _it10.size():
					var side_2 = _it10[_i11]
					_i11 += 1
					var i = 0
					while (i < side_2.active.size()):
						if not (JS.truthy(side_2.pokemonLeft)):
							JS.setp(side_2.active, i, JS.getp(side_2.pokemon, i))
							JS.getp(side_2.active, i).fainted = true
							JS.getp(side_2.active, i).hp = 0
						else:
							this_.actions.switchIn(JS.getp(side_2.pokemon, i), i)
						i = i + 1
				this_.midTurn = true
				break
		if _ft2 or JS.seq(_sw1, "move"):
			_ft2 = true
			if not (JS.getp(action, "pokemon").isActive):
				return false
			if JS.getp(action, "pokemon").fainted:
				return false
			if JS.truthy(JS.getp(action, "linked")):
				var linkedMoves = JS.getp(action, "linked")
				var i_2 = (linkedMoves.size() - 1)
				while (i_2 >= 0):
					var targetLoc = JS.call_method(this_, "resolveTargetLoc", [JS.getp(action, "targetLoc"), action, JS.getp(linkedMoves, i_2)])
					var pseudoAction = {"choice": "move", "priority": JS.getp(action, "priority"), "speed": JS.getp(action, "speed"), "pokemon": JS.getp(action, "pokemon"), "targetLoc": targetLoc, "moveid": JS.getp(JS.getp(linkedMoves, i_2), "id"), "move": JS.getp(linkedMoves, i_2), "mega": JS.getp(action, "mega"), "order": JS.getp(action, "order"), "fractionalPriority": JS.getp(action, "fractionalPriority"), "originalTarget": JS.getp(JS.getp(action, "linkedTargets"), i_2), "sorted": JS.seq(i_2, 1)}
					this_.queue.unshift(pseudoAction)
					i_2 = i_2 - 1
				return null
			this_.actions.runMove(JS.getp(action, "move"), JS.getp(action, "pokemon"), JS.getp(action, "targetLoc"), {"sourceEffect": JS.getp(action, "sourceEffect"), "zMove": JS.getp(action, "zmove"), "maxMove": JS.getp(action, "maxMove"), "originalTarget": JS.getp(action, "originalTarget")})
			break
		if _ft2 or JS.seq(_sw1, "megaEvo"):
			_ft2 = true
			this_.actions.runMegaEvo(JS.getp(action, "pokemon"))
			break
		if _ft2 or JS.seq(_sw1, "megaEvoX"):
			_ft2 = true
			(null if JS.nullish(this_.actions.runMegaEvoX) else JS.call_fn(this_.actions.runMegaEvoX, this_.actions, [JS.getp(action, "pokemon")]))
			break
		if _ft2 or JS.seq(_sw1, "megaEvoY"):
			_ft2 = true
			(null if JS.nullish(this_.actions.runMegaEvoY) else JS.call_fn(this_.actions.runMegaEvoY, this_.actions, [JS.getp(action, "pokemon")]))
			break
		if _ft2 or JS.seq(_sw1, "runDynamax"):
			_ft2 = true
			JS.getp(action, "pokemon").addVolatile("dynamax")
			JS.getp(action, "pokemon").side.dynamaxUsed = true
			if JS.getp(action, "pokemon").side.allySide:
				JS.getp(action, "pokemon").side.allySide.dynamaxUsed = true
			break
		if _ft2 or JS.seq(_sw1, "terastallize"):
			_ft2 = true
			this_.actions.terastallize(JS.getp(action, "pokemon"))
			break
		if _ft2 or JS.seq(_sw1, "beforeTurnMove"):
			_ft2 = true
			if not (JS.getp(action, "pokemon").isActive):
				return false
			if JS.getp(action, "pokemon").fainted:
				return false
			this_.debug(("before turn callback: " + JS.string(JS.getp(JS.getp(action, "move"), "id"))))
			var target = this_.getTarget(JS.getp(action, "pokemon"), JS.getp(action, "move"), JS.getp(action, "targetLoc"))
			if not (target):
				return false
			if not (JS.truthy(JS.getp(JS.getp(action, "move"), "beforeTurnCallback"))):
				JS.throw_error(JS.error("beforeTurnMove has no beforeTurnCallback", "Error"))
				return null
			JS.call_fn(JS.getp(JS.getp(action, "move"), "beforeTurnCallback"), this_, [JS.getp(action, "pokemon"), target])
			break
		if _ft2 or JS.seq(_sw1, "priorityChargeMove"):
			_ft2 = true
			if not (JS.getp(action, "pokemon").isActive):
				return false
			if JS.getp(action, "pokemon").fainted:
				return false
			this_.debug(("priority charge callback: " + JS.string(JS.getp(JS.getp(action, "move"), "id"))))
			if not (JS.truthy(JS.getp(JS.getp(action, "move"), "priorityChargeCallback"))):
				JS.throw_error(JS.error("priorityChargeMove has no priorityChargeCallback", "Error"))
				return null
			JS.call_fn(JS.getp(JS.getp(action, "move"), "priorityChargeCallback"), this_, [JS.getp(action, "pokemon")])
			break
		if _ft2 or JS.seq(_sw1, "event"):
			_ft2 = true
			this_.runEvent(JS.getp(action, "event"), JS.getp(action, "pokemon"))
			break
		if _ft2 or JS.seq(_sw1, "team"):
			_ft2 = true
			if JS.seq(JS.getp(action, "index"), 0):
				JS.getp(action, "pokemon").side.pokemon = []
			JS.getp(action, "pokemon").side.pokemon.append(JS.getp(action, "pokemon"))
			JS.getp(action, "pokemon").position = JS.getp(action, "index")
			return null
		if _ft2 or JS.seq(_sw1, "pass"):
			_ft2 = true
			return null
		if _ft2 or JS.seq(_sw1, "instaswitch") or JS.seq(_sw1, "switch"):
			_ft2 = true
			if (((JS.getp(action, "choice") == "switch")) and (JS.truthy(JS.getp(action, "pokemon").status))):
				this_.singleEvent("CheckShow", this_.dex.abilities.getByID("naturalcure"), JS.NULL, JS.getp(action, "pokemon"))
			this_.actions.switchIn(JS.getp(action, "target"), JS.getp(action, "pokemon").position, JS.getp(action, "sourceEffect"))
			break
		if _ft2 or JS.seq(_sw1, "revivalblessing"):
			_ft2 = true
			JS.getp(action, "pokemon").side.pokemonLeft = JS.to_num(JS.getp(action, "pokemon").side.pokemonLeft) + 1
			if (JS.to_num(JS.getp(action, "target").position) < JS.getp(action, "pokemon").side.active.size()):
				this_.queue.addChoice({"choice": "instaswitch", "pokemon": JS.getp(action, "target"), "target": JS.getp(action, "target")})
			JS.getp(action, "target").fainted = false
			JS.getp(action, "target").faintQueued = false
			JS.getp(action, "target").subFainted = false
			JS.getp(action, "target").status = ""
			JS.getp(action, "target").hp = 1
			JS.getp(action, "target").sethp(JS.div(JS.getp(action, "target").maxhp, 2))
			this_.add("-heal", JS.getp(action, "target"), JS.getp(action, "target").getHealth, "[from] move: Revival Blessing")
			JS.getp(action, "pokemon").side.removeSlotCondition(JS.getp(action, "pokemon"), "revivalblessing")
			break
		if _ft2 or JS.seq(_sw1, "runSwitch"):
			_ft2 = true
			this_.actions.runSwitch(JS.getp(action, "pokemon"))
			break
		if _ft2 or JS.seq(_sw1, "shift"):
			_ft2 = true
			if not (JS.getp(action, "pokemon").isActive):
				return false
			if JS.getp(action, "pokemon").fainted:
				return false
			this_.swapPosition(JS.getp(action, "pokemon"), 1)
			break
		if _ft2 or JS.seq(_sw1, "beforeTurn"):
			_ft2 = true
			this_.eachEvent("BeforeTurn")
			break
		if _ft2 or JS.seq(_sw1, "residual"):
			_ft2 = true
			this_.add("")
			this_.clearActiveMove(true)
			this_.updateSpeed()
			var _f12 = func(pokemon_2 = null):
				return [pokemon_2, pokemon_2.hp]
			residualPokemon = JS.map(this_.getAllActive(), _f12)
			this_.fieldEvent("Residual")
			if not (this_.ended):
				this_.add("upkeep")
			break
		break
	if _cont3:
		pass
	var _it13 = this_.sides
	var _i14 = 0
	while _i14 < _it13.size():
		var side_3 = _it13[_i14]
		_i14 += 1
		var _it15 = side_3.active
		var _i16 = 0
		while _i16 < _it15.size():
			var pokemon_3 = _it15[_i16]
			_i16 += 1
			if pokemon_3.forceSwitchFlag:
				if JS.truthy(pokemon_3.hp):
					this_.actions.dragIn(pokemon_3.side, pokemon_3.position)
				pokemon_3.forceSwitchFlag = false
	this_.clearActiveMove()
	this_.resolveFaints()
	if this_.ended:
		return true
	if ((not (JS.truthy(this_.queue.peek()))) or ((((JS.to_num(this_.gen) <= 3)) and (JS.includes(["move", "residual"], JS.getp(this_.queue.peek(), "choice")))))):
		this_.checkFainted()
	elif ((JS.includes(["megaEvo", "megaEvoX", "megaEvoY"], JS.getp(action, "choice"))) and (JS.seq(this_.gen, 7))):
		this_.eachEvent("Update")
		var _it17 = JS.iter(JS.entries_of(this_.queue.list))
		var _i18 = 0
		while _i18 < _it17.size():
			var _t19 = _it17[_i18]
			var i_3 = JS.getp(_t19, 0)
			var queuedAction = JS.getp(_t19, 1)
			_i18 += 1
			if ((JS.seq(JS.getp(queuedAction, "pokemon"), JS.getp(action, "pokemon"))) and ((JS.getp(queuedAction, "choice") == "move"))):
				JS.splice(this_.queue.list, i_3, 1, [])
				JS.setp(queuedAction, "mega", "done")
				this_.queue.insertChoice(queuedAction, true)
				break
		return false
	else:
		var _t20 = this_.queue.peek()
		if JS.seq((null if JS.nullish(_t20) else JS.getp(_t20, "choice")), "instaswitch"):
			return false
	if (((JS.to_num(this_.gen) >= 5)) and ((not (JS.getp(action, "choice") == "start")))):
		this_.eachEvent("Update")
		var _it21 = residualPokemon
		var _i22 = 0
		while _i22 < _it21.size():
			var _t23 = _it21[_i22]
			var pokemon_4 = JS.getp(_t23, 0)
			var originalHP = JS.getp(_t23, 1)
			_i22 += 1
			this_.runEvent("EmergencyExit", pokemon_4, null, null, originalHP)
	if (JS.getp(action, "choice") == "runSwitch"):
		this_.runEvent("EmergencyExit", JS.getp(action, "pokemon"), null, null, pokemonOriginalHP)
	var _f25 = func(side_4 = null):
		var _f24 = func(pokemon_5 = null):
			return ((pokemon_5) and (not (not (JS.truthy(pokemon_5.switchFlag)))))
		return JS.some(side_4.active, _f24)
	var switches = JS.map(this_.sides, _f25)
	var i_4 = 0
	while (i_4 < this_.sides.size()):
		var reviveSwitch = false
		if ((JS.getp(switches, i_4)) and (not (JS.truthy(this_.canSwitch(JS.getp(this_.sides, i_4)))))):
			var _it26 = JS.getp(this_.sides, i_4).active
			var _i27 = 0
			while _i27 < _it26.size():
				var pokemon_6 = _it26[_i27]
				_i27 += 1
				if JS.truthy(JS.getp(JS.getp(JS.getp(this_.sides, i_4).slotConditions, pokemon_6.position), "revivalblessing")):
					reviveSwitch = true
					continue
				pokemon_6.switchFlag = false
			if not (reviveSwitch):
				JS.setp(switches, i_4, false)
		elif JS.getp(switches, i_4):
			var _it28 = JS.getp(this_.sides, i_4).active
			var _i29 = 0
			while _i29 < _it28.size():
				var pokemon_7 = _it28[_i29]
				_i29 += 1
				if ((((((JS.truthy(pokemon_7.hp)) and (JS.truthy(pokemon_7.switchFlag)))) and ((not JS.seq(pokemon_7.switchFlag, "revivalblessing"))))) and (not (pokemon_7.skipPursuit))):
					this_.runEvent("BeforeSwitchOut", pokemon_7)
					pokemon_7.skipPursuit = true
					this_.resolveFaints()
					if this_.ended:
						return true
					if pokemon_7.fainted:
						var _f30 = func(sidePokemon = null):
							return ((sidePokemon) and (not (not (JS.truthy(sidePokemon.switchFlag)))))
						JS.setp(switches, i_4, JS.some(JS.getp(this_.sides, i_4).active, _f30))
		i_4 = i_4 + 1
	var _it31 = switches
	var _i32 = 0
	while _i32 < _it31.size():
		var playerSwitch = _it31[_i32]
		_i32 += 1
		if playerSwitch:
			this_.makeRequest("switch")
			return true
	if (JS.to_num(this_.gen) < 5):
		this_.eachEvent("Update")
	var nextAction = this_.queue.peek()
	if (((((JS.to_num(this_.gen) >= 8)) and (((JS.seq((null if JS.nullish(nextAction) else JS.getp(nextAction, "choice")), "move")) or (JS.seq((null if JS.nullish(nextAction) else JS.getp(nextAction, "choice")), "runDynamax")))))) and (not (JS.truthy((null if JS.nullish(nextAction) else JS.getp(nextAction, "sorted")))))):
		this_.updateSpeed()
		var _it33 = this_.queue.list
		var _i34 = 0
		while _i34 < _it33.size():
			var queueAction = _it33[_i34]
			_i34 += 1
			if JS.getp(queueAction, "pokemon"):
				this_.getActionSpeed(queueAction)
		this_.queue.sort()
	return false

static func _Scripts_resolveTargetLoc_4(this_, targetLoc = null, action = null, move = null):
	var isValidTarget = this_.validTargetLoc(targetLoc, JS.getp(action, "pokemon"), JS.getp(move, "target"))
	if isValidTarget:
		return targetLoc
	var randomTarget = this_.getRandomTarget(JS.getp(action, "pokemon"), move)
	if not (randomTarget):
		return targetLoc
	return JS.getp(action, "pokemon").getLocOf(randomTarget)

static func _actions_runMove_5(this_, moveOrMoveName = null, pokemon = null, targetLoc = null, options = null):
	pokemon.activeMoveActions = JS.to_num(pokemon.activeMoveActions) + 1
	var zMove = (null if JS.nullish(options) else JS.getp(options, "zMove"))
	var maxMove = (null if JS.nullish(options) else JS.getp(options, "maxMove"))
	var externalMove = (null if JS.nullish(options) else JS.getp(options, "externalMove"))
	var originalTarget = (null if JS.nullish(options) else JS.getp(options, "originalTarget"))
	var sourceEffect = (null if JS.nullish(options) else JS.getp(options, "sourceEffect"))
	var _t1 = (maxMove if (maxMove) else zMove)
	var target = this_.battle.getTarget(pokemon, (_t1 if (_t1) else moveOrMoveName), targetLoc, originalTarget)
	var baseMove = this_.dex.getActiveMove(moveOrMoveName)
	var priority = JS.getp(baseMove, "priority")
	var pranksterBoosted = JS.getp(baseMove, "pranksterBoosted")
	if (((((((not JS.seq(JS.getp(baseMove, "id"), "struggle"))) and (not (zMove)))) and (not (maxMove)))) and (not (externalMove))):
		var changedMove = this_.battle.runEvent("OverrideAction", pokemon, target, baseMove)
		if ((JS.truthy(changedMove)) and ((not JS.seq(changedMove, true)))):
			baseMove = this_.dex.getActiveMove(changedMove)
			JS.setp(baseMove, "priority", priority)
			if pranksterBoosted:
				JS.setp(baseMove, "pranksterBoosted", pranksterBoosted)
			target = this_.battle.getRandomTarget(pokemon, baseMove)
	var move = baseMove
	if zMove:
		move = this_.getActiveZMove(baseMove, pokemon)
	elif maxMove:
		move = this_.getActiveMaxMove(baseMove, pokemon)
	JS.setp(move, "isExternal", externalMove)
	this_.battle.setActiveMove(move, pokemon, target)
	var willTryMove = this_.battle.runEvent("BeforeMove", pokemon, target, move)
	if not (JS.truthy(willTryMove)):
		this_.battle.runEvent("MoveAborted", pokemon, target, move)
		this_.battle.clearActiveMove(true)
		pokemon.moveThisTurnResult = willTryMove
		return null
	if ((JS.truthy(JS.getp(JS.getp(move, "flags"), "cantusetwice"))) and (JS.seq((null if JS.nullish(pokemon.lastMove) else JS.getp(pokemon.lastMove, "id")), JS.getp(move, "id")))):
		pokemon.addVolatile(JS.getp(move, "id"))
	if JS.truthy(JS.getp(move, "beforeMoveCallback")):
		if JS.call_fn(JS.getp(move, "beforeMoveCallback"), this_.battle, [pokemon, target, move]):
			this_.battle.clearActiveMove(true)
			pokemon.moveThisTurnResult = false
			return null
	pokemon.lastDamage = 0
	var lockedMove = null
	if not (externalMove):
		lockedMove = this_.battle.runEvent("LockMove", pokemon)
		if JS.seq(lockedMove, true):
			lockedMove = false
		if not (JS.truthy(lockedMove)):
			if ((not (JS.truthy(pokemon.deductPP(baseMove, JS.NULL, target)))) and ((not JS.seq(JS.getp(move, "id"), "struggle")))):
				this_.battle.add("cant", pokemon, "nopp", move)
				this_.battle.clearActiveMove(true)
				pokemon.moveThisTurnResult = false
				return null
		else:
			sourceEffect = this_.dex.conditions.get_("lockedmove")
		pokemon.moveUsed(move, targetLoc)
	var noLock = ((not JS.truthy(JS.getp(pokemon.volatiles, "lockedmove"))) if (externalMove) else externalMove)
	if zMove:
		if pokemon.illusion:
			this_.battle.singleEvent("End", this_.dex.abilities.get_("Illusion"), pokemon.abilityState, pokemon)
		this_.battle.add("-zpower", pokemon)
		pokemon.side.zMoveUsed = true
	var oldActiveMove = move
	var moveDidSomething = this_.useMove(baseMove, pokemon, {"target": target, "sourceEffect": sourceEffect, "zMove": zMove, "maxMove": maxMove})
	this_.battle.lastSuccessfulMoveThisTurn = ((JS.NULL if JS.nullish((null if JS.nullish(this_.battle.activeMove) else JS.getp(this_.battle.activeMove, "id"))) else (null if JS.nullish(this_.battle.activeMove) else JS.getp(this_.battle.activeMove, "id"))) if JS.truthy(moveDidSomething) else JS.NULL)
	if JS.truthy(this_.battle.activeMove):
		move = this_.battle.activeMove
	this_.battle.singleEvent("AfterMove", move, JS.NULL, pokemon, target, move)
	this_.battle.runEvent("AfterMove", pokemon, target, move)
	if ((JS.truthy(JS.getp(JS.getp(move, "flags"), "cantusetwice"))) and (pokemon.removeVolatile(JS.getp(move, "id")))):
		this_.battle.add("-hint", ("Some effects can force a Pokemon to use " + JS.getp(move, "name") + " again in a row."))
	if ((((JS.truthy(JS.getp(JS.getp(move, "flags"), "dance"))) and (JS.truthy(moveDidSomething)))) and (not (JS.getp(move, "isExternal")))):
		var dancers = []
		var _it2 = this_.battle.getAllActive()
		var _i3 = 0
		while _i3 < _it2.size():
			var currentPoke = _it2[_i3]
			_i3 += 1
			if JS.seq(pokemon, currentPoke):
				continue
			if ((currentPoke.hasAbility("dancer")) and (not (JS.truthy(currentPoke.isSemiInvulnerable())))):
				dancers.append(currentPoke)
		var _f5 = func(a = null, b = null):
			var _t4 = (-((JS.to_num(JS.getp(b.storedStats, "spe")) - JS.to_num(JS.getp(a.storedStats, "spe")))))
			return (_t4 if JS.truthy(_t4) else (JS.getp(b.abilityState, "effectOrder") - JS.getp(a.abilityState, "effectOrder")))
		JS.sort(dancers, _f5)
		var targetOf1stDance = this_.battle.activeTarget
		var _it6 = dancers
		var _i7 = 0
		while _i7 < _it6.size():
			var dancer = _it6[_i7]
			_i7 += 1
			if this_.battle.resolveFaints():
				break
			if dancer.fainted:
				continue
			this_.battle.add("-activate", dancer, "ability: Dancer")
			var dancersTarget = (targetOf1stDance if ((not (targetOf1stDance.isAlly(dancer))) and (pokemon.isAlly(dancer))) else pokemon)
			var dancersTargetLoc = dancer.getLocOf(dancersTarget)
			this_.runMove(JS.getp(move, "id"), dancer, dancersTargetLoc, {"sourceEffect": this_.dex.abilities.get_("dancer"), "externalMove": true})
	if ((noLock) and (JS.truthy(JS.getp(pokemon.volatiles, "lockedmove")))):
		JS.del(pokemon.volatiles, "lockedmove")
	this_.battle.resolveFaints()
	this_.battle.checkWin()
	if (JS.to_num(this_.battle.gen) <= 4):
		this_.battle.activeMove = oldActiveMove

static func _queue_resolveAction_6(this_, action = null, midTurn = null):
	if midTurn == null:
		midTurn = false
	if not (JS.truthy(action)):
		JS.throw_error(JS.error("Action not passed to resolveAction", "Error"))
		return null
	if (JS.getp(action, "choice") == "pass"):
		return []
	var actions = [action]
	if ((not (JS.truthy(JS.getp(action, "side")))) and (JS.truthy(JS.getp(action, "pokemon")))):
		JS.setp(action, "side", JS.getp(JS.getp(action, "pokemon"), "side"))
	if ((not (JS.truthy(JS.getp(action, "move")))) and (JS.truthy(JS.getp(action, "moveid")))):
		JS.setp(action, "move", this_.battle.dex.getActiveMove(JS.getp(action, "moveid")))
	if not (JS.truthy(JS.getp(action, "order"))):
		var orders = {"team": 1, "start": 2, "instaswitch": 3, "beforeTurn": 4, "beforeTurnMove": 5, "revivalblessing": 6, "runSwitch": 101, "switch": 103, "megaEvo": 104, "megaEvoX": 104, "megaEvoY": 104, "runDynamax": 105, "terastallize": 106, "priorityChargeMove": 107, "shift": 200, "residual": 300}
		if JS.has_key(orders, JS.getp(action, "choice")):
			JS.setp(action, "order", JS.getp(orders, JS.getp(action, "choice")))
		else:
			JS.setp(action, "order", 200)
			if not (JS.includes(["move", "event"], JS.getp(action, "choice"))):
				JS.throw_error(JS.error(("Unexpected orderless action " + JS.getp(action, "choice")), "Error"))
				return null
	if not (midTurn):
		if (JS.getp(action, "choice") == "move"):
			if ((((not (JS.truthy(JS.getp(action, "maxMove")))) and (not (JS.truthy(JS.getp(action, "zmove")))))) and (JS.truthy(JS.getp(JS.getp(action, "move"), "beforeTurnCallback")))):
				JS.unshift(actions, (JS.iter(this_.resolveAction({"choice": "beforeTurnMove", "pokemon": JS.getp(action, "pokemon"), "move": JS.getp(action, "move"), "targetLoc": JS.getp(action, "targetLoc")}))))
			if ((JS.truthy(JS.getp(action, "mega"))) and (not (JS.truthy(JS.call_method(JS.getp(action, "pokemon"), "isSkyDropped", []))))):
				JS.unshift(actions, (JS.iter(this_.resolveAction({"choice": "megaEvo", "pokemon": JS.getp(action, "pokemon")}))))
			if ((JS.truthy(JS.getp(action, "megax"))) and (not (JS.truthy(JS.call_method(JS.getp(action, "pokemon"), "isSkyDropped", []))))):
				JS.unshift(actions, (JS.iter(this_.resolveAction({"choice": "megaEvoX", "pokemon": JS.getp(action, "pokemon")}))))
			if ((JS.truthy(JS.getp(action, "megay"))) and (not (JS.truthy(JS.call_method(JS.getp(action, "pokemon"), "isSkyDropped", []))))):
				JS.unshift(actions, (JS.iter(this_.resolveAction({"choice": "megaEvoY", "pokemon": JS.getp(action, "pokemon")}))))
			if ((JS.truthy(JS.getp(action, "terastallize"))) and (not (JS.truthy(JS.getp(JS.getp(action, "pokemon"), "terastallized"))))):
				JS.unshift(actions, (JS.iter(this_.resolveAction({"choice": "terastallize", "pokemon": JS.getp(action, "pokemon")}))))
			if ((JS.truthy(JS.getp(action, "maxMove"))) and (not (JS.truthy(JS.getp(JS.getp(JS.getp(action, "pokemon"), "volatiles"), "dynamax"))))):
				JS.unshift(actions, (JS.iter(this_.resolveAction({"choice": "runDynamax", "pokemon": JS.getp(action, "pokemon")}))))
			if ((((not (JS.truthy(JS.getp(action, "maxMove")))) and (not (JS.truthy(JS.getp(action, "zmove")))))) and (JS.truthy(JS.getp(JS.getp(action, "move"), "priorityChargeCallback")))):
				JS.unshift(actions, (JS.iter(this_.resolveAction({"choice": "priorityChargeMove", "pokemon": JS.getp(action, "pokemon"), "move": JS.getp(action, "move")}))))
			JS.setp(action, "fractionalPriority", this_.battle.runEvent("FractionalPriority", JS.getp(action, "pokemon"), JS.NULL, JS.getp(action, "move"), 0))
			var linkedMoves = JS.call_method(JS.getp(action, "pokemon"), "getLinkedMoves", [])
			if ((((((((JS.truthy(linkedMoves.size())) and (not (JS.truthy(JS.call_method(JS.getp(action, "pokemon"), "getWillLockMove", [])))))) and (not (JS.truthy(JS.call_method(JS.getp(action, "pokemon"), "getIsMoveLocked", [])))))) and (not (JS.truthy(JS.getp(action, "zmove")))))) and (not (JS.truthy(JS.getp(action, "maxMove"))))):
				var decisionMove = JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(action, "move")])
				var _f1 = func(x = null):
					return JS.seq(JS.getp(x, "id"), decisionMove)
				if JS.some(linkedMoves, _f1):
					JS.setp(action, "linked", linkedMoves)
					JS.setp(action, "linkedTargets", [])
					var _it2 = linkedMoves
					var _i3 = 0
					while _i3 < _it2.size():
						var move = _it2[_i3]
						_i3 += 1
						var targetLoc = JS.call_method(this_.battle, "resolveTargetLoc", [JS.getp(action, "targetLoc"), action, move])
						JS.call_method(JS.getp(action, "linkedTargets"), "push", [JS.call_method(JS.getp(action, "pokemon"), "getAtLoc", [targetLoc])])
					var _f4 = func(x_2 = null):
						return JS.seq(JS.getp(x_2, "id"), decisionMove)
					var linkedOtherIndex = (1 - JS.find_index(linkedMoves, _f4))
					var linkedOtherMove = JS.getp(JS.getp(action, "linked"), linkedOtherIndex)
					if JS.truthy(JS.getp(linkedOtherMove, "beforeTurnCallback")):
						this_.addChoice({"choice": "beforeTurnMove", "pokemon": JS.getp(action, "pokemon"), "move": linkedOtherMove, "targetLoc": JS.getp(JS.getp(action, "linkedTargets"), linkedOtherIndex)})
					if JS.truthy(JS.getp(linkedOtherMove, "priorityChargeCallback")):
						this_.addChoice({"choice": "priorityChargeMove", "pokemon": JS.getp(action, "pokemon"), "move": linkedOtherMove, "targetLoc": JS.getp(JS.getp(action, "linkedTargets"), linkedOtherIndex)})
		elif JS.includes(["switch", "instaswitch"], JS.getp(action, "choice")):
			if (JS.type_of(JS.getp(JS.getp(action, "pokemon"), "switchFlag")) == "string"):
				JS.setp(action, "sourceEffect", this_.battle.dex.moves.get_(JS.getp(JS.getp(action, "pokemon"), "switchFlag")))
			JS.setp(JS.getp(action, "pokemon"), "switchFlag", false)
	var _t5 = JS.seq(this_.battle.gen, 7)
	var _t6 = (JS.getp(action, "mega") if (_t5) else _t5)
	var deferPriority = ((not JS.seq(JS.getp(action, "mega"), "done")) if JS.truthy(_t6) else _t6)
	if JS.truthy(JS.getp(action, "move")):
		var target = JS.NULL
		JS.setp(action, "move", this_.battle.dex.getActiveMove(JS.getp(action, "move")))
		if not (JS.truthy(JS.getp(action, "targetLoc"))):
			target = this_.battle.getRandomTarget(JS.getp(action, "pokemon"), JS.getp(action, "move"))
			if target:
				JS.setp(action, "targetLoc", JS.call_method(JS.getp(action, "pokemon"), "getLocOf", [target]))
		JS.setp(action, "originalTarget", JS.call_method(JS.getp(action, "pokemon"), "getAtLoc", [JS.getp(action, "targetLoc")]))
	if not (JS.truthy(deferPriority)):
		this_.battle.getActionSpeed(action)
	return actions

static func _pokemon_moveUsed_7(this_, move = null, targetLoc = null):
	this_.lastMove = move
	this_.moveThisTurn = JS.getp(move, "id")
	this_.lastMoveTargetLoc = targetLoc

static func _pokemon_getLinkedMoves_8(this_, ignoreDisabled = null):
	var linkedMoves = JS.arr_slice(this_.moveSlots, 0, 2)
	if (((((not JS.seq(linkedMoves.size(), 2))) or ((JS.to_num(JS.getp(JS.getp(linkedMoves, 0), "pp")) <= 0)))) or ((JS.to_num(JS.getp(JS.getp(linkedMoves, 1), "pp")) <= 0))):
		return []
	var ret = [this_.battle.dex.getActiveMove(JS.getp(JS.getp(linkedMoves, 0), "id")), this_.battle.dex.getActiveMove(JS.getp(JS.getp(linkedMoves, 1), "id"))]
	if ignoreDisabled:
		return ret
	var _f1 = func(x = null):
		return JS.seq(JS.getp(x, "id"), "belch")
	if ((not (this_.ateBerry)) and (JS.some(ret, _f1))):
		return []
	if ((this_.hasItem("assaultvest")) and ((((JS.getp(JS.getp(ret, 0), "category") == "Status")) or ((JS.getp(JS.getp(ret, 1), "category") == "Status"))))):
		return []
	return ret

static func _pokemon_hasLinkedMove_9(this_, move = null):
	var linkedMoves = JS.call_method(this_, "getLinkedMoves", [true])
	if not (JS.truthy(linkedMoves.size())):
		return false
	var _f1 = func(x = null):
		return JS.seq(JS.getp(x, "id"), JS.getp(move, "id"))
	return JS.some(linkedMoves, _f1)

static func _pokemon_getIsMoveLocked_10(this_):
	return ((not (not (JS.truthy(JS.getp(this_.volatiles, "choicelock"))))) or (not (not (JS.truthy(JS.getp(this_.volatiles, "lockedmove"))))))

static func _pokemon_getWillLockMove_11(this_):
	return ((this_.hasItem(["choiceband", "choicescarf", "choicespecs"])) or (this_.hasAbility("gorillatactics")))

static func _pokemon_getCanLinkMove_12(this_, move = null):
	return ((((((not (JS.getp(move, "isZ"))) and (not (JS.getp(move, "isMax"))))) and (not (JS.truthy(JS.call_method(this_, "getWillLockMove", [])))))) and (not (JS.truthy(JS.call_method(this_, "getIsMoveLocked", [])))))

static func _pokemon_queryLinkMove_13(this_, move = null, ignoreDisabled = null):
	var linkedMoves = JS.call_method(this_, "getLinkedMoves", [ignoreDisabled])
	if not (JS.truthy(linkedMoves.size())):
		return {"linkIndex": -1, "linkedMoves": linkedMoves}
	var _f1 = func(x = null):
		return JS.seq(JS.getp(x, "id"), JS.getp(move, "id"))
	return {"linkIndex": JS.find_index(linkedMoves, _f1), "linkedMoves": linkedMoves}

