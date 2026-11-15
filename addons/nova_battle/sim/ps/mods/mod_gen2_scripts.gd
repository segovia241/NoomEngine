class_name PSModGen2Scripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen2/scripts.ts.

static var Scripts: Dictionary = {
	"inherit": "gen3",
	"gen": 2,
	"pokemon": {"inherit": true, "getStat": JSFunction.new(PSModGen2Scripts._pokemon_getStat_1, true), "boostBy": JSFunction.new(PSModGen2Scripts._pokemon_boostBy_2, true)},
	"actions": {"inherit": true, "runMove": JSFunction.new(PSModGen2Scripts._actions_runMove_3, true), "tryMoveHit": JSFunction.new(PSModGen2Scripts._actions_tryMoveHit_4, true), "moveHit": JSFunction.new(PSModGen2Scripts._actions_moveHit_5, true), "getDamage": JSFunction.new(PSModGen2Scripts._actions_getDamage_6, true)},
}

static func _pokemon_getStat_1(this_, statName = null, unboosted = null, unmodified = null, fastReturn = null):
	if (statName == "hp"):
		JS.throw_error(JS.error("Please read `maxhp` directly", "Error"))
		return null
	var stat = JS.getp(this_.storedStats, statName)
	if not (unboosted):
		var boost = JS.getp(this_.boosts, statName)
		if (boost > 6):
			boost = 6
		if (boost < -6):
			boost = -6
		if (boost >= 0):
			var boostTable = [1, 1.5, 2, 2.5, 3, 3.5, 4]
			stat = JS.floor_((stat * JS.to_num(JS.getp(boostTable, boost))))
		else:
			var numerators = [100, 66, 50, 40, 33, 28, 25]
			stat = JS.floor_(JS.div((stat * JS.to_num(JS.getp(numerators, (-boost)))), 100))
	if ((JS.seq(this_.status, "par")) and ((statName == "spe"))):
		stat = JS.floor_(JS.div(stat, 4))
	if not (unmodified):
		if ((JS.seq(this_.status, "brn")) and ((statName == "atk"))):
			stat = JS.floor_(JS.div(stat, 2))
	stat = JS.call_fn(this_.battle.clampIntRange, this_.battle, [stat, 1, 999])
	if fastReturn:
		return stat
	if not (unboosted):
		if (((((statName == "def")) and (JS.truthy(JS.getp(this_.side.sideConditions, "reflect"))))) or ((((statName == "spd")) and (JS.truthy(JS.getp(this_.side.sideConditions, "lightscreen")))))):
			stat = stat * 2
	if ((((((JS.includes(["Cubone", "Marowak"], JS.getp(this_.baseSpecies, "name"))) and (JS.seq(this_.item, "thickclub")))) and ((statName == "atk")))) or ((((((JS.getp(this_.baseSpecies, "name") == "Pikachu")) and (JS.seq(this_.item, "lightball")))) and ((statName == "spa"))))):
		stat = stat * 2
	elif (((((JS.getp(this_.baseSpecies, "name") == "Ditto")) and (JS.seq(this_.item, "metalpowder")))) and (JS.includes(["def", "spd"], statName))):
		stat = JS.floor_((stat * 1.5))
	return stat

static func _pokemon_boostBy_2(this_, boost = null):
	var delta = 0
	var i = null
	for _k1 in JS.keys(boost):
		i = _k1
		delta = JS.getp(boost, i)
		if (((delta > 0)) and (JS.seq(this_.getStat(i, false, true), 999))):
			delta = 0
			continue
		JS.setp(this_.boosts, i, JS.getp(this_.boosts, i) + delta)
		if (JS.to_num(JS.getp(this_.boosts, i)) > 6):
			delta = delta - (JS.to_num(JS.getp(this_.boosts, i)) - 6)
			JS.setp(this_.boosts, i, 6)
		if (JS.to_num(JS.getp(this_.boosts, i)) < -6):
			delta = delta - (JS.to_num(JS.getp(this_.boosts, i)) - (-6))
			JS.setp(this_.boosts, i, -6)
	return delta

