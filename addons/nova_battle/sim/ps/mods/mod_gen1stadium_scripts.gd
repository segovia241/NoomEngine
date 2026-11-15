class_name PSModGen1stadiumScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen1stadium/scripts.ts.

static var SKIP_LASTDAMAGE = null
static var Scripts: Dictionary = {
	"inherit": "gen1",
	"gen": 1,
	"pokemon": {"inherit": true, "recalculateStats": JSFunction.new(PSModGen1stadiumScripts._pokemon_recalculateStats_1, true), "boostBy": JSFunction.new(PSModGen1stadiumScripts._pokemon_boostBy_2, true), "clearBoosts": JSFunction.new(PSModGen1stadiumScripts._pokemon_clearBoosts_3, true)},
	"actions": {"inherit": true, "runMove": JSFunction.new(PSModGen1stadiumScripts._actions_runMove_4, true), "useMove": JSFunction.new(PSModGen1stadiumScripts._actions_useMove_5, true), "useMoveInner": JSFunction.new(PSModGen1stadiumScripts._actions_useMoveInner_6, true), "tryMoveHit": JSFunction.new(PSModGen1stadiumScripts._actions_tryMoveHit_7, true), "moveHit": JSFunction.new(PSModGen1stadiumScripts._actions_moveHit_8, true), "getDamage": JSFunction.new(PSModGen1stadiumScripts._actions_getDamage_9, true)},
}

static func _static_init() -> void:
	SKIP_LASTDAMAGE = JSSet.new(["confuseray", "conversion", "counter", "focusenergy", "glare", "haze", "leechseed", "lightscreen", "mimic", "mist", "poisongas", "poisonpowder", "recover", "reflect", "rest", "softboiled", "splash", "stunspore", "substitute", "supersonic", "teleport", "thunderwave", "toxic", "transform"])

static func _pokemon_recalculateStats_1(this_):
	var statName = null
	for _k1 in JS.keys(this_.storedStats):
		statName = _k1
		var stat = JS.getp(JS.getp(this_.species, "baseStats"), statName)
		stat = JS.floor_((JS.div((JS.floor_((JS.add((2 * stat), JS.getp(JS.getp(this_.set_, "ivs"), statName)) + JS.floor_(JS.div(JS.getp(JS.getp(this_.set_, "evs"), statName), 4)))) * this_.level), 100) + 5))
		JS.setp(this_.storedStats, statName, JS.floor_(stat))
		JS.setp(this_.baseStoredStats, statName, JS.getp(this_.storedStats, statName))
		JS.setp(this_.modifiedStats, statName, JS.floor_(stat))
		if ((JS.seq(this_.status, "par")) and ((statName == "spe"))):
			JS.call_fn(this_.modifyStat, this_, ["spe", 0.25])
		if ((JS.seq(this_.status, "brn")) and ((statName == "atk"))):
			JS.call_fn(this_.modifyStat, this_, ["atk", 0.5])
		if (not JS.seq(JS.getp(this_.boosts, statName), 0)):
			if (JS.to_num(JS.getp(this_.boosts, statName)) >= 0):
				JS.call_fn(this_.modifyStat, this_, [statName, JS.getp([1, 1.5, 2, 2.5, 3, 3.5, 4], JS.getp(this_.boosts, statName))])
			else:
				JS.call_fn(this_.modifyStat, this_, [statName, JS.div(JS.getp([100, 66, 50, 40, 33, 28, 25], (-JS.to_num(JS.getp(this_.boosts, statName)))), 100)])
		if (JS.to_num(JS.getp(this_.modifiedStats, statName)) > 999):
			JS.setp(this_.modifiedStats, statName, 999)

