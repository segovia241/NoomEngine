class_name PSModGen1Scripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen1/scripts.ts.

static var SKIP_LASTDAMAGE = null
static var TWO_TURN_MOVES = null
static var Scripts: Dictionary = {
	"inherit": "gen2",
	"gen": 1,
	"init": JSFunction.new(PSModGen1Scripts._Scripts_init_1, true),
	"pokemon": {"inherit": true, "deductPP": JSFunction.new(PSModGen1Scripts._pokemon_deductPP_2, true), "getStat": JSFunction.new(PSModGen1Scripts._pokemon_getStat_3, true), "modifyStat": JSFunction.new(PSModGen1Scripts._pokemon_modifyStat_4, true), "boostBy": JSFunction.new(PSModGen1Scripts._pokemon_boostBy_5, true), "clearBoosts": JSFunction.new(PSModGen1Scripts._pokemon_clearBoosts_6, true)},
	"actions": {"inherit": true, "runMove": JSFunction.new(PSModGen1Scripts._actions_runMove_7, true), "useMove": JSFunction.new(PSModGen1Scripts._actions_useMove_8, true), "useMoveInner": JSFunction.new(PSModGen1Scripts._actions_useMoveInner_9, true), "tryMoveHit": JSFunction.new(PSModGen1Scripts._actions_tryMoveHit_10, true), "moveHit": JSFunction.new(PSModGen1Scripts._actions_moveHit_11, true), "getDamage": JSFunction.new(PSModGen1Scripts._actions_getDamage_12, true)},
	"boost": JSFunction.new(PSModGen1Scripts._Scripts_boost_13, true),
}

static func _static_init() -> void:
	SKIP_LASTDAMAGE = JSSet.new(["confuseray", "conversion", "counter", "focusenergy", "glare", "haze", "leechseed", "lightscreen", "mimic", "mist", "poisongas", "poisonpowder", "recover", "reflect", "rest", "softboiled", "splash", "stunspore", "substitute", "supersonic", "teleport", "thunderwave", "toxic", "transform"])
	TWO_TURN_MOVES = ["dig", "fly", "razorwind", "skullbash", "skyattack", "solarbeam"]

static func _Scripts_init_1(this_):
	for _k1 in JS.keys(JS.getp(this_.data, "Pokedex")):
		var i = _k1
		var poke = this_.modData("Pokedex", i)
		JS.setp(poke, "gender", "N")
		JS.setp(poke, "eggGroups", JS.NULL)

static func _pokemon_deductPP_2(this_, move = null, amount = null):
	var ppData = this_.getMoveSlot(this_.side.lastSelectedMoveSlot)
	if not (JS.truthy(ppData)):
		return 0
	JS.setp(ppData, "used", true)
	if not (JS.truthy(amount)):
		amount = 1
	JS.setp(ppData, "pp", JS.getp(ppData, "pp") - amount)
	if (JS.to_num(JS.getp(ppData, "pp")) < 0):
		this_.battle.hint("In Gen 1, if a Pokémon is forced to use a move with 0 PP, the move will underflow to have 63 PP.", null, this_.side)
	JS.setp(ppData, "pp", JS.call_fn(this_.battle.trunc, this_.battle, [JS.getp(ppData, "pp"), 6]))
	if ((JS.getp(ppData, "virtual")) and (not (this_.transformed))):
		JS.setp(JS.getp(this_.baseMoveSlots, this_.side.lastSelectedMoveSlot), "pp", JS.getp(ppData, "pp"))
	return amount

static func _pokemon_getStat_3(this_, statName = null, unmodified = null):
	if (statName == "hp"):
		JS.throw_error(JS.error("Please read `maxhp` directly", "Error"))
		return null
	if unmodified:
		return JS.getp(this_.baseStoredStats, statName)
	return JS.getp(this_.modifiedStats, statName)

static func _pokemon_modifyStat_4(this_, statName = null, modifier = null):
	if not (JS.has_key(this_.storedStats, statName)):
		JS.throw_error(JS.error("Invalid `statName` passed to `modifyStat`", "Error"))
		return null
	var modifiedStats = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.floor_((JS.to_num(JS.getp(this_.modifiedStats, statName)) * modifier)), 1])
	JS.setp(this_.modifiedStats, statName, modifiedStats)

