class_name PSModGen3Scripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen3/scripts.ts.

static var Scripts: Dictionary = {
	"inherit": "gen4",
	"gen": 3,
	"init": JSFunction.new(PSModGen3Scripts._Scripts_init_1, true),
	"checkFainted": JSFunction.new(PSModGen3Scripts._Scripts_checkFainted_2, true),
	"pokemon": {"inherit": true, "getActionSpeed": JSFunction.new(PSModGen3Scripts._pokemon_getActionSpeed_3, true)},
	"actions": {"inherit": true, "modifyDamage": JSFunction.new(PSModGen3Scripts._actions_modifyDamage_4, true), "useMoveInner": JSFunction.new(PSModGen3Scripts._actions_useMoveInner_5, true), "tryMoveHit": JSFunction.new(PSModGen3Scripts._actions_tryMoveHit_6, true)},
}

static func _Scripts_init_1(this_):
	var specialTypes = ["Fire", "Water", "Grass", "Ice", "Electric", "Dark", "Psychic", "Dragon"]
	var newCategory = ""
	for _k1 in JS.keys(JS.getp(this_.data, "Moves")):
		var i = _k1
		if not (JS.truthy(JS.getp(JS.getp(this_.data, "Moves"), i))):
			print(JS.string(i))
		if (JS.getp(JS.getp(JS.getp(this_.data, "Moves"), i), "category") == "Status"):
			continue
		newCategory = ("Special" if JS.includes(specialTypes, JS.getp(JS.getp(JS.getp(this_.data, "Moves"), i), "type")) else "Physical")
		if (not JS.seq(newCategory, JS.getp(JS.getp(JS.getp(this_.data, "Moves"), i), "category"))):
			JS.setp(this_.modData("Moves", i), "category", newCategory)

static func _Scripts_checkFainted_2(this_):
	var _f1 = func(action = null):
		return JS.getp(action, "pokemon")
	var queuedSwitchOuts = JS.map(this_.queue.getSwitches(), _f1)
	var _f2 = func(side = null):
		return this_.canSwitch(side)
	var _f4 = func(side_2 = null):
		var _f3 = func(pokemon = null):
			return ((pokemon.fainted) and (not (JS.includes(queuedSwitchOuts, pokemon))))
		return JS.filter(side_2.active, _f3)
	var _f5 = func(candidates = null):
		return candidates.size()
	var candidatesBySide = JS.filter(JS.map(JS.filter(this_.sides, _f2), _f4), _f5)
	var onePerSide = JS.seq(candidatesBySide.size(), 1)
	var _it6 = candidatesBySide
	var _i7 = 0
	while _i7 < _it6.size():
		var candidates_2 = _it6[_i7]
		_i7 += 1
		var _it8 = candidates_2
		var _i9 = 0
		while _i9 < _it8.size():
			var pokemon_2 = _it8[_i9]
			_i9 += 1
			pokemon_2.status = "fnt"
			pokemon_2.switchFlag = true
			if onePerSide:
				break

static func _pokemon_getActionSpeed_3(this_):
	var speed = this_.getStat("spe", false, false)
	var trickRoomCheck = ((not this_.battle.field.getPseudoWeather("trickroom")) if JS.call_method(this_.battle.ruleTable, "has", ["twisteddimensionmod"]) else this_.battle.field.getPseudoWeather("trickroom"))
	if trickRoomCheck:
		speed = (-speed)
	if ((this_.battle.quickClawRoll) and (this_.hasItem("quickclaw"))):
		speed = 65535
	return speed