static func _pokemon_boostBy_2(this_, boost = null):
	var changed = false
	var i = null
	for _k1 in JS.keys(boost):
		i = _k1
		var delta = JS.getp(boost, i)
		if (delta == null):
			continue
		JS.setp(this_.boosts, i, JS.getp(this_.boosts, i) + delta)
		if (JS.to_num(JS.getp(this_.boosts, i)) > 6):
			delta = delta - (JS.to_num(JS.getp(this_.boosts, i)) - 6)
			JS.setp(this_.boosts, i, 6)
		if (JS.to_num(JS.getp(this_.boosts, i)) < -6):
			delta = delta - (JS.to_num(JS.getp(this_.boosts, i)) - (-6))
			JS.setp(this_.boosts, i, -6)
		if JS.truthy(delta):
			changed = true
	JS.call_fn(this_.recalculateStats, this_, [])
	return changed

static func _pokemon_clearBoosts_3(this_):
	var i = null
	for _k1 in JS.keys(this_.boosts):
		i = _k1
		JS.setp(this_.boosts, i, 0)

static func _actions_runMove_4(this_, moveOrMoveName = null, pokemon = null, targetLoc = null, options = null):
	var sourceEffect = (null if JS.nullish(options) else JS.getp(options, "sourceEffect"))
	var move = this_.dex.getActiveMove(moveOrMoveName)
	var target = this_.battle.getTarget(pokemon, move, targetLoc)
	if (null if JS.nullish(target) else target.subFainted):
		target.subFainted = JS.NULL
	this_.battle.setActiveMove(move, pokemon, target)
	if ((pokemon.moveThisTurn) or (not (JS.truthy(this_.battle.runEvent("BeforeMove", pokemon, target, move))))):
		this_.battle.debug((pokemon.fullname + " move interrupted; movedThisTurn: " + JS.string(pokemon.moveThisTurn)))
		this_.battle.clearActiveMove(true)
		this_.battle.runEvent("AfterMoveSelf", pokemon, target, move)
		return null
	if JS.truthy(JS.getp(move, "beforeMoveCallback")):
		if JS.call_fn(JS.getp(move, "beforeMoveCallback"), this_.battle, [pokemon, target, move]):
			this_.battle.clearActiveMove(true)
			return null
	var _t1 = pokemon.getLockedMove()
	var lockedMove = (_t1 if JS.truthy(_t1) else pokemon.getSemiLockedMove())
	if ((not (JS.truthy(lockedMove))) and ((not JS.seq((null if JS.nullish(JS.getp(pokemon.volatiles, "partialtrappinglock")) else JS.getp(JS.getp(pokemon.volatiles, "partialtrappinglock"), "locked")), target)))):
		pokemon.deductPP(move, JS.NULL, target)
	else:
		sourceEffect = move
	this_.battle.actions.useMove(move, pokemon, {"target": target, "sourceEffect": sourceEffect})