static func _pokemon_boostBy_5(this_, boost = null):
	var changed = false
	var i = null
	for _k1 in JS.keys(boost):
		i = _k1
		var delta = JS.getp(boost, i)
		if (delta == null):
			continue
		if (((delta > 0)) and ((JS.to_num(JS.getp(this_.boosts, i)) >= 6))):
			continue
		if (((delta < 0)) and ((JS.to_num(JS.getp(this_.boosts, i)) <= -6))):
			continue
		if (((i == "evasion")) or ((i == "accuracy"))):
			JS.setp(this_.boosts, i, JS.getp(this_.boosts, i) + delta)
			if (JS.to_num(JS.getp(this_.boosts, i)) > 6):
				JS.setp(this_.boosts, i, 6)
			if (JS.to_num(JS.getp(this_.boosts, i)) < -6):
				JS.setp(this_.boosts, i, -6)
			changed = true
			continue
		if (delta > 0):
			if JS.seq(JS.getp(this_.modifiedStats, i), 999):
				JS.setp(this_.boosts, i, JS.getp(this_.boosts, i) + delta)
				if (JS.to_num(JS.getp(this_.boosts, i)) > 6):
					JS.setp(this_.boosts, i, 6)
				JS.setp(this_.boosts, i, JS.to_num(JS.getp(this_.boosts, i)) - 1)
				changed = 0
			else:
				JS.setp(this_.boosts, i, JS.getp(this_.boosts, i) + delta)
				if (JS.to_num(JS.getp(this_.boosts, i)) > 6):
					JS.setp(this_.boosts, i, 6)
				changed = true
		if (delta < 0):
			if JS.seq(JS.getp(this_.modifiedStats, i), 1):
				JS.setp(this_.boosts, i, JS.getp(this_.boosts, i) + delta)
				if (JS.to_num(JS.getp(this_.boosts, i)) < -6):
					JS.setp(this_.boosts, i, -6)
				JS.setp(this_.boosts, i, JS.to_num(JS.getp(this_.boosts, i)) + 1)
				changed = 0
			else:
				JS.setp(this_.boosts, i, JS.getp(this_.boosts, i) + delta)
				if (JS.to_num(JS.getp(this_.boosts, i)) < -6):
					JS.setp(this_.boosts, i, -6)
				changed = true
		if JS.truthy(changed):
			JS.setp(this_.modifiedStats, i, JS.getp(this_.storedStats, i))
			if (JS.to_num(JS.getp(this_.boosts, i)) >= 0):
				JS.call_fn(this_.modifyStat, this_, [i, JS.getp([1, 1.5, 2, 2.5, 3, 3.5, 4], JS.getp(this_.boosts, i))])
			else:
				JS.call_fn(this_.modifyStat, this_, [i, JS.div(JS.getp([100, 66, 50, 40, 33, 28, 25], (-JS.to_num(JS.getp(this_.boosts, i)))), 100)])
			if (((delta > 0)) and ((JS.to_num(JS.getp(this_.modifiedStats, i)) > 999))):
				JS.setp(this_.modifiedStats, i, 999)
	return changed

static func _pokemon_clearBoosts_6(this_):
	var i = null
	for _k1 in JS.keys(this_.boosts):
		i = _k1
		JS.setp(this_.boosts, i, 0)
		if (((i == "evasion")) or ((i == "accuracy"))):
			continue
		JS.setp(this_.modifiedStats, i, JS.getp(this_.storedStats, i))