static func _actions_runMove_3(this_, moveOrMoveName = null, pokemon = null, targetLoc = null, options = null):
	var move = this_.dex.getActiveMove(moveOrMoveName)
	var target = this_.battle.getTarget(pokemon, move, targetLoc)
	if ((not (JS.truthy((null if JS.nullish(options) else JS.getp(options, "sourceEffect"))))) and ((not JS.seq(JS.getp(move, "id"), "struggle")))):
		var changedMove = this_.battle.runEvent("OverrideAction", pokemon, target, move)
		if ((JS.truthy(changedMove)) and ((not JS.seq(changedMove, true)))):
			move = this_.dex.getActiveMove(changedMove)
			target = this_.battle.getRandomTarget(pokemon, move)
	if ((not (target)) and ((not JS.seq(target, false)))):
		target = this_.battle.getRandomTarget(pokemon, move)
	this_.battle.setActiveMove(move, pokemon, target)
	if pokemon.moveThisTurn:
		this_.battle.debug((pokemon.fullname + " INCONSISTENT STATE, ALREADY MOVED: " + JS.string(pokemon.moveThisTurn)))
		this_.battle.clearActiveMove(true)
		return null
	if not (JS.truthy(this_.battle.runEvent("BeforeMove", pokemon, target, move))):
		this_.battle.runEvent("MoveAborted", pokemon, target, move)
		this_.battle.clearActiveMove(true)
		this_.battle.runEvent("AfterMoveSelf", pokemon, target, move)
		return null
	if JS.truthy(JS.getp(move, "beforeMoveCallback")):
		if JS.call_fn(JS.getp(move, "beforeMoveCallback"), this_.battle, [pokemon, target, move]):
			this_.battle.clearActiveMove(true)
			return null
	pokemon.lastDamage = 0
	var _t1 = pokemon.getLockedMove()
	var lockedMove = (_t1 if JS.truthy(_t1) else pokemon.getSemiLockedMove())
	if not (JS.truthy(lockedMove)):
		if ((not (JS.truthy(pokemon.deductPP(move, JS.NULL, target)))) and ((not JS.seq(JS.getp(move, "id"), "struggle")))):
			this_.battle.add("cant", pokemon, "nopp", move)
			this_.battle.clearActiveMove(true)
			return null
	pokemon.moveUsed(move)
	this_.battle.actions.useMove(move, pokemon, {"target": target, "sourceEffect": (null if JS.nullish(options) else JS.getp(options, "sourceEffect"))})
	this_.battle.singleEvent("AfterMove", move, JS.NULL, pokemon, target, move)
	if ((not (JS.getp(move, "selfSwitch"))) and (JS.truthy(JS.getp(pokemon.side.foe.active, 0).hp))):
		this_.battle.runEvent("AfterMoveSelf", pokemon, target, move)