static func _actions_useMove_5(this_, moveOrMoveName = null, pokemon = null, options = null):
	var sourceEffect = (null if JS.nullish(options) else JS.getp(options, "sourceEffect"))
	var target = (null if JS.nullish(options) else JS.getp(options, "target"))
	var moveResult = this_.useMoveInner(moveOrMoveName, pokemon, {"target": target, "sourceEffect": sourceEffect})
	if ((not (JS.truthy(sourceEffect))) and (JS.truthy(JS.getp(this_.battle.effect, "id")))):
		sourceEffect = this_.battle.effect
	var baseMove = this_.battle.dex.moves.get_(moveOrMoveName)
	var move = this_.battle.dex.getActiveMove(baseMove)
	if (target == null):
		target = this_.battle.getRandomTarget(pokemon, move)
	if (JS.getp(move, "target") == "self"):
		target = pokemon
	if JS.truthy(sourceEffect):
		JS.setp(move, "sourceEffect", JS.getp(sourceEffect, "id"))
	this_.battle.singleEvent("ModifyMove", move, JS.NULL, pokemon, target, move, move)
	if (not JS.seq(JS.getp(baseMove, "target"), JS.getp(move, "target"))):
		target = this_.battle.getRandomTarget(pokemon, move)
	move = this_.battle.runEvent("ModifyMove", pokemon, target, move, move)
	if (not JS.seq(JS.getp(baseMove, "target"), JS.getp(move, "target"))):
		target = this_.battle.getRandomTarget(pokemon, move)
	if (not JS.seq(JS.getp(move, "id"), "metronome")):
		if (((not JS.seq(JS.getp(move, "id"), "mirrormove"))) or (((not (JS.truthy((null if JS.nullish(JS.getp(pokemon.side.foe.active, 0)) else JS.getp(pokemon.side.foe.active, 0).lastMove)))) or (JS.seq((null if JS.nullish(JS.getp(pokemon.side.foe.active, 0).lastMove) else JS.getp(JS.getp(pokemon.side.foe.active, 0).lastMove, "id")), "mirrormove"))))):
			pokemon.side.lastMove = move
			pokemon.lastMove = move
			this_.battle.singleEvent("AfterMove", move, JS.NULL, pokemon, target, move)
			if ((target) and ((JS.to_num(target.hp) <= 0))):
				JS.del(pokemon.volatiles, "partialtrappinglock")
			else:
				this_.battle.runEvent("AfterMoveSelf", pokemon, target, move)
			if JS.truthy(JS.getp(pokemon.volatiles, "mustrecharge")):
				this_.battle.add("-mustrecharge", pokemon)
			if ((((JS.seq(JS.getp(move, "volatileStatus"), "partiallytrapped")) and (target))) and ((JS.to_num(target.hp) > 0))):
				target.removeVolatile("mustrecharge")
				if ((JS.truthy(JS.getp(pokemon.volatiles, "partialtrappinglock"))) and (JS.truthy(JS.getp(target.volatiles, "partiallytrapped")))):
					if not (JS.truthy(JS.getp(JS.getp(pokemon.volatiles, "partialtrappinglock"), "locked"))):
						JS.setp(JS.getp(pokemon.volatiles, "partialtrappinglock"), "locked", target)
	return moveResult

static func _actions_useMoveInner_6(this_, moveOrMoveName = null, pokemon = null, options = null):
	var sourceEffect = (null if JS.nullish(options) else JS.getp(options, "sourceEffect"))
	var target = (null if JS.nullish(options) else JS.getp(options, "target"))
	if ((not (JS.truthy(sourceEffect))) and (JS.truthy(JS.getp(this_.battle.effect, "id")))):
		sourceEffect = this_.battle.effect
	var baseMove = this_.battle.dex.moves.get_(moveOrMoveName)
	var move = this_.battle.dex.getActiveMove(baseMove)
	if (target == null):
		target = this_.battle.getRandomTarget(pokemon, move)
	if (JS.getp(move, "target") == "self"):
		target = pokemon
	if JS.truthy(sourceEffect):
		JS.setp(move, "sourceEffect", JS.getp(sourceEffect, "id"))
	this_.battle.setActiveMove(move, pokemon, target)
	this_.battle.singleEvent("ModifyMove", move, JS.NULL, pokemon, target, move, move)
	if (not JS.seq(JS.getp(baseMove, "target"), JS.getp(move, "target"))):
		target = this_.battle.getRandomTarget(pokemon, move)
	move = this_.battle.runEvent("ModifyMove", pokemon, target, move, move)
	if (not JS.seq(JS.getp(baseMove, "target"), JS.getp(move, "target"))):
		target = this_.battle.getRandomTarget(pokemon, move)
		this_.battle.debug("not a gen 1 mechanic")
	if not (JS.truthy(move)):
		return false
	var attrs = ""
	if pokemon.fainted:
		return false
	if JS.truthy(sourceEffect):
		attrs = attrs + ("|[from] " + JS.getp(sourceEffect, "fullname"))
	this_.battle.addMove("move", pokemon, JS.getp(move, "name"), (JS.string(target) + attrs))
	if not (JS.truthy(this_.battle.singleEvent("Try", move, JS.NULL, pokemon, target, move))):
		return true
	if ((not (JS.truthy(this_.battle.singleEvent("TryMove", move, JS.NULL, pokemon, target, move)))) or (not (JS.truthy(this_.battle.runEvent("TryMove", pokemon, target, move))))):
		return true
	if (JS.getp(move, "ignoreImmunity") == null):
		JS.setp(move, "ignoreImmunity", ((JS.getp(move, "category") == "Status")))
	var damage = false
	if ((not (target)) or (target.fainted)):
		this_.battle.attrLastMove("[notarget]")
		this_.battle.add("-notarget")
		return true
	if not (PSModGen1stadiumScripts.SKIP_LASTDAMAGE.has(JS.getp(move, "id"))):
		this_.battle.lastDamage = 0
	damage = this_.tryMoveHit(target, pokemon, move)
	if JS.seq(damage, false):
		this_.battle.singleEvent("MoveFail", move, JS.NULL, target, pokemon, move)
		return true
	this_.battle.singleEvent("AfterMoveSecondarySelf", move, JS.NULL, pokemon, target, move)
	this_.battle.runEvent("AfterMoveSecondarySelf", pokemon, target, move)
	return true