static func _actions_runMove_7(this_, moveOrMoveName = null, pokemon = null, targetLoc = null, options = null):
	var sourceEffect = (null if JS.nullish(options) else JS.getp(options, "sourceEffect"))
	var target = this_.battle.getTarget(pokemon, moveOrMoveName, targetLoc)
	var move = [this_.battle.dex.getActiveMove(moveOrMoveName)]
	if (not JS.seq(JS.getp(move[0], "id"), "struggle")):
		var changedMove = this_.battle.runEvent("OverrideAction", pokemon, target, move[0])
		if ((JS.truthy(changedMove)) and ((not JS.seq(changedMove, true)))):
			move[0] = this_.battle.dex.getActiveMove(changedMove)
	var _f1 = func():
		this_.battle.clearActiveMove(true)
		this_.battle.runEvent("AfterMoveSelf", pokemon, target, move[0])
	var abortMove = _f1
	if JS.seq(JS.getp(move[0], "id"), "cannotmove"):
		if JS.seq(pokemon.status, "slp"):
			this_.battle.hint(("In Gen 1, if a Pokémon spends a turn partially trapped and switches to a Pokémon that is asleep, " + "the sleep counter will not decrease until you select a move with a different Pokémon."))
		elif JS.truthy(pokemon.getLockedMove()):
			this_.battle.hint(("In Gen 1, when Haze cures the sleep/freeze status of a Pokémon during a multi-turn move, " + "that Pokémon will become soft-locked."))
		elif JS.truthy(pokemon.getSemiLockedMove()):
			this_.battle.hint(("In Gen 1, when Haze cures the sleep/freeze status of a Pokémon during Bide, " + "the move execution will never resolve."))
		JS.invoke(abortMove, [])
		return null
	if (null if JS.nullish(target) else target.subFainted):
		target.subFainted = JS.NULL
	this_.battle.setActiveMove(move[0], pokemon, target)
	if ((pokemon.moveThisTurn) or (not (JS.truthy(this_.battle.runEvent("BeforeMove", pokemon, target, move[0]))))):
		JS.invoke(abortMove, [])
		return null
	if (null if JS.nullish(JS.getp(move[0], "beforeMoveCallback")) else JS.call_fn(JS.getp(move[0], "beforeMoveCallback"), this_.battle, [pokemon, target, move[0]])):
		JS.invoke(abortMove, [])
		return null
	if (not JS.seq(JS.getp(move[0], "id"), "struggle")):
		var _t2 = pokemon.getLockedMove()
		var lockedMove = (_t2 if JS.truthy(_t2) else pokemon.getSemiLockedMove())
		if JS.truthy(lockedMove):
			sourceEffect = move[0]
		if ((((not (JS.truthy(lockedMove))) and (not (JS.includes(PSModGen1Scripts.TWO_TURN_MOVES, JS.getp(move[0], "id")))))) or (JS.truthy(JS.getp(pokemon.volatiles, "twoturnmove")))):
			var moveSlot = pokemon.getMoveSlot(pokemon.side.lastSelectedMoveSlot)
			if JS.truthy(moveSlot):
				pokemon.deductPP(JS.getp(moveSlot, "id"), JS.NULL, target)
		if ((not (JS.truthy(lockedMove))) and ((not JS.seq(JS.getp(move[0], "id"), pokemon.side.lastEnemySelectedMove)))):
			this_.battle.hint("Desync Clause Mod activated!")
			this_.battle.debug("Desync Clause Mod", JS.getp(move[0], "id"), pokemon.side.lastEnemySelectedMove)
			this_.battle.hint(("In Gen 1, if both players would see the same Pokémon using different moves, " + "the Pokemon defaults to the move shown from the perspective of the player controlling that Pokémon."))
	if JS.seq(JS.getp(move[0], "id"), "nomove"):
		this_.battle.hint(("In Gen 1, if a Pokémon is thawed from freeze and no move has been selected yet, " + "the Pokémon will use a move with Fissure's animation, 102 base power, ??? type, Special category, and around 31.6% accuracy."))
		move[0] = JS.assign(this_.battle.dex.getActiveMove("fissure"), {"basePower": 102, "ohko": false, "flags": {}, "type": "???", "category": "Special", "accuracy": JS.div((100 * 81), 256), "pp": 10})
	this_.useMove(move[0], pokemon, {"target": target, "sourceEffect": sourceEffect})