static func _actions_modifyDamage_4(this_, baseDamage = null, pokemon = null, target = null, move = null, suppressMessages = null):
	if suppressMessages == null:
		suppressMessages = false
	if not (JS.getp(move, "type")):
		JS.setp(move, "type", "???")
	var type = JS.getp(move, "type")
	if ((((((JS.seq(pokemon.status, "brn")) and (JS.truthy(baseDamage)))) and ((JS.getp(move, "category") == "Physical")))) and (not (pokemon.hasAbility("guts")))):
		baseDamage = this_.battle.modify(baseDamage, 0.5)
	baseDamage = this_.battle.runEvent("ModifyDamagePhase1", pokemon, target, move, baseDamage)
	if ((JS.getp(move, "spreadHit")) and ((JS.getp(move, "target") == "allAdjacentFoes"))):
		var spreadModifier = 0.5
		this_.battle.debug(("Spread modifier: " + JS.string(spreadModifier)))
		baseDamage = this_.battle.modify(baseDamage, spreadModifier)
	baseDamage = this_.battle.priorityEvent("WeatherModifyDamage", pokemon, target, move, baseDamage)
	if (((JS.getp(move, "category") == "Physical")) and (not (JS.truthy(JS.floor_(baseDamage))))):
		baseDamage = 1
	baseDamage = baseDamage + 2
	var isCrit = JS.getp(target.getMoveHitData(move), "crit")
	if isCrit:
		baseDamage = this_.battle.modify(baseDamage, (JS.getp(move, "critModifier") if JS.truthy(JS.getp(move, "critModifier")) else 2))
	baseDamage = JS.floor_(this_.battle.runEvent("ModifyDamagePhase2", pokemon, target, move, baseDamage))
	if (not (type == "???")):
		var stab = 1
		if ((JS.getp(move, "forceSTAB")) or (pokemon.hasType(type))):
			stab = 1.5
		stab = this_.battle.runEvent("ModifySTAB", pokemon, target, move, stab)
		baseDamage = this_.battle.modify(baseDamage, stab)
	var typeMod = target.runEffectiveness(move)
	typeMod = JS.call_fn(this_.battle.clampIntRange, this_.battle, [typeMod, -6, 6])
	JS.setp(target.getMoveHitData(move), "typeMod", typeMod)
	if (typeMod > 0):
		if not (suppressMessages):
			this_.battle.add("-supereffective", target)
		var i = 0
		while (i < typeMod):
			baseDamage = baseDamage * 2
			i = i + 1
	if (typeMod < 0):
		if not (suppressMessages):
			this_.battle.add("-resisted", target)
		var i_2 = 0
		while (i_2 > typeMod):
			baseDamage = JS.floor_(JS.div(baseDamage, 2))
			i_2 = i_2 - 1
	if ((isCrit) and (not (suppressMessages))):
		this_.battle.add("-crit", target)
	baseDamage = this_.battle.runEvent("ModifyDamage", pokemon, target, move, baseDamage)
	baseDamage = this_.battle.randomizer(baseDamage)
	if not (JS.truthy(JS.floor_(baseDamage))):
		return 1
	return JS.floor_(baseDamage)