static func _actions_tryMoveHit_7(this_, target = null, pokemon = null, move = null):
	var damage = 0
	var hitResult = this_.battle.runEvent("Invulnerability", target, pokemon, move)
	if JS.seq(hitResult, false):
		this_.battle.attrLastMove("[miss]")
		this_.battle.add("-miss", pokemon)
		if JS.getp(move, "selfdestruct"):
			this_.battle.faint(pokemon, pokemon, move)
		return false
	if not (target.runImmunity(move, true)):
		if JS.getp(move, "selfdestruct"):
			this_.battle.faint(pokemon, pokemon, move)
		return false
	hitResult = this_.battle.singleEvent("TryImmunity", move, JS.NULL, target, pokemon, move)
	if JS.seq(hitResult, false):
		this_.battle.add("-immune", target)
		return false
	var accuracy = JS.getp(move, "accuracy")
	if JS.truthy(JS.getp(pokemon.volatiles, "partialtrappinglock")):
		if ((JS.seq(JS.getp(move, "volatileStatus"), "partiallytrapped")) and (JS.seq(target, JS.getp(JS.getp(pokemon.volatiles, "partialtrappinglock"), "locked")))):
			accuracy = true
		elif (not JS.seq(JS.getp(JS.getp(pokemon.volatiles, "partialtrappinglock"), "locked"), target)):
			JS.del(pokemon.volatiles, "partialtrappinglock")
			return false
	if JS.getp(move, "ohko"):
		if (JS.to_num(target.speed) > JS.to_num(pokemon.speed)):
			this_.battle.add("-immune", target, "[ohko]")
			return false
	var boostTable = [JS.div(1, 3), 0.36, 0.43, 0.5, 0.66, 0.75, 1, 1.33, 1.66, 2, 2.33, 2.66, 3]
	if (not JS.seq(accuracy, true)):
		accuracy = JS.floor_(JS.div((accuracy * 255), 100))
		if not (JS.getp(move, "ignoreAccuracy")):
			accuracy = JS.floor_((accuracy * JS.to_num(JS.getp(boostTable, (JS.getp(pokemon.boosts, "accuracy") + 6)))))
		if not (JS.getp(move, "ignoreEvasion")):
			accuracy = JS.floor_((accuracy * JS.to_num(JS.getp(boostTable, ((-JS.getp(target.boosts, "evasion")) + 6)))))
		accuracy = JS.min_(accuracy, 255)
	accuracy = this_.battle.runEvent("Accuracy", target, pokemon, move, accuracy)
	var randomValue = this_.battle.random(256)
	if JS.seq(randomValue, 256):
		randomValue = this_.battle.random(256)
	if (((not JS.seq(accuracy, true))) and ((randomValue > accuracy))):
		this_.battle.attrLastMove("[miss]")
		this_.battle.add("-miss", pokemon)
		if JS.seq(accuracy, 255):
			this_.battle.hint("In Pokemon Stadium, moves with 100% accuracy can still miss 1/65536 of the time.")
		damage = false
		this_.battle.lastDamage = 0
	if (not JS.seq(damage, false)):
		if JS.truthy(JS.getp(move, "multihit")):
			var hits = JS.getp(move, "multihit")
			if (hits is Array):
				if ((JS.seq(JS.getp(hits, 0), 2)) and (JS.seq(JS.getp(hits, 1), 5))):
					hits = this_.battle.sample([2, 2, 2, 3, 3, 3, 4, 5])
				else:
					hits = this_.battle.random(JS.getp(hits, 0), JS.add(JS.getp(hits, 1), 1))
			hits = JS.floor_(hits)
			var moveDamage = 0
			var i = null
			i = 0
			while (((((i < hits)) and (JS.truthy(target.hp)))) and (JS.truthy(pokemon.hp))):
				JS.setp(move, "hit", (i + 1))
				JS.setp(move, "lastHit", JS.seq(JS.getp(move, "hit"), hits))
				moveDamage = this_.moveHit(target, pokemon, move)
				if JS.seq(moveDamage, false):
					break
				damage = ((moveDamage if JS.truthy(moveDamage) else 0))
				if JS.seq(i, 0):
					JS.setp(move, "damage", damage)
				if target.subFainted:
					i = i + 1
					break
				i = i + 1
			JS.setp(move, "damage", JS.NULL)
			if JS.seq(i, 0):
				return 1
			this_.battle.add("-hitcount", target, i)
		else:
			damage = this_.moveHit(target, pokemon, move)
	if (not (JS.getp(move, "category") == "Status")):
		target.gotAttacked(move, damage, pokemon)
	if JS.getp(move, "selfdestruct"):
		this_.battle.faint(pokemon, pokemon, move)
	if JS.seq(damage, false):
		JS.del(pokemon.volatiles, "partialtrappinglock")
		return false
	if JS.getp(move, "ohko"):
		this_.battle.add("-ohko")
	this_.battle.singleEvent("AfterMoveSecondary", move, JS.NULL, target, pokemon, move)
	this_.battle.runEvent("AfterMoveSecondary", target, pokemon, move)
	return damage