static func _actions_useMove_8(this_, moveOrMoveName = null, pokemon = null, options = null):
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
	if ((JS.seq((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "id")), "metronome")) or (JS.seq((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "id")), "mirrormove"))):
		if JS.includes(PSModGen1Scripts.TWO_TURN_MOVES, JS.getp(move, "id")):
			var moveSlot = pokemon.getMoveSlot(pokemon.side.lastSelectedMoveSlot)
			if JS.truthy(moveSlot):
				pokemon.deductPP(JS.getp(moveSlot, "id"), -1, target)
		if ((pokemon.transformed) and ((JS.to_num(pokemon.side.lastSelectedMoveSlot) < pokemon.baseMoveSlots.size()))):
			JS.setp(JS.getp(pokemon.baseMoveSlots, pokemon.side.lastSelectedMoveSlot), "pp", JS.getp(JS.getp(pokemon.baseMoveSlots, pokemon.side.lastSelectedMoveSlot), "pp") + 1)
			JS.setp(JS.getp(pokemon.baseMoveSlots, pokemon.side.lastSelectedMoveSlot), "pp", JS.mod(JS.getp(JS.getp(pokemon.baseMoveSlots, pokemon.side.lastSelectedMoveSlot), "pp"), 64))
	this_.battle.singleEvent("ModifyMove", move, JS.NULL, pokemon, target, move, move)
	if (not JS.seq(JS.getp(baseMove, "target"), JS.getp(move, "target"))):
		target = this_.battle.getRandomTarget(pokemon, move)
	move = this_.battle.runEvent("ModifyMove", pokemon, target, move, move)
	if (not JS.seq(JS.getp(baseMove, "target"), JS.getp(move, "target"))):
		target = this_.battle.getRandomTarget(pokemon, move)
	pokemon.side.lastMove = move
	pokemon.side.lastEnemyMove = move
	if ((not (JS.includes(PSModGen1Scripts.TWO_TURN_MOVES, JS.getp(move, "id")))) or (JS.truthy(JS.getp(pokemon.volatiles, "twoturnmove")))):
		pokemon.moveUsed(move)
	var moveResult = this_.useMoveInner(moveOrMoveName, pokemon, {"target": target, "sourceEffect": sourceEffect})
	if (not JS.seq(JS.getp(move, "id"), "metronome")):
		if (((not JS.seq(JS.getp(move, "id"), "mirrormove"))) or (((not (JS.truthy((null if JS.nullish(JS.getp(pokemon.side.foe.active, 0)) else JS.getp(pokemon.side.foe.active, 0).lastMove)))) or (JS.seq((null if JS.nullish(JS.getp(pokemon.side.foe.active, 0).lastMove) else JS.getp(JS.getp(pokemon.side.foe.active, 0).lastMove, "id")), "mirrormove"))))):
			this_.battle.runEvent("AfterMove", pokemon, target, move)
			if ((not (target)) or ((JS.to_num(target.hp) > 0))):
				this_.battle.runEvent("AfterMoveSelf", pokemon, target, move)
	return moveResult

static func _actions_useMoveInner_9(this_, moveOrMoveName = null, pokemon = null, options = null):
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
	if not (PSModGen1Scripts.SKIP_LASTDAMAGE.has(JS.getp(move, "id"))):
		this_.battle.lastDamage = 0
	damage = this_.tryMoveHit(target, pokemon, move)
	if (((((JS.to_num(JS.getp(target.boosts, "atk")) < 6)) and (((JS.getp(move, "selfdestruct")) or (JS.seq(JS.getp(move, "id"), "disable")))))) and (JS.truthy(JS.getp(target.volatiles, "rage")))):
		this_.battle.boost({"atk": 1}, target, pokemon, this_.dex.conditions.get_("rage"))
		this_.battle.hint((("In Gen 1, using " + JS.getp(move, "name") + " causes the target to build Rage, ") + "even if it misses or fails"), true)
	if JS.seq(damage, false):
		this_.battle.singleEvent("MoveFail", move, JS.NULL, target, pokemon, move)
		return true
	this_.battle.singleEvent("AfterMoveSecondarySelf", move, JS.NULL, pokemon, target, move)
	this_.battle.runEvent("AfterMoveSecondarySelf", pokemon, target, move)
	return true

