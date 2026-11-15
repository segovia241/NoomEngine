class_name PSModGen2stadium2Scripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen2stadium2/scripts.ts.

static var Scripts: Dictionary = {
	"inherit": "gen2",
	"gen": 2,
	"pokemon": {"inherit": true, "getStat": JSFunction.new(PSModGen2stadium2Scripts._pokemon_getStat_1, true)},
	"actions": {"inherit": true, "tryMoveHit": JSFunction.new(PSModGen2stadium2Scripts._actions_tryMoveHit_2, true), "getDamage": JSFunction.new(PSModGen2stadium2Scripts._actions_getDamage_3, true)},
	"boost": JSFunction.new(PSModGen2stadium2Scripts._Scripts_boost_4, true),
	"resolveFaints": JSFunction.new(PSModGen2stadium2Scripts._Scripts_resolveFaints_5, true),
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
	if ((((JS.seq(this_.status, "par")) and ((statName == "spe")))) and (JS.truthy(JS.getp(this_.volatiles, "parspeeddrop")))):
		stat = JS.floor_(JS.div(stat, 4))
	if not (unmodified):
		if ((((JS.seq(this_.status, "brn")) and ((statName == "atk")))) and (JS.truthy(JS.getp(this_.volatiles, "brnattackdrop")))):
			stat = JS.floor_(JS.div(stat, 2))
	stat = JS.call_fn(this_.battle.clampIntRange, this_.battle, [stat, 1, 999])
	if fastReturn:
		return stat
	if not (unboosted):
		if (((((statName == "def")) and (JS.truthy(JS.getp(this_.side.sideConditions, "reflect"))))) or ((((statName == "spd")) and (JS.truthy(JS.getp(this_.side.sideConditions, "lightscreen")))))):
			stat = stat * 2
	if ((((((JS.includes(["Cubone", "Marowak"], JS.getp(this_.species, "name"))) and (JS.seq(this_.item, "thickclub")))) and ((statName == "atk")))) or ((((((JS.getp(this_.species, "name") == "Pikachu")) and (JS.seq(this_.item, "lightball")))) and ((statName == "spa"))))):
		stat = stat * 2
	elif (((((JS.getp(this_.species, "name") == "Ditto")) and (JS.seq(this_.item, "metalpowder")))) and (JS.includes(["def", "spd"], statName))):
		stat = JS.floor_((stat * 1.5))
	return stat

static func _actions_tryMoveHit_2(this_, target = null, pokemon = null, move = null):
	var positiveBoostTable = [1, 1.33, 1.66, 2, 2.33, 2.66, 3]
	var negativeBoostTable = [1, 0.75, 0.6, 0.5, 0.43, 0.36, 0.33]
	var doSelfDestruct = true
	var damage = 0
	if ((JS.getp(move, "selfdestruct")) and (doSelfDestruct)):
		this_.battle.faint(pokemon, pokemon, move)
		target.side.lastMove = JS.NULL
		pokemon.side.lastMove = move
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
	var accuracy = JS.getp(move, "accuracy")
	if JS.getp(move, "alwaysHit"):
		accuracy = true
	else:
		accuracy = this_.battle.runEvent("Accuracy", target, pokemon, move, accuracy)
	if (not JS.seq(accuracy, true)):
		accuracy = JS.floor_(JS.div((accuracy * 255), 100))
		if JS.getp(move, "ohko"):
			if (JS.to_num(pokemon.level) >= JS.to_num(target.level)):
				accuracy = accuracy + (((pokemon.level - target.level)) * 2)
				accuracy = JS.min_(accuracy, 255)
			else:
				this_.battle.add("-immune", target, "[ohko]")
				return false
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
	if ((JS.truthy(JS.getp(move, "totalDamage"))) and ((((((JS.to_num(pokemon.side.pokemonLeft) > 1)) or ((JS.to_num(target.side.pokemonLeft) > 1)))) or (JS.truthy(target.hp))))):
		this_.applyRecoilDamage(JS.getp(move, "totalDamage"), move, pokemon)
	return damage

static func _actions_getDamage_3(this_, source = null, target = null, move = null, suppressMessages = null):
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
	var critMult = [0, 16, 8, 4, 3, 2]
	var isCrit = (JS.getp(move, "willCrit") if (JS.getp(move, "willCrit")) else false)
	if (JS.type_of(JS.getp(move, "willCrit")) == "undefined"):
		if JS.truthy(critRatio):
			isCrit = this_.battle.randomChance(1, JS.getp(critMult, critRatio))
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
	if (((attack >= 256)) or ((defense >= 256))):
		attack = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.floor_(JS.div(JS.call_fn(this_.battle.clampIntRange, this_.battle, [attack, 1, 999]), 4)), 1])
		defense = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.floor_(JS.div(JS.call_fn(this_.battle.clampIntRange, this_.battle, [defense, 1, 999]), 4)), 1])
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