static func _actions_tryMoveHit_4(this_, target = null, pokemon = null, move = null):
	var positiveBoostTable = [1, 1.33, 1.66, 2, 2.33, 2.66, 3]
	var negativeBoostTable = [1, 0.75, 0.6, 0.5, 0.43, 0.36, 0.33]
	var doSelfDestruct = true
	var damage = 0
	if ((JS.getp(move, "selfdestruct")) and (doSelfDestruct)):
		this_.battle.faint(pokemon, pokemon, move)
	var hitResult = this_.battle.singleEvent("PrepareHit", move, {}, target, pokemon, move)
	if not (JS.truthy(hitResult)):
		if JS.seq(hitResult, false):
			this_.battle.add("-fail", target)
		return false
	this_.battle.runEvent("PrepareHit", pokemon, target, move)
	if not (JS.truthy(this_.battle.singleEvent("Try", move, JS.NULL, pokemon, target, move))):
		return false
	if (((((((JS.getp(move, "target") == "all")) or ((JS.getp(move, "target") == "foeSide")))) or ((JS.getp(move, "target") == "allySide")))) or ((JS.getp(move, "target") == "allyTeam"))):
		if (JS.getp(move, "target") == "all"):
			hitResult = this_.battle.runEvent("TryHitField", target, pokemon, move)
		else:
			hitResult = this_.battle.runEvent("TryHitSide", target, pokemon, move)
		if not (JS.truthy(hitResult)):
			if JS.seq(hitResult, false):
				this_.battle.add("-fail", pokemon)
				this_.battle.attrLastMove("[still]")
			return false
		return this_.moveHit(target, pokemon, move)
	hitResult = this_.battle.runEvent("Invulnerability", target, pokemon, move)
	if JS.seq(hitResult, false):
		this_.battle.attrLastMove("[miss]")
		this_.battle.add("-miss", pokemon)
		return false
	if (JS.getp(move, "ignoreImmunity") == null):
		JS.setp(move, "ignoreImmunity", ((JS.getp(move, "category") == "Status")))
	if not (target.runImmunity(move, true)):
		return false
	hitResult = this_.battle.singleEvent("TryImmunity", move, {}, target, pokemon, move)
	if JS.seq(hitResult, false):
		this_.battle.add("-immune", target)
		return false
	hitResult = this_.battle.runEvent("TryHit", target, pokemon, move)
	if not (JS.truthy(hitResult)):
		if JS.seq(hitResult, false):
			this_.battle.add("-fail", target)
		return false
	if ((JS.getp(move, "ohko")) and ((JS.to_num(pokemon.level) < JS.to_num(target.level)))):
		this_.battle.add("-immune", target, "[ohko]")
		return false
	var accuracy = JS.getp(move, "accuracy")
	if JS.getp(move, "alwaysHit"):
		accuracy = true
	else:
		accuracy = this_.battle.runEvent("Accuracy", target, pokemon, move, accuracy)
	if (not JS.seq(accuracy, true)):
		accuracy = JS.floor_(JS.div((accuracy * 255), 100))
		if JS.getp(move, "ohko"):
			accuracy = accuracy + (((pokemon.level - target.level)) * 2)
			accuracy = JS.min_(accuracy, 255)
		if not (JS.getp(move, "ignoreAccuracy")):
			if (JS.to_num(JS.getp(pokemon.boosts, "accuracy")) > 0):
				accuracy = accuracy * JS.to_num(JS.getp(positiveBoostTable, JS.getp(pokemon.boosts, "accuracy")))
			else:
				accuracy = accuracy * JS.to_num(JS.getp(negativeBoostTable, (-JS.getp(pokemon.boosts, "accuracy"))))
		if not (JS.getp(move, "ignoreEvasion")):
			if (((JS.to_num(JS.getp(target.boosts, "evasion")) > 0)) and (not (JS.getp(move, "ignorePositiveEvasion")))):
				accuracy = accuracy * JS.to_num(JS.getp(negativeBoostTable, JS.getp(target.boosts, "evasion")))
			elif (JS.to_num(JS.getp(target.boosts, "evasion")) < 0):
				accuracy = accuracy * JS.to_num(JS.getp(positiveBoostTable, (-JS.getp(target.boosts, "evasion"))))
		accuracy = JS.min_(JS.floor_(accuracy), 255)
		accuracy = JS.max_(accuracy, 1)
	else:
		accuracy = this_.battle.runEvent("Accuracy", target, pokemon, move, accuracy)
	accuracy = this_.battle.runEvent("ModifyAccuracy", target, pokemon, move, accuracy)
	if (not JS.seq(accuracy, true)):
		accuracy = JS.max_(accuracy, 0)
	if JS.getp(move, "alwaysHit"):
		accuracy = true
	else:
		accuracy = this_.battle.runEvent("Accuracy", target, pokemon, move, accuracy)
	if (((((not JS.seq(accuracy, true))) and ((not JS.seq(accuracy, 255))))) and (not (this_.battle.randomChance(accuracy, 256)))):
		this_.battle.attrLastMove("[miss]")
		this_.battle.add("-miss", pokemon)
		damage = false
		return damage
	JS.setp(move, "totalDamage", 0)
	pokemon.lastDamage = 0
	if JS.truthy(JS.getp(move, "multihit")):
		var hits = JS.getp(move, "multihit")
		if (hits is Array):
			if ((JS.seq(JS.getp(hits, 0), 2)) and (JS.seq(JS.getp(hits, 1), 5))):
				hits = this_.battle.sample([2, 2, 2, 3, 3, 3, 4, 5])
			else:
				hits = this_.battle.random(JS.getp(hits, 0), JS.add(JS.getp(hits, 1), 1))
		hits = JS.floor_(hits)
		var nullDamage = true
		var moveDamage = null
		var isSleepUsable = (JS.getp(move, "sleepUsable") if (JS.getp(move, "sleepUsable")) else JS.getp(this_.dex.moves.get_(JS.getp(move, "sourceEffect")), "sleepUsable"))
		var i = null
		i = 0
		while (((((i < hits)) and (JS.truthy(target.hp)))) and (JS.truthy(pokemon.hp))):
			if ((JS.seq(pokemon.status, "slp")) and (not (isSleepUsable))):
				break
			JS.setp(move, "hit", (i + 1))
			JS.setp(move, "lastHit", JS.seq(JS.getp(move, "hit"), hits))
			moveDamage = this_.moveHit(target, pokemon, move)
			if JS.seq(moveDamage, false):
				break
			if ((nullDamage) and (((((JS.truthy(moveDamage)) or (JS.seq(moveDamage, 0)))) or ((moveDamage == null))))):
				nullDamage = false
			damage = ((moveDamage if JS.truthy(moveDamage) else 0))
			JS.setp(move, "totalDamage", JS.getp(move, "totalDamage") + damage)
			this_.battle.eachEvent("Update")
			i = i + 1
		if JS.seq(i, 0):
			return 1
		if nullDamage:
			damage = false
		this_.battle.add("-hitcount", target, i)
	else:
		damage = this_.moveHit(target, pokemon, move)
		JS.setp(move, "totalDamage", damage)
	if (not (JS.getp(move, "category") == "Status")):
		target.gotAttacked(move, damage, pokemon)
	if JS.getp(move, "ohko"):
		this_.battle.add("-ohko")
	this_.battle.singleEvent("AfterMoveSecondary", move, JS.NULL, target, pokemon, move)
	this_.battle.runEvent("AfterMoveSecondary", target, pokemon, move)
	if JS.truthy(JS.getp(move, "totalDamage")):
		this_.applyRecoilDamage(JS.getp(move, "totalDamage"), move, pokemon)
	return damage