static func _actions_useMoveInner_5(this_, moveOrMoveName = null, pokemon = null, options = null):
	var sourceEffect = (null if JS.nullish(options) else JS.getp(options, "sourceEffect"))
	var target = (null if JS.nullish(options) else JS.getp(options, "target"))
	if ((not (JS.truthy(sourceEffect))) and (JS.truthy(JS.getp(this_.battle.effect, "id")))):
		sourceEffect = this_.battle.effect
	if JS.seq((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "id")), "instruct"):
		sourceEffect = JS.NULL
	var move = this_.dex.getActiveMove(moveOrMoveName)
	pokemon.lastMoveUsed = move
	if JS.truthy(this_.battle.activeMove):
		JS.setp(move, "priority", JS.getp(this_.battle.activeMove, "priority"))
	var baseTarget = JS.getp(move, "target")
	if (target == null):
		target = this_.battle.getRandomTarget(pokemon, move)
	if (((JS.getp(move, "target") == "self")) or ((JS.getp(move, "target") == "allies"))):
		target = pokemon
	if JS.truthy(sourceEffect):
		JS.setp(move, "sourceEffect", JS.getp(sourceEffect, "id"))
		JS.setp(move, "ignoreAbility", false)
	var moveResult = false
	this_.battle.setActiveMove(move, pokemon, target)
	this_.battle.singleEvent("ModifyMove", move, JS.NULL, pokemon, target, move, move)
	if (not JS.seq(baseTarget, JS.getp(move, "target"))):
		target = this_.battle.getRandomTarget(pokemon, move)
	move = this_.battle.runEvent("ModifyMove", pokemon, target, move, move)
	if (not JS.seq(baseTarget, JS.getp(move, "target"))):
		target = this_.battle.getRandomTarget(pokemon, move)
	if ((not (JS.truthy(move))) or (pokemon.fainted)):
		return false
	var attrs = ""
	var movename = JS.getp(move, "name")
	if JS.seq(JS.getp(move, "id"), "hiddenpower"):
		movename = "Hidden Power"
	if JS.truthy(sourceEffect):
		attrs = attrs + ("|[from] " + JS.getp(sourceEffect, "fullname"))
	this_.battle.addMove("move", pokemon, movename, (JS.string(target) + attrs))
	if not (target):
		this_.battle.attrLastMove("[notarget]")
		this_.battle.add("-notarget", pokemon)
		return false
	var _t1 = pokemon.getMoveTargets(move, target)
	var targets = JS.getp(_t1, "targets")
	var pressureTargets = JS.getp(_t1, "pressureTargets")
	var callerMoveForPressure = (sourceEffect if ((JS.truthy(sourceEffect)) and (JS.truthy(JS.getp((sourceEffect), "pp")))) else JS.NULL)
	if ((not (JS.truthy(sourceEffect))) or (JS.truthy(callerMoveForPressure))):
		var extraPP = 0
		var _it2 = pressureTargets
		var _i3 = 0
		while _i3 < _it2.size():
			var source = _it2[_i3]
			_i3 += 1
			var ppDrop = this_.battle.runEvent("DeductPP", source, pokemon, move)
			if (not JS.seq(ppDrop, true)):
				extraPP = JS.add(extraPP, (ppDrop if JS.truthy(ppDrop) else 0))
		if (extraPP > 0):
			pokemon.deductPP((callerMoveForPressure if JS.truthy(callerMoveForPressure) else move), extraPP)
	if ((not (JS.truthy(this_.battle.singleEvent("TryMove", move, JS.NULL, pokemon, target, move)))) or (not (JS.truthy(this_.battle.runEvent("TryMove", pokemon, target, move))))):
		return false
	this_.battle.singleEvent("UseMoveMessage", move, JS.NULL, pokemon, target, move)
	if (JS.getp(move, "ignoreImmunity") == null):
		JS.setp(move, "ignoreImmunity", ((JS.getp(move, "category") == "Status")))
	if JS.seq(JS.getp(move, "selfdestruct"), "always"):
		this_.battle.faint(pokemon, pokemon, move)
	var damage = false
	if (((((((JS.getp(move, "target") == "all")) or ((JS.getp(move, "target") == "foeSide")))) or ((JS.getp(move, "target") == "allySide")))) or ((JS.getp(move, "target") == "allyTeam"))):
		damage = this_.tryMoveHit(target, pokemon, move)
		if JS.seq(damage, this_.battle.NOT_FAIL):
			pokemon.moveThisTurnResult = JS.NULL
		if ((((JS.truthy(damage)) or (JS.seq(damage, 0)))) or ((damage == null))):
			moveResult = true
	elif (((JS.getp(move, "target") == "allAdjacent")) or ((JS.getp(move, "target") == "allAdjacentFoes"))):
		if not (JS.truthy(targets.size())):
			this_.battle.attrLastMove("[notarget]")
			this_.battle.add("-notarget", pokemon)
			return false
		if (targets.size() > 1):
			JS.setp(move, "spreadHit", true)
		var hitSlots = []
		var _it4 = targets
		var _i5 = 0
		while _i5 < _it4.size():
			var source_2 = _it4[_i5]
			_i5 += 1
			var hitResult = this_.tryMoveHit(source_2, pokemon, move)
			if ((((JS.truthy(hitResult)) or (JS.seq(hitResult, 0)))) or ((hitResult == null))):
				moveResult = true
				hitSlots.append(source_2.getSlot())
			if JS.truthy(damage):
				damage = damage + (hitResult if JS.truthy(hitResult) else 0)
			else:
				if (((not JS.seq(damage, false))) or ((not JS.seq(hitResult, this_.battle.NOT_FAIL)))):
					damage = hitResult
			if JS.seq(damage, this_.battle.NOT_FAIL):
				pokemon.moveThisTurnResult = JS.NULL
		if JS.getp(move, "spreadHit"):
			this_.battle.attrLastMove(("[spread] " + JS.join(hitSlots, ",")))
	else:
		target = JS.getp(targets, 0)
		var lacksTarget = ((not (target)) or (target.fainted))
		if not (lacksTarget):
			if JS.includes(["adjacentFoe", "adjacentAlly", "normal", "randomNormal"], JS.getp(move, "target")):
				lacksTarget = (not target.isAdjacent(pokemon))
		if ((lacksTarget) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "futuremove"))))):
			this_.battle.attrLastMove("[notarget]")
			this_.battle.add("-notarget", pokemon)
			return false
		damage = this_.tryMoveHit(target, pokemon, move)
		if JS.seq(damage, this_.battle.NOT_FAIL):
			pokemon.moveThisTurnResult = JS.NULL
		if ((((JS.truthy(damage)) or (JS.seq(damage, 0)))) or ((damage == null))):
			moveResult = true
	if ((JS.truthy(JS.getp(move, "selfBoost"))) and (moveResult)):
		this_.moveHit(pokemon, pokemon, move, JS.getp(move, "selfBoost"), false, true)
	if not (JS.truthy(pokemon.hp)):
		this_.battle.faint(pokemon, pokemon, move)
	if not (moveResult):
		this_.battle.singleEvent("MoveFail", move, JS.NULL, target, pokemon, move)
		return false
	if not (this_.battle.suppressingSecondaries()):
		this_.battle.singleEvent("AfterMoveSecondarySelf", move, JS.NULL, pokemon, target, move)
		this_.battle.runEvent("AfterMoveSecondarySelf", pokemon, target, move)
	return true