static func _actions_moveHit_8(this_, target = null, pokemon = null, moveOrMoveName = null, moveData = null, isSecondary = null, isSelf = null):
	var damage = 0
	var move = this_.dex.getActiveMove(moveOrMoveName)
	if ((not (isSecondary)) and (not (isSelf))):
		this_.battle.setActiveMove(move, pokemon, target)
	var hitResult = true
	if not (JS.truthy(moveData)):
		moveData = move
	if (JS.getp(move, "ignoreImmunity") == null):
		JS.setp(move, "ignoreImmunity", ((JS.getp(move, "category") == "Status")))
	if target:
		hitResult = this_.battle.singleEvent("TryHit", moveData, {}, target, pokemon, move)
		var targetHadSub = (not not (JS.truthy(JS.getp(target.volatiles, "substitute"))))
		if ((((targetHadSub) and (JS.getp(moveData, "volatileStatus")))) and ((JS.getp(moveData, "volatileStatus") == "partiallytrapped"))):
			target.addVolatile(JS.getp(moveData, "volatileStatus"), pokemon, move)
			if ((not (JS.truthy(JS.getp(pokemon.volatiles, "partialtrappinglock")))) or ((JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "partialtrappinglock"), "duration")) > 1))):
				JS.setp(JS.getp(target.volatiles, JS.getp(moveData, "volatileStatus")), "duration", 2)
		if not (JS.truthy(hitResult)):
			if JS.seq(hitResult, false):
				this_.battle.add("-fail", target)
			return false
		if ((not (isSelf)) and (not (isSecondary))):
			hitResult = this_.battle.runEvent("TryHit", target, pokemon, move)
			if not (JS.truthy(hitResult)):
				if JS.seq(hitResult, false):
					this_.battle.add("-fail", target)
				if (not JS.seq(hitResult, 0)):
					return false
			if not (JS.truthy(this_.battle.runEvent("TryFieldHit", target, pokemon, move))):
				return false
		elif ((isSecondary) and (not (JS.truthy(JS.getp(moveData, "self"))))):
			hitResult = this_.battle.runEvent("TrySecondaryHit", target, pokemon, moveData)
		if JS.seq(hitResult, 0):
			target = JS.NULL
		elif not (JS.truthy(hitResult)):
			if JS.seq(hitResult, false):
				this_.battle.add("-fail", target)
			return false
	if target:
		var didSomething = false
		damage = this_.getDamage(pokemon, target, moveData)
		if ((JS.truthy(damage)) and ((damage > JS.to_num(target.hp)))):
			damage = target.hp
		if ((((JS.truthy(damage)) or (JS.seq(damage, 0)))) and (not (target.fainted))):
			damage = this_.battle.damage(damage, target, pokemon, move)
			if ((JS.truthy(damage)) and ((JS.to_num(target.hp) > 0))):
				this_.applyRecoilDamage(damage, move, pokemon)
			if not (((JS.truthy(damage)) or (JS.seq(damage, 0)))):
				return false
			didSomething = true
		elif ((JS.seq(damage, false)) and ((JS.type_of(hitResult) == "undefined"))):
			this_.battle.add("-fail", target)
		if ((JS.seq(damage, false)) or (JS.is_null(damage))):
			return false
		if ((JS.truthy(JS.getp(moveData, "boosts"))) and (not (target.fainted))):
			this_.battle.boost(JS.getp(moveData, "boosts"), target, pokemon, move)
		if ((JS.truthy(JS.getp(moveData, "heal"))) and (not (target.fainted))):
			var d = target.heal(JS.floor_(JS.div((target.maxhp * JS.to_num(JS.getp(JS.getp(moveData, "heal"), 0))), JS.getp(JS.getp(moveData, "heal"), 1))))
			if not (JS.truthy(d)):
				this_.battle.add("-fail", target)
				return false
			this_.battle.add("-heal", target, target.getHealth)
			didSomething = true
		if JS.truthy(JS.getp(moveData, "status")):
			if not (JS.truthy(target.status)):
				target.setStatus(JS.getp(moveData, "status"), pokemon, move)
				JS.call_fn(target.recalculateStats, target, [])
			elif not (isSecondary):
				if JS.seq(target.status, JS.getp(moveData, "status")):
					this_.battle.add("-fail", target, target.status)
				else:
					this_.battle.add("-fail", target)
			didSomething = true
		if JS.truthy(JS.getp(moveData, "forceStatus")):
			if target.setStatus(JS.getp(moveData, "forceStatus"), pokemon, move):
				JS.call_fn(target.recalculateStats, target, [])
				didSomething = true
		if JS.getp(moveData, "volatileStatus"):
			if JS.truthy(target.addVolatile(JS.getp(moveData, "volatileStatus"), pokemon, move)):
				didSomething = true
		if JS.getp(moveData, "sideCondition"):
			if target.side.addSideCondition(JS.getp(moveData, "sideCondition"), pokemon, move):
				didSomething = true
		if JS.getp(moveData, "pseudoWeather"):
			if this_.battle.field.addPseudoWeather(JS.getp(moveData, "pseudoWeather"), pokemon, move):
				didSomething = true
		hitResult = this_.battle.singleEvent("Hit", moveData, {}, target, pokemon, move)
		if ((not (isSelf)) and (not (isSecondary))):
			this_.battle.runEvent("Hit", target, pokemon, move)
		if ((not (JS.truthy(hitResult))) and (not (didSomething))):
			if JS.seq(hitResult, false):
				this_.battle.add("-fail", target)
			return false
	if JS.truthy(JS.getp(moveData, "self")):
		this_.moveHit(pokemon, pokemon, move, JS.getp(moveData, "self"), isSecondary, true)
	if JS.truthy(JS.getp(pokemon.volatiles, "partialtrappinglock")):
		JS.setp(JS.getp(pokemon.volatiles, "partialtrappinglock"), "damage", this_.battle.lastDamage)
	if ((((JS.truthy(JS.getp(moveData, "secondaries"))) and (target))) and ((JS.to_num(target.hp) > 0))):
		var _it1 = JS.getp(moveData, "secondaries")
		var _i2 = 0
		while _i2 < _it1.size():
			var secondary = _it1[_i2]
			_i2 += 1
			if ((not (JS.truthy(JS.getp(move, "multihit")))) or (JS.getp(move, "lastHit"))):
				if not (((((JS.getp(secondary, "status")) and (JS.includes(["par", "brn", "frz"], JS.getp(secondary, "status"))))) and (target.hasType(JS.getp(move, "type"))))):
					var effectChance = JS.floor_(JS.div((((JS.getp(secondary, "chance") if JS.truthy(JS.getp(secondary, "chance")) else 100)) * 255), 100))
					if (((JS.type_of(JS.getp(secondary, "chance")) == "undefined")) or (this_.battle.randomChance((effectChance + 1), 256))):
						this_.moveHit(target, pokemon, move, secondary, true, isSelf)
	if ((((((JS.getp(move, "selfSwitch")) and (JS.truthy(pokemon.hp)))) and (not (JS.truthy(JS.getp(pokemon.volatiles, "commanded")))))) and (((JS.truthy(this_.battle.canSwitch(pokemon.side))) or (JS.seq(JS.getp(move, "id"), "revivalblessing"))))):
		pokemon.switchFlag = JS.getp(move, "id")
	return damage