static func _actions_moveHit_5(this_, target = null, pokemon = null, move = null, moveData = null, isSecondary = null, isSelf = null):
	var damage = null
	move = this_.dex.getActiveMove(move)
	if not (JS.truthy(moveData)):
		moveData = move
	var hitResult = true
	if (((JS.getp(move, "target") == "all")) and (not (isSelf))):
		hitResult = this_.battle.singleEvent("TryHitField", moveData, {}, target, pokemon, move)
	elif (((((JS.getp(move, "target") == "foeSide")) or ((JS.getp(move, "target") == "allySide")))) and (not (isSelf))):
		hitResult = this_.battle.singleEvent("TryHitSide", moveData, {}, ((target.side if target else JS.NULL)), pokemon, move)
	elif target:
		hitResult = this_.battle.singleEvent("TryHit", moveData, {}, target, pokemon, move)
	if not (JS.truthy(hitResult)):
		if JS.seq(hitResult, false):
			this_.battle.add("-fail", target)
		return false
	if ((((target) and (not (isSecondary)))) and (not (isSelf))):
		hitResult = this_.battle.runEvent("TryPrimaryHit", target, pokemon, moveData)
		if JS.seq(hitResult, 0):
			hitResult = true
			target = JS.NULL
	if ((((target) and (isSecondary))) and (not (JS.truthy(JS.getp(moveData, "self"))))):
		hitResult = true
	if not (JS.truthy(hitResult)):
		return false
	if target:
		var didSomething = false
		damage = this_.getDamage(pokemon, target, moveData)
		if ((((JS.truthy(damage)) or (JS.seq(damage, 0)))) and (not (target.fainted))):
			damage = this_.battle.damage(damage, target, pokemon, move)
			if not (((JS.truthy(damage)) or (JS.seq(damage, 0)))):
				this_.battle.debug("damage interrupted")
				return false
			didSomething = true
		if ((JS.seq(damage, false)) or (JS.is_null(damage))):
			if ((((JS.seq(damage, false)) and (not (isSecondary)))) and (not (isSelf))):
				this_.battle.add("-fail", target)
			this_.battle.debug("damage calculation interrupted")
			return false
		if ((JS.truthy(JS.getp(moveData, "boosts"))) and (not (target.fainted))):
			if ((((JS.seq(target, (null if JS.nullish(JS.getp(pokemon.volatiles, "lockon")) else JS.getp(JS.getp(pokemon.volatiles, "lockon"), "source")))) and (JS.truthy(target.isSemiInvulnerable())))) and (not (isSelf))):
				if not (isSecondary):
					this_.battle.add("-fail", target)
				return false
			hitResult = this_.battle.boost(JS.getp(moveData, "boosts"), target, pokemon, move)
			didSomething = (didSomething if (didSomething) else hitResult)
		if ((JS.truthy(JS.getp(moveData, "heal"))) and (not (target.fainted))):
			var d = target.heal(JS.round_(JS.div((target.maxhp * JS.to_num(JS.getp(JS.getp(moveData, "heal"), 0))), JS.getp(JS.getp(moveData, "heal"), 1))))
			if ((not (JS.truthy(d))) and ((not JS.seq(d, 0)))):
				this_.battle.add("-fail", target)
				this_.battle.debug("heal interrupted")
				return false
			this_.battle.add("-heal", target, target.getHealth)
			didSomething = true
		if JS.truthy(JS.getp(moveData, "status")):
			hitResult = target.trySetStatus(JS.getp(moveData, "status"), pokemon, move)
			if ((not (hitResult)) and (JS.truthy(JS.getp(move, "status")))):
				return hitResult
			didSomething = (didSomething if JS.truthy(didSomething) else hitResult)
		if JS.truthy(JS.getp(moveData, "forceStatus")):
			hitResult = target.setStatus(JS.getp(moveData, "forceStatus"), pokemon, move)
			didSomething = (didSomething if JS.truthy(didSomething) else hitResult)
		if JS.getp(moveData, "volatileStatus"):
			hitResult = target.addVolatile(JS.getp(moveData, "volatileStatus"), pokemon, move)
			didSomething = (didSomething if JS.truthy(didSomething) else hitResult)
		if JS.getp(moveData, "sideCondition"):
			hitResult = target.side.addSideCondition(JS.getp(moveData, "sideCondition"), pokemon, move)
			didSomething = (didSomething if JS.truthy(didSomething) else hitResult)
		if JS.truthy(JS.getp(moveData, "weather")):
			hitResult = this_.battle.field.setWeather(JS.getp(moveData, "weather"), pokemon, move)
			didSomething = (didSomething if JS.truthy(didSomething) else hitResult)
		if JS.getp(moveData, "pseudoWeather"):
			hitResult = this_.battle.field.addPseudoWeather(JS.getp(moveData, "pseudoWeather"), pokemon, move)
			didSomething = (didSomething if JS.truthy(didSomething) else hitResult)
		if JS.getp(moveData, "forceSwitch"):
			if JS.truthy(this_.battle.canSwitch(target.side)):
				didSomething = true
		if JS.getp(moveData, "selfSwitch"):
			if JS.truthy(this_.battle.canSwitch(pokemon.side)):
				didSomething = true
		hitResult = JS.NULL
		if (((JS.getp(move, "target") == "all")) and (not (isSelf))):
			if JS.truthy(JS.getp(moveData, "onHitField")):
				hitResult = this_.battle.singleEvent("HitField", moveData, {}, target, pokemon, move)
		elif (((((JS.getp(move, "target") == "foeSide")) or ((JS.getp(move, "target") == "allySide")))) and (not (isSelf))):
			if JS.truthy(JS.getp(moveData, "onHitSide")):
				hitResult = this_.battle.singleEvent("HitSide", moveData, {}, target.side, pokemon, move)
		else:
			if JS.truthy(JS.getp(moveData, "onHit")):
				hitResult = this_.battle.singleEvent("Hit", moveData, {}, target, pokemon, move)
			if ((not (isSelf)) and (not (isSecondary))):
				this_.battle.runEvent("Hit", target, pokemon, move)
			if JS.truthy(JS.getp(moveData, "onAfterHit")):
				hitResult = this_.battle.singleEvent("AfterHit", moveData, {}, target, pokemon, move)
		if ((((((not (JS.truthy(hitResult))) and (not (JS.truthy(didSomething))))) and (not (JS.truthy(JS.getp(moveData, "self")))))) and (not (JS.getp(moveData, "selfdestruct")))):
			if ((not (isSelf)) and (not (isSecondary))):
				if ((JS.seq(hitResult, false)) or (JS.seq(didSomething, false))):
					this_.battle.add("-fail", target)
			this_.battle.debug("move failed because it did nothing")
			return false
	if JS.truthy(JS.getp(moveData, "self")):
		if ((not (isSecondary)) and (JS.truthy(JS.getp(JS.getp(moveData, "self"), "boosts")))):
			this_.battle.random(100)
		this_.moveHit(pokemon, pokemon, move, JS.getp(moveData, "self"), isSecondary, true)
	if ((((JS.truthy((null if JS.nullish(target) else target.hp))) and (JS.truthy(JS.getp(moveData, "secondaries"))))) and (JS.truthy(this_.battle.runEvent("TrySecondaryHit", target, pokemon, moveData)))):
		var _it1 = JS.getp(moveData, "secondaries")
		var _i2 = 0
		while _i2 < _it1.size():
			var secondary = _it1[_i2]
			_i2 += 1
			if ((((JS.getp(secondary, "status")) and (JS.includes(["brn", "frz"], JS.getp(secondary, "status"))))) and (target.hasType(JS.getp(move, "type")))):
				this_.battle.debug((("Target immune to [" + JS.getp(secondary, "status")) + "]"))
				continue
			if ((((JS.seq(JS.getp(secondary, "volatileStatus"), "flinch")) and (JS.includes(["slp", "frz"], target.status)))) and (not (JS.getp(secondary, "kingsrock")))):
				this_.battle.debug("Cannot flinch a sleeping or frozen target")
				continue
			if ((not (JS.truthy(JS.getp(move, "multihit")))) or (JS.getp(move, "lastHit"))):
				var effectChance = JS.floor_(JS.div((((JS.getp(secondary, "chance") if JS.truthy(JS.getp(secondary, "chance")) else 100)) * 255), 100))
				if (((JS.type_of(JS.getp(secondary, "chance")) == "undefined")) or (this_.battle.randomChance(effectChance, 256))):
					this_.moveHit(target, pokemon, move, secondary, true, isSelf)
				elif JS.seq(effectChance, 255):
					this_.battle.hint("In Gen 2, moves with a 100% secondary effect chance will not trigger in 1/256 uses.")
	if ((((((((target) and ((JS.to_num(target.hp) > 0)))) and ((JS.to_num(pokemon.hp) > 0)))) and (JS.getp(moveData, "forceSwitch")))) and (JS.truthy(this_.battle.canSwitch(target.side)))):
		hitResult = this_.battle.runEvent("DragOut", target, pokemon, move)
		if JS.truthy(hitResult):
			this_.dragIn(target.side, target.position)
		elif JS.seq(hitResult, false):
			this_.battle.add("-fail", target)
	if ((((((JS.getp(move, "selfSwitch")) and (JS.truthy(pokemon.hp)))) and (not (JS.truthy(JS.getp(pokemon.volatiles, "commanded")))))) and (((JS.truthy(this_.battle.canSwitch(pokemon.side))) or (JS.seq(JS.getp(move, "id"), "revivalblessing"))))):
		pokemon.switchFlag = JS.getp(move, "id")
	return damage