static func _actions_tryMoveHit_10(this_, target = null, pokemon = null, move = null):
	var damage = 0
	if JS.seq((null if JS.nullish(move) else (null if JS.nullish(JS.getp(move, "self")) else JS.getp(JS.getp(move, "self"), "volatileStatus"))), "lockedmove"):
		if JS.truthy(JS.getp(pokemon.volatiles, "lockedmove")):
			JS.setp(JS.getp(pokemon.volatiles, "lockedmove"), "time", JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "lockedmove"), "time")) - 1)
			if not (JS.truthy(JS.getp(JS.getp(pokemon.volatiles, "lockedmove"), "time"))):
				JS.del(pokemon.volatiles, "confusion")
				pokemon.addVolatile("confusion", pokemon, this_.dex.conditions.get_("lockedmove"))
		else:
			pokemon.addVolatile("lockedmove", pokemon, move)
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
	if ((JS.seq(JS.getp(move, "status"), "slp")) and (JS.truthy((null if JS.nullish(target) else JS.getp(target.volatiles, "mustrecharge"))))):
		accuracy = true
	if JS.getp(move, "ohko"):
		if (target.getStat("spe") > pokemon.getStat("spe")):
			this_.battle.add("-immune", target, "[ohko]")
			return false
	var boostTable = [25, 28, 33, 40, 50, 66, 100, 150, 200, 250, 300, 350, 400]
	if (not JS.seq(accuracy, true)):
		accuracy = JS.floor_(JS.div((accuracy * 255), 100))
		if JS.truthy(JS.getp(pokemon.volatiles, "lockedmove")):
			accuracy = JS.getp(JS.getp(pokemon.volatiles, "lockedmove"), "accuracy")
		if JS.truthy(JS.getp(pokemon.volatiles, "rage")):
			accuracy = JS.getp(JS.getp(pokemon.volatiles, "rage"), "accuracy")
		if (not JS.seq(accuracy, true)):
			if not (JS.getp(move, "ignoreAccuracy")):
				accuracy = JS.floor_((accuracy * (JS.div(JS.getp(boostTable, (JS.getp(pokemon.boosts, "accuracy") + 6)), 100))))
			if not (JS.getp(move, "ignoreEvasion")):
				accuracy = JS.floor_((accuracy * (JS.div(JS.getp(boostTable, ((-JS.getp(target.boosts, "evasion")) + 6)), 100))))
			accuracy = JS.call_fn(this_.battle.clampIntRange, this_.battle, [accuracy, 1, 255])
		if JS.truthy(JS.getp(pokemon.volatiles, "lockedmove")):
			JS.setp(JS.getp(pokemon.volatiles, "lockedmove"), "accuracy", accuracy)
		if JS.truthy(JS.getp(pokemon.volatiles, "rage")):
			JS.setp(JS.getp(pokemon.volatiles, "rage"), "accuracy", accuracy)
	accuracy = this_.battle.runEvent("Accuracy", target, pokemon, move, accuracy)
	if (((JS.getp(move, "target") == "self")) and ((not JS.seq(accuracy, true)))):
		accuracy = accuracy + 1
	if (((not JS.seq(accuracy, true))) and (not (this_.battle.randomChance(accuracy, 256)))):
		this_.battle.attrLastMove("[miss]")
		this_.battle.add("-miss", pokemon)
		if JS.seq(accuracy, 255):
			this_.battle.hint("In Gen 1, moves with 100% accuracy can still miss 1/256 of the time.")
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
		if not (target.subFainted):
			this_.battle.faint(pokemon, pokemon, move)
		else:
			this_.battle.hint(("In Gen 1, the user of " + JS.getp(move, "name") + " will not take damage if it breaks a Substitute."))
	if JS.seq(damage, false):
		JS.del(pokemon.volatiles, "partialtrappinglock")
		return false
	if JS.getp(move, "ohko"):
		this_.battle.add("-ohko")
	this_.battle.singleEvent("AfterMoveSecondary", move, JS.NULL, target, pokemon, move)
	this_.battle.runEvent("AfterMoveSecondary", target, pokemon, move)
	return damage