static func _Scripts_boost_4(this_, boost = null, target = null, source = null, effect = null):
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
		var boostBy = target.boostBy(currentBoost)
		var msg = "-boost"
		if (JS.to_num(JS.getp(boost, i)) < 0):
			msg = "-unboost"
			boostBy = (-boostBy)
		if JS.truthy(boostBy):
			success = true
			if (((((i == "atk")) and (JS.seq(target.status, "brn")))) and (JS.truthy(JS.getp(target.volatiles, "brnattackdrop")))):
				target.removeVolatile("brnattackdrop")
			if (((((i == "spe")) and (JS.seq(target.status, "par")))) and (JS.truthy(JS.getp(target.volatiles, "parspeeddrop")))):
				target.removeVolatile("parspeeddrop")
			if ((not (JS.truthy(effect))) or ((JS.getp(effect, "effectType") == "Move"))):
				this_.add(msg, target, i, boostBy)
			else:
				this_.add(msg, target, i, boostBy, ("[from] " + JS.getp(effect, "fullname")))
			this_.runEvent("AfterEachBoost", target, source, effect, currentBoost)
	this_.runEvent("AfterBoost", target, source, effect, boost)
	return success

static func _Scripts_resolveFaints_5(this_, _p1 = null):
	if _p1 == null:
		_p1 = {}
	var lastFaintFirst = JS.getp(_p1, "lastFaintFirst")
	if lastFaintFirst == null: lastFaintFirst = false
	if this_.ended:
		return null
	var length = this_.faintQueue.size()
	if not (JS.truthy(length)):
		return false
	if lastFaintFirst:
		JS.unshift(this_.faintQueue, [JS.getp(this_.faintQueue, (this_.faintQueue.size() - 1))])
		this_.faintQueue.pop_back()
	var faintData = null
	while JS.truthy(this_.faintQueue.size()):
		faintData = this_.faintQueue.pop_front()
		var pokemon = JS.getp(faintData, "target")
		if ((not (pokemon.fainted)) and (JS.truthy(this_.runEvent("BeforeFaint", pokemon, JS.getp(faintData, "source"), JS.getp(faintData, "effect"))))):
			this_.add("faint", pokemon)
			pokemon.side.pokemonLeft = JS.to_num(pokemon.side.pokemonLeft) - 1
			if (JS.to_num(pokemon.side.totalFainted) < 100):
				pokemon.side.totalFainted = JS.to_num(pokemon.side.totalFainted) + 1
			if not (JS.getp(faintData, "faintEventDone")):
				this_.runEvent("Faint", pokemon, JS.getp(faintData, "source"), JS.getp(faintData, "effect"))
			this_.singleEvent("End", pokemon.getAbility(), pokemon.abilityState, pokemon)
			pokemon.clearVolatile(false)
			pokemon.fainted = true
			pokemon.isActive = false
			pokemon.isStarted = false
			pokemon.side.faintedThisTurn = pokemon
	if (JS.to_num(this_.gen) <= 1):
		this_.queue.clear()
	elif (((JS.to_num(this_.gen) <= 3)) and ((this_.gameType == "singles"))):
		var _it2 = this_.getAllActive()
		var _i3 = 0
		while _i3 < _it2.size():
			var pokemon_2 = _it2[_i3]
			_i3 += 1
			if (JS.to_num(this_.gen) <= 2):
				this_.queue.cancelMove(pokemon_2)
			else:
				this_.queue.cancelAction(pokemon_2)
	if ((not (JS.truthy(this_.p1.pokemonLeft))) and (not (JS.truthy(this_.p2.pokemonLeft)))):
		if (((not JS.is_null(this_.p1.lastMove))) and (JS.is_null(this_.p2.lastMove))):
			this_.win(this_.p2)
			return true
		elif (((not JS.is_null(this_.p2.lastMove))) and (JS.is_null(this_.p1.lastMove))):
			this_.win(this_.p1)
			return true
		this_.win((JS.getp(faintData, "target").side.foe if JS.truthy(faintData) else JS.NULL))
		return true
	if not (JS.truthy(this_.p1.pokemonLeft)):
		this_.win(this_.p2)
		return true
	if not (JS.truthy(this_.p2.pokemonLeft)):
		this_.win(this_.p1)
		return true
	if JS.truthy(faintData):
		this_.runEvent("AfterFaint", JS.getp(faintData, "target"), JS.getp(faintData, "source"), JS.getp(faintData, "effect"), length)
	return false