static func _actions_getDamage_9(this_, source = null, target = null, move = null, suppressMessages = null):
	if (JS.type_of(move) == "string"):
		move = this_.dex.getActiveMove(move)
	elif (JS.type_of(move) == "number"):
		move = {"basePower": move, "type": "???", "category": "Physical", "willCrit": false, "flags": {}}
	if not (target.runImmunity(move, true)):
		return false
	if JS.getp(move, "ohko"):
		return 65535
	if JS.truthy(JS.getp(move, "damageCallback")):
		return JS.call_fn(JS.getp(move, "damageCallback"), this_.battle, [source, target])
	if JS.seq(JS.getp(move, "damage"), "level"):
		return source.level
	if JS.truthy(JS.getp(move, "damage")):
		return JS.getp(move, "damage")
	if ((((JS.seq(JS.getp(move, "volatileStatus"), "partiallytrapped")) and ((JS.getp(move, "type") == "Normal")))) and (target.hasType("Ghost"))):
		return 0
	if JS.seq(target, (null if JS.nullish(JS.getp(source.volatiles, "partialtrappinglock")) else JS.getp(JS.getp(source.volatiles, "partialtrappinglock"), "locked"))):
		return JS.getp(JS.getp(source.volatiles, "partialtrappinglock"), "damage")
	if not (JS.getp(move, "category")):
		JS.setp(move, "category", "Physical")
	if not (JS.getp(move, "type")):
		JS.setp(move, "type", "???")
	var type = JS.getp(move, "type")
	var basePower = JS.getp(move, "basePower")
	if JS.truthy(JS.getp(move, "basePowerCallback")):
		basePower = JS.call_fn(JS.getp(move, "basePowerCallback"), this_.battle, [source, target, move])
	if not (JS.truthy(basePower)):
		return (null if JS.seq(basePower, 0) else basePower)
	basePower = JS.call_fn(this_.battle.clampIntRange, this_.battle, [basePower, 1])
	var isCrit = (JS.getp(move, "willCrit") if (JS.getp(move, "willCrit")) else false)
	if not (isCrit):
		var critChance = JS.add(JS.getp(JS.getp(source.species, "baseStats"), "spe"), 76)
		critChance = JS.rshift(critChance, 2)
		if JS.truthy(JS.getp(source.volatiles, "focusenergy")):
			critChance = JS.lshift(critChance, 2)
			critChance = critChance + 160
		else:
			critChance = JS.lshift(critChance, 1)
		if JS.seq(JS.getp(move, "critRatio"), 2):
			critChance = JS.lshift(critChance, 2)
		elif JS.seq(JS.getp(move, "critRatio"), 1):
			critChance = JS.rshift(critChance, 1)
		critChance = JS.call_fn(this_.battle.clampIntRange, this_.battle, [critChance, 1, 255])
		if (critChance > 0):
			isCrit = this_.battle.randomChance(critChance, 256)
	if ((isCrit) and (JS.truthy(this_.battle.runEvent("CriticalHit", target, JS.NULL, move)))):
		JS.setp(target.getMoveHitData(move), "crit", true)
	if JS.truthy(basePower):
		basePower = this_.battle.runEvent("BasePower", source, target, move, basePower)
		if ((JS.truthy(basePower)) and (JS.truthy(JS.getp(move, "basePowerModifier")))):
			basePower = basePower * JS.getp(move, "basePowerModifier")
	if not (JS.truthy(basePower)):
		return 0
	basePower = JS.call_fn(this_.battle.clampIntRange, this_.battle, [basePower, 1])
	var level = source.level
	var attacker = (target if JS.seq(JS.getp(move, "overrideOffensivePokemon"), "target") else source)
	var defender = (source if JS.seq(JS.getp(move, "overrideDefensivePokemon"), "source") else target)
	var isPhysical = (JS.getp(move, "category") == "Physical")
	var atkType = (JS.getp(move, "overrideOffensiveStat") if (JS.getp(move, "overrideOffensiveStat")) else (("atk" if isPhysical else "spa")))
	var defType = (JS.getp(move, "overrideDefensiveStat") if (JS.getp(move, "overrideDefensiveStat")) else (("def" if isPhysical else "spd")))
	var attack = attacker.getStat(atkType)
	var defense = defender.getStat(defType)
	if (((((defType == "def")) and (JS.truthy(JS.getp(defender.volatiles, "reflect"))))) or ((((defType == "spd")) and (JS.truthy(JS.getp(defender.volatiles, "lightscreen")))))):
		this_.battle.debug("Screen doubling (Sp)Def")
		defense = defense * 2
		defense = JS.call_fn(this_.battle.clampIntRange, this_.battle, [defense, 1, 1998])
	if isCrit:
		JS.setp(move, "ignoreOffensive", true)
		JS.setp(move, "ignoreDefensive", true)
		level = level * 2
		if not (suppressMessages):
			this_.battle.add("-crit", target)
	if JS.getp(move, "ignoreOffensive"):
		this_.battle.debug("Negating (sp)atk boost/penalty.")
		attack = attacker.getStat(atkType, true)
	if JS.getp(move, "ignoreDefensive"):
		this_.battle.debug("Negating (sp)def boost/penalty.")
		defense = target.getStat(defType, true)
	if (((attack >= 256)) or ((defense >= 256))):
		attack = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.call_fn(this_.battle.trunc, this_.battle, [JS.floor_(JS.div(attack, 4)), 8]), 1])
		defense = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.call_fn(this_.battle.trunc, this_.battle, [JS.floor_(JS.div(defense, 4)), 8]), 1])
	if ((JS.getp(move, "selfdestruct")) and ((defType == "def"))):
		defense = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.floor_(JS.div(defense, 2)), 1])
	var damage = (level * 2)
	damage = JS.floor_(JS.div(damage, 5))
	damage = damage + 2
	damage = damage * basePower
	damage = damage * attack
	damage = JS.floor_(JS.div(damage, defense))
	damage = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.floor_(JS.div(damage, 50)), 0, 997])
	damage = damage + 2
	if (((not (type == "???"))) and (source.hasType(type))):
		damage = damage + JS.floor_(JS.div(damage, 2))
	var _it1 = target.types
	var _i2 = 0
	while _i2 < _it1.size():
		var targetType = _it1[_i2]
		_i2 += 1
		var typeMod = this_.battle.dex.getEffectiveness(type, targetType)
		if (typeMod > 0):
			damage = damage * 20
			damage = JS.floor_(JS.div(damage, 10))
		if (typeMod < 0):
			damage = damage * 5
			damage = JS.floor_(JS.div(damage, 10))
	var totalTypeMod = target.runEffectiveness(move)
	if (totalTypeMod > 0):
		if not (suppressMessages):
			this_.battle.add("-supereffective", target)
	if (totalTypeMod < 0):
		if not (suppressMessages):
			this_.battle.add("-resisted", target)
	if JS.seq(damage, 0):
		return damage
	if (damage > 1):
		damage = damage * this_.battle.random(217, 256)
		damage = JS.floor_(JS.div(damage, 255))
	return JS.floor_(damage)