static func _actions_moveHit_11(this_, target = null, pokemon = null, move = null, moveData = null, isSecondary = null, isSelf = null):
	var damage = 0
	if ((not (isSecondary)) and (not (isSelf))):
		this_.battle.setActiveMove(move, pokemon, target)
	var hitResult = true
	if not (JS.truthy(moveData)):
		moveData = move
	if (JS.getp(move, "ignoreImmunity") == null):
		JS.setp(move, "ignoreImmunity", ((JS.getp(move, "category") == "Status")))
	var targetSub = (JS.getp(target.volatiles, "substitute") if target else false)
	var targetHadSub = ((((((not JS.is_null(targetSub))) and ((not JS.seq(targetSub, false))))) and ((not (JS.type_of(targetSub) == "undefined")))))
	var targetHasSub = null
	if target:
		hitResult = this_.battle.singleEvent("TryHit", moveData, {}, target, pokemon, move)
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
			targetHasSub = (not not (JS.truthy((null if JS.nullish(target) else JS.getp(target.volatiles, "substitute")))))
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
			if JS.truthy(damage):
				this_.applyRecoilDamage(damage, move, pokemon)
			if not (((JS.truthy(damage)) or (JS.seq(damage, 0)))):
				return false
			didSomething = true
		elif ((JS.seq(damage, false)) and ((JS.type_of(hitResult) == "undefined"))):
			this_.battle.add("-fail", target)
		if ((JS.seq(damage, false)) or (JS.is_null(damage))):
			return false
		if ((JS.truthy(JS.getp(moveData, "boosts"))) and (JS.truthy(target.hp))):
			var willBoost = this_.battle.boost(JS.getp(moveData, "boosts"), target, pokemon, move)
			if not (JS.truthy(willBoost)):
				this_.battle.add("-fail", target)
				return false
			didSomething = true
			if JS.truthy(JS.getp(pokemon.side.foe.active, 0).status):
				if JS.seq(JS.getp(pokemon.side.foe.active, 0).status, "par"):
					JS.call_fn(JS.getp(pokemon.side.foe.active, 0).modifyStat, JS.getp(pokemon.side.foe.active, 0), ["spe", 0.25])
				if JS.seq(JS.getp(pokemon.side.foe.active, 0).status, "brn"):
					JS.call_fn(JS.getp(pokemon.side.foe.active, 0).modifyStat, JS.getp(pokemon.side.foe.active, 0), ["atk", 0.5])
		if ((JS.truthy(JS.getp(moveData, "heal"))) and (not (target.fainted))):
			var d = target.heal(JS.floor_(JS.div((target.maxhp * JS.to_num(JS.getp(JS.getp(moveData, "heal"), 0))), JS.getp(JS.getp(moveData, "heal"), 1))))
			if not (JS.truthy(d)):
				this_.battle.add("-fail", target)
				return false
			this_.battle.add("-heal", target, target.getHealth)
			didSomething = true
		if JS.truthy(JS.getp(moveData, "status")):
			if ((JS.seq(JS.getp(moveData, "status"), "slp")) and (JS.truthy(JS.getp(target.volatiles, "mustrecharge")))):
				if target.setStatus(JS.getp(moveData, "status"), pokemon, move):
					target.removeVolatile("mustrecharge")
					this_.battle.hint(("In Gen 1, if a Pokémon that has just used Hyper Beam and has yet to recharge is targeted with a sleep inducing move, " + "any other status it may already have will be ignored and sleep will be induced regardless."))
			elif not (JS.truthy(target.status)):
				if target.setStatus(JS.getp(moveData, "status"), pokemon, move):
					if JS.seq(JS.getp(moveData, "status"), "brn"):
						JS.call_fn(target.modifyStat, target, ["atk", 0.5])
					if JS.seq(JS.getp(moveData, "status"), "par"):
						JS.call_fn(target.modifyStat, target, ["spe", 0.25])
			elif not (isSecondary):
				if JS.seq(target.status, JS.getp(moveData, "status")):
					this_.battle.add("-fail", target, target.status)
				else:
					this_.battle.add("-fail", target)
			didSomething = true
		if JS.truthy(JS.getp(moveData, "forceStatus")):
			if target.setStatus(JS.getp(moveData, "forceStatus"), pokemon, move):
				if JS.seq(JS.getp(moveData, "forceStatus"), "brn"):
					JS.call_fn(target.modifyStat, target, ["atk", 0.5])
				if JS.seq(JS.getp(moveData, "forceStatus"), "par"):
					JS.call_fn(target.modifyStat, target, ["spe", 0.25])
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
	if (targetHasSub == null):
		targetHasSub = (not not (JS.truthy((null if JS.nullish(target) else JS.getp(target.volatiles, "substitute")))))
	var doSelf = ((((targetHadSub) and (targetHasSub))) or (not (targetHadSub)))
	if ((((JS.truthy(JS.getp(moveData, "self"))) and ((not JS.seq(JS.getp(JS.getp(moveData, "self"), "volatileStatus"), "lockedmove"))))) and (((doSelf) or (JS.seq(JS.getp(JS.getp(moveData, "self"), "volatileStatus"), "partialtrappinglock"))))):
		this_.moveHit(pokemon, pokemon, move, JS.getp(moveData, "self"), isSecondary, true)
	if ((((JS.truthy(JS.getp(moveData, "secondaries"))) and (target))) and ((JS.to_num(target.hp) > 0))):
		var _it1 = JS.getp(moveData, "secondaries")
		var _i2 = 0
		while _i2 < _it1.size():
			var secondary = _it1[_i2]
			_i2 += 1
			if ((not (JS.truthy(JS.getp(move, "multihit")))) or (JS.getp(move, "lastHit"))):
				if not (((((JS.getp(secondary, "status")) and (JS.includes(["par", "brn", "frz"], JS.getp(secondary, "status"))))) and (target.hasType(JS.getp(move, "type"))))):
					if (JS.getp(secondary, "chance") == null):
						this_.moveHit(target, pokemon, move, secondary, true, isSelf)
					else:
						var secondaryChance = JS.ceil_(JS.div((JS.getp(secondary, "chance") * 256), 100))
						if JS.seq((null if JS.nullish(secondary) else JS.getp(secondary, "volatileStatus")), "confusion"):
							secondaryChance = secondaryChance - 1
						if this_.battle.randomChance(secondaryChance, 256):
							this_.moveHit(target, pokemon, move, secondary, true, isSelf)
	if ((((((JS.getp(move, "selfSwitch")) and (JS.truthy(pokemon.hp)))) and (not (JS.truthy(JS.getp(pokemon.volatiles, "commanded")))))) and (((JS.truthy(this_.battle.canSwitch(pokemon.side))) or (JS.seq(JS.getp(move, "id"), "revivalblessing"))))):
		pokemon.switchFlag = JS.getp(move, "id")
	return damage