static func _actions_tryMoveHit_6(this_, target = null, pokemon = null, move = null):
	this_.battle.setActiveMove(move, pokemon, target)
	var naturalImmunity = false
	var accPass = true
	var _t1 = this_.battle.singleEvent("PrepareHit", move, {}, target, pokemon, move)
	var hitResult = (this_.battle.runEvent("PrepareHit", pokemon, target, move) if JS.truthy(_t1) else _t1)
	if not (JS.truthy(hitResult)):
		if JS.seq(hitResult, false):
			this_.battle.add("-fail", pokemon)
			this_.battle.attrLastMove("[still]")
		return false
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
		if not (JS.getp(move, "spreadHit")):
			this_.battle.attrLastMove("[miss]")
		this_.battle.add("-miss", pokemon, target)
		return false
	if (JS.getp(move, "ignoreImmunity") == null):
		JS.setp(move, "ignoreImmunity", ((JS.getp(move, "category") == "Status")))
	if not (target.runImmunity(move)):
		naturalImmunity = true
	else:
		hitResult = this_.battle.singleEvent("TryImmunity", move, {}, target, pokemon, move)
		if JS.seq(hitResult, false):
			naturalImmunity = true
	var boostTable = [1, JS.div(4, 3), JS.div(5, 3), 2, JS.div(7, 3), JS.div(8, 3), 3]
	var accuracy = JS.getp(move, "accuracy")
	var boosts = {}
	var boost = null
	if (not JS.seq(accuracy, true)):
		if not (JS.getp(move, "ignoreAccuracy")):
			boosts = this_.battle.runEvent("ModifyBoost", pokemon, JS.NULL, JS.NULL, JS.merge([pokemon.boosts]))
			boost = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.getp(boosts, "accuracy"), -6, 6])
			if (boost > 0):
				accuracy = accuracy * JS.to_num(JS.getp(boostTable, boost))
			else:
				accuracy = JS.div(accuracy, JS.getp(boostTable, (-boost)))
		if not (JS.getp(move, "ignoreEvasion")):
			boosts = this_.battle.runEvent("ModifyBoost", target, JS.NULL, JS.NULL, JS.merge([target.boosts]))
			boost = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.getp(boosts, "evasion"), -6, 6])
			if (boost > 0):
				accuracy = JS.div(accuracy, JS.getp(boostTable, boost))
			elif (boost < 0):
				accuracy = accuracy * JS.to_num(JS.getp(boostTable, (-boost)))
	if JS.getp(move, "ohko"):
		if not (JS.truthy(target.isSemiInvulnerable())):
			accuracy = 30
			if (((JS.to_num(pokemon.level) >= JS.to_num(target.level))) and (((JS.seq(JS.getp(move, "ohko"), true)) or (not (target.hasType(JS.getp(move, "ohko"))))))):
				accuracy = accuracy + ((pokemon.level - target.level))
			else:
				this_.battle.add("-immune", target, "[ohko]")
				return false
	else:
		accuracy = this_.battle.runEvent("ModifyAccuracy", target, pokemon, move, accuracy)
	if JS.getp(move, "alwaysHit"):
		accuracy = true
	else:
		accuracy = this_.battle.runEvent("Accuracy", target, pokemon, move, accuracy)
	if (((not JS.seq(accuracy, true))) and (not (this_.battle.randomChance(accuracy, 100)))):
		accPass = false
	if accPass:
		hitResult = this_.battle.runEvent("TryHit", target, pokemon, move)
		if not (JS.truthy(hitResult)):
			if JS.seq(hitResult, false):
				this_.battle.add("-fail", pokemon)
				this_.battle.attrLastMove("[still]")
			return false
		elif naturalImmunity:
			this_.battle.add("-immune", target)
			return false
	else:
		if naturalImmunity:
			this_.battle.add("-immune", target)
		else:
			if not (JS.getp(move, "spreadHit")):
				this_.battle.attrLastMove("[miss]")
			this_.battle.add("-miss", pokemon, target)
		return false
	JS.setp(move, "totalDamage", 0)
	var damage = 0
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
			if ((JS.getp(move, "multiaccuracy")) and ((i > 0))):
				accuracy = JS.getp(move, "accuracy")
				if (not JS.seq(accuracy, true)):
					if not (JS.getp(move, "ignoreAccuracy")):
						boosts = this_.battle.runEvent("ModifyBoost", pokemon, JS.NULL, JS.NULL, JS.merge([pokemon.boosts]))
						boost = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.getp(boosts, "accuracy"), -6, 6])
						if (boost > 0):
							accuracy = accuracy * JS.to_num(JS.getp(boostTable, boost))
						else:
							accuracy = JS.div(accuracy, JS.getp(boostTable, (-boost)))
					if not (JS.getp(move, "ignoreEvasion")):
						boosts = this_.battle.runEvent("ModifyBoost", target, JS.NULL, JS.NULL, JS.merge([target.boosts]))
						boost = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.getp(boosts, "evasion"), -6, 6])
						if (boost > 0):
							accuracy = JS.div(accuracy, JS.getp(boostTable, boost))
						elif (boost < 0):
							accuracy = accuracy * JS.to_num(JS.getp(boostTable, (-boost)))
				accuracy = this_.battle.runEvent("ModifyAccuracy", target, pokemon, move, accuracy)
				if not (JS.getp(move, "alwaysHit")):
					accuracy = this_.battle.runEvent("Accuracy", target, pokemon, move, accuracy)
					if (((not JS.seq(accuracy, true))) and (not (this_.battle.randomChance(accuracy, 100)))):
						break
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
			return false
		if nullDamage:
			damage = false
		this_.battle.add("-hitcount", target, i)
	else:
		damage = this_.moveHit(target, pokemon, move)
		JS.setp(move, "totalDamage", damage)
	if JS.truthy(JS.getp(move, "totalDamage")):
		this_.applyRecoilDamage(JS.getp(move, "totalDamage"), move, pokemon)
	if ((target) and ((not JS.seq(pokemon, target)))):
		target.gotAttacked(move, damage, pokemon)
	if ((JS.getp(move, "ohko")) and (not (JS.truthy(target.hp)))):
		this_.battle.add("-ohko")
	if ((not (JS.truthy(damage))) and ((not JS.seq(damage, 0)))):
		return damage
	this_.battle.eachEvent("Update")
	if target:
		this_.battle.singleEvent("AfterMoveSecondary", move, JS.NULL, target, pokemon, move)
		this_.battle.runEvent("AfterMoveSecondary", target, pokemon, move)
	return damage