static func _actions_getDamage_6(this_, source = null, target = null, move = null, suppressMessages = null):
	if (JS.type_of(move) == "string"):
		move = this_.dex.getActiveMove(move)
	elif (JS.type_of(move) == "number"):
		move = {"basePower": move, "type": "???", "category": "Physical", "willCrit": false, "flags": {}}
	if not (target.runImmunity(move, true)):
		return false
	if JS.getp(move, "ohko"):
		return target.maxhp
	if JS.truthy(JS.getp(move, "damageCallback")):
		return JS.call_fn(JS.getp(move, "damageCallback"), this_.battle, [source, target])
	if JS.seq(JS.getp(move, "damage"), "level"):
		return source.level
	if JS.truthy(JS.getp(move, "damage")):
		return JS.getp(move, "damage")
	JS.setp(move, "category", this_.battle.getCategory(move))
	if not (JS.getp(move, "type")):
		JS.setp(move, "type", "???")
	var type = JS.getp(move, "type")
	var basePower = JS.getp(move, "basePower")
	if JS.truthy(JS.getp(move, "basePowerCallback")):
		basePower = JS.call_fn(JS.getp(move, "basePowerCallback"), this_.battle, [source, target, move])
	if not (JS.truthy(basePower)):
		if JS.seq(basePower, 0):
			return null
		return basePower
	basePower = JS.call_fn(this_.battle.clampIntRange, this_.battle, [basePower, 1])
	var critRatio = this_.battle.runEvent("ModifyCritRatio", source, target, move, (JS.getp(move, "critRatio") if JS.truthy(JS.getp(move, "critRatio")) else 0))
	critRatio = JS.call_fn(this_.battle.clampIntRange, this_.battle, [critRatio, 0, 5])
	var critMult = [0, 17, 32, 64, 85, 128]
	var isCrit = (JS.getp(move, "willCrit") if (JS.getp(move, "willCrit")) else false)
	if (JS.type_of(JS.getp(move, "willCrit")) == "undefined"):
		if JS.truthy(critRatio):
			isCrit = (this_.battle.random(256) < JS.to_num(JS.getp(critMult, critRatio)))
	if ((isCrit) and (JS.truthy(this_.battle.runEvent("CriticalHit", target, JS.NULL, move)))):
		JS.setp(target.getMoveHitData(move), "crit", true)
	if JS.truthy(basePower):
		if JS.getp(move, "isConfusionSelfHit"):
			JS.setp(move, "type", JS.getp(move, "baseMoveType"))
			basePower = this_.battle.runEvent("BasePower", source, target, move, basePower, true)
			JS.setp(move, "type", "???")
		else:
			basePower = this_.battle.runEvent("BasePower", source, target, move, basePower, true)
		if ((JS.truthy(basePower)) and (JS.truthy(JS.getp(move, "basePowerModifier")))):
			basePower = basePower * JS.getp(move, "basePowerModifier")
	if not (JS.truthy(basePower)):
		return 0
	basePower = JS.call_fn(this_.battle.clampIntRange, this_.battle, [basePower, 1])
	var level = source.level
	if JS.truthy(JS.getp(move, "allies")):
		this_.battle.add("-activate", source, "move: Beat Up", ("[of] " + JS.getp(JS.getp(move, "allies"), 0).name))
		level = JS.getp(JS.getp(move, "allies"), 0).level
	var attacker = (target if JS.seq(JS.getp(move, "overrideOffensivePokemon"), "target") else source)
	var defender = (source if JS.seq(JS.getp(move, "overrideDefensivePokemon"), "source") else target)
	var isPhysical = (JS.getp(move, "category") == "Physical")
	var atkType = (JS.getp(move, "overrideOffensiveStat") if (JS.getp(move, "overrideOffensiveStat")) else (("atk" if isPhysical else "spa")))
	var defType = (JS.getp(move, "overrideDefensiveStat") if (JS.getp(move, "overrideDefensiveStat")) else (("def" if isPhysical else "spd")))
	var unboosted = false
	var noburndrop = false
	if isCrit:
		if not (suppressMessages):
			this_.battle.add("-crit", target)
		if (JS.to_num(JS.getp(attacker.boosts, atkType)) <= JS.to_num(JS.getp(defender.boosts, defType))):
			unboosted = true
			noburndrop = true
	var attack = attacker.getStat(atkType, unboosted, noburndrop)
	var defense = defender.getStat(defType, unboosted)
	if JS.truthy(JS.getp(move, "allies")):
		attack = JS.getp(JS.getp(JS.getp(JS.getp(move, "allies"), 0).species, "baseStats"), "atk")
		JS.getp(move, "allies").pop_front()
		defense = JS.getp(JS.getp(defender.species, "baseStats"), "def")
	if JS.getp(move, "ignoreOffensive"):
		this_.battle.debug("Negating (sp)atk boost/penalty.")
		attack = attacker.getStat(atkType, true, true)
	if JS.getp(move, "ignoreDefensive"):
		this_.battle.debug("Negating (sp)def boost/penalty.")
		defense = target.getStat(defType, true, true)
	if JS.seq(JS.getp(move, "id"), "present"):
		var typeIndexes = {"Normal": 0, "Fighting": 1, "Flying": 2, "Poison": 3, "Ground": 4, "Rock": 5, "Bug": 7, "Ghost": 8, "Steel": 9, "Fire": 20, "Water": 21, "Grass": 22, "Electric": 23, "Psychic": 24, "Ice": 25, "Dragon": 26, "Dark": 27}
		attack = 10
		var attackerLastType = JS.getp(JS.arr_slice(attacker.getTypes(), -1), 0)
		var defenderLastType = JS.getp(JS.arr_slice(defender.getTypes(), -1), 0)
		defense = (JS.getp(typeIndexes, attackerLastType) if JS.truthy(JS.getp(typeIndexes, attackerLastType)) else 1)
		level = (JS.getp(typeIndexes, defenderLastType) if JS.truthy(JS.getp(typeIndexes, defenderLastType)) else 1)
		this_.battle.hint("Gen 2 Present has a glitched damage calculation using the secondary types of the Pokemon for the Attacker's Level and Defender's Defense.", true)
	if (((attack >= 256)) or ((defense >= 256))):
		if (((attack >= 1024)) or ((defense >= 1024))):
			this_.battle.hint("In Gen 2, a stat will roll over to a small number if it is larger than 1024.")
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
	damage = JS.floor_(JS.div(damage, 50))
	if isCrit:
		damage = damage * 2
	damage = JS.floor_(this_.battle.runEvent("ModifyDamage", attacker, defender, move, damage))
	damage = JS.call_fn(this_.battle.clampIntRange, this_.battle, [damage, 1, 997])
	damage = damage + 2
	if (((((type == "Water")) and (this_.battle.field.isWeather("raindance")))) or ((((type == "Fire")) and (this_.battle.field.isWeather("sunnyday"))))):
		damage = JS.floor_((damage * 1.5))
	elif (((((((type == "Fire")) or (JS.seq(JS.getp(move, "id"), "solarbeam")))) and (this_.battle.field.isWeather("raindance")))) or ((((type == "Water")) and (this_.battle.field.isWeather("sunnyday"))))):
		damage = JS.floor_(JS.div(damage, 2))
	if (((not (type == "???"))) and (source.hasType(type))):
		damage = damage + JS.floor_(JS.div(damage, 2))
	var totalTypeMod = target.runEffectiveness(move)
	if (totalTypeMod > 0):
		if not (suppressMessages):
			this_.battle.add("-supereffective", target)
		damage = damage * 2
		if (totalTypeMod >= 2):
			damage = damage * 2
	if (totalTypeMod < 0):
		if not (suppressMessages):
			this_.battle.add("-resisted", target)
		damage = JS.floor_(JS.div(damage, 2))
		if (totalTypeMod <= -2):
			damage = JS.floor_(JS.div(damage, 2))
	if ((not (JS.getp(move, "noDamageVariance"))) and ((damage > 1))):
		damage = damage * this_.battle.random(217, 256)
		damage = JS.floor_(JS.div(damage, 255))
	if ((JS.truthy(basePower)) and (not (JS.truthy(JS.floor_(damage))))):
		return 1
	return damage