static func _actions_getDamage_12(this_, source = null, target = null, move = null, suppressMessages = null):
	if (JS.type_of(move) == "string"):
		move = this_.battle.dex.getActiveMove(move)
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
	if ((JS.truthy(JS.getp(move, "damage"))) or (JS.seq(JS.getp(move, "damage"), 0))):
		return JS.getp(move, "damage")
	if ((((JS.seq((null if JS.nullish(JS.getp(move, "self")) else JS.getp(JS.getp(move, "self"), "volatileStatus")), "partialtrappinglock")) and ((JS.getp(move, "type") == "Normal")))) and (target.hasType("Ghost"))):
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
		var critChance = JS.floor_(JS.div(JS.getp(JS.getp(this_.dex.species.get_(JS.getp(source.set_, "species")), "baseStats"), "spe"), 2))
		if JS.truthy(JS.getp(source.volatiles, "focusenergy")):
			critChance = JS.floor_(JS.div(critChance, 2))
		else:
			critChance = JS.call_fn(this_.battle.clampIntRange, this_.battle, [(critChance * 2), 1, 255])
		if JS.seq(JS.getp(move, "critRatio"), 1):
			critChance = JS.floor_(JS.div(critChance, 2))
		elif JS.seq(JS.getp(move, "critRatio"), 2):
			critChance = JS.call_fn(this_.battle.clampIntRange, this_.battle, [(critChance * 4), 1, 255])
		if (critChance > 0):
			isCrit = this_.battle.randomChance(critChance, 256)
	if isCrit:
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
	if isCrit:
		JS.setp(move, "ignoreOffensive", true)
		JS.setp(move, "ignoreDefensive", true)
		level = level * 2
		if not (suppressMessages):
			this_.battle.add("-crit", target)
	level = JS.call_fn(this_.battle.trunc, this_.battle, [level, 8])
	if JS.getp(move, "ignoreOffensive"):
		this_.battle.debug("Negating (sp)atk boost/penalty.")
		attack = attacker.getStat(atkType, true)
	if JS.getp(move, "ignoreDefensive"):
		this_.battle.debug("Negating (sp)def boost/penalty.")
		defense = target.getStat(defType, true)
	if (((attack >= 256)) or ((defense >= 256))):
		if (((attack >= 1024)) or ((defense >= 1024))):
			this_.battle.hint("In Gen 1, a stat will roll over to a small number if it is larger than 1024.")
		attack = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.call_fn(this_.battle.trunc, this_.battle, [JS.floor_(JS.div(attack, 4)), 8]), 1])
		defense = JS.call_fn(this_.battle.trunc, this_.battle, [JS.floor_(JS.div(defense, 4)), 8])
		if JS.seq(defense, 0):
			this_.battle.hint(("Pokemon Showdown avoids division by zero by rounding defense up to 1. " + "In game, the battle would have crashed."))
			defense = 1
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
		typeMod = this_.battle.runEvent("Effectiveness", this_.battle, targetType, move, typeMod)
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

static func _Scripts_boost_13(this_, boost = null, target = null, source = null, effect = null):
	if source == null:
		source = JS.NULL
	if effect == null:
		effect = JS.NULL
	if JS.truthy(this_.event):
		if not (target):
			target = JS.getp(this_.event, "target")
		if not (source):
			source = JS.getp(this_.event, "source")
		if not (JS.truthy(effect)):
			effect = this_.effect
	if (JS.type_of(effect) == "string"):
		effect = this_.dex.conditions.get_(effect)
	if not (JS.truthy((null if JS.nullish(target) else target.hp))):
		return 0
	var success = JS.NULL
	boost = this_.runEvent("TryBoost", target, source, effect, JS.merge([boost]))
	var i = null
	for _k1 in JS.keys(boost):
		i = _k1
		var currentBoost = {}
		JS.setp(currentBoost, i, JS.getp(boost, i))
		if (not JS.seq(JS.getp(boost, i), 0)):
			var boostResult = target.boostBy(currentBoost)
			if JS.truthy(boostResult):
				success = true
				var msg = "-boost"
				if (JS.to_num(JS.getp(boost, i)) < 0):
					msg = "-unboost"
					JS.setp(boost, i, (-JS.to_num(JS.getp(boost, i))))
				if ((not (JS.truthy(effect))) or ((JS.getp(effect, "effectType") == "Move"))):
					this_.add(msg, target, i, JS.getp(boost, i))
				else:
					this_.add(msg, target, i, JS.getp(boost, i), ("[from] " + JS.getp(effect, "fullname")))
				this_.runEvent("AfterEachBoost", target, source, effect, currentBoost)
			if JS.seq(boostResult, 0):
				var msg_2 = "-boost"
				var secondmsg = "-unboost"
				if (JS.to_num(JS.getp(boost, i)) < 0):
					msg_2 = "-unboost"
					secondmsg = "-boost"
					JS.setp(boost, i, (-JS.to_num(JS.getp(boost, i))))
				if ((not (JS.truthy(effect))) or ((JS.getp(effect, "effectType") == "Move"))):
					this_.add(msg_2, target, i, JS.getp(boost, i))
				else:
					this_.add(msg_2, target, i, JS.getp(boost, i), ("[from] " + JS.getp(effect, "fullname")))
				this_.add(secondmsg, target, i, 1)
				if (msg_2 == "-boost"):
					this_.hint("In Gen 1, boosting a stat at 999 will apply a -1 drop afterwards, and the stat remains at 999.", true)
				else:
					this_.hint("In Gen 1, dropping a stat at 1 will apply a +1 boost afterwards, and the stat remains at 1.", true)
				this_.runEvent("AfterEachBoost", target, source, effect, currentBoost)
	this_.runEvent("AfterBoost", target, source, effect, boost)
	return success

