class_name PSModAfdScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/afd/scripts.ts.

static var Scripts: Dictionary = {
	"gen": 9,
	"init": JSFunction.new(PSModAfdScripts._Scripts_init_1, true),
	"actions": {"runMegaEvo": JSFunction.new(PSModAfdScripts._actions_runMegaEvo_2, true), "switchIn": JSFunction.new(PSModAfdScripts._actions_switchIn_3, true), "canTerastallize": JSFunction.new(PSModAfdScripts._actions_canTerastallize_4, true), "canMegaEvo": JSFunction.new(PSModAfdScripts._actions_canMegaEvo_5, true), "modifyDamage": JSFunction.new(PSModAfdScripts._actions_modifyDamage_6, true), "getDamage": JSFunction.new(PSModAfdScripts._actions_getDamage_7, true)},
}

static func _Scripts_init_1(this_):
	for _k1 in JS.keys(JS.getp(this_.data, "Pokedex")):
		var id = _k1
		var species = JS.getp(JS.getp(this_.data, "Pokedex"), id)
		if JS.getp(species, "isCosmeticForme"):
			continue
		if JS.includes(JS.getp(species, "types"), "Ground"):
			if JS.truthy((null if JS.nullish(JS.getp(JS.getp(this_.data, "Learnsets"), id)) else JS.getp(JS.getp(JS.getp(this_.data, "Learnsets"), id), "learnset"))):
				JS.setp(JS.getp(this_.modData("Learnsets", id), "learnset"), "thousandarrows", ["9L1"])
		if ((JS.includes(JS.getp(species, "types"), "Grass")) and (not (JS.includes(JS.getp(species, "types"), "Fire")))):
			if JS.truthy((null if JS.nullish(JS.getp(JS.getp(this_.data, "Learnsets"), id)) else JS.getp(JS.getp(JS.getp(this_.data, "Learnsets"), id), "learnset"))):
				JS.setp(JS.getp(this_.modData("Learnsets", id), "learnset"), "solarflare", ["9L1"])
		var abilities = JS.getp(this_.modData("Pokedex", id, true), "abilities")
		if (JS.to_num(JS.getp(JS.getp(species, "baseStats"), "atk")) >= 130):
			var hasHP = ((JS.includes(JS.values(abilities), "Huge Power")) or (JS.includes(JS.values(abilities), "Pure Power")))
			if not (hasHP):
				var slot = ("1" if not (JS.truthy(JS.getp(abilities, "1"))) else ("H" if not (JS.truthy(JS.getp(abilities, "H"))) else "S"))
				if not JS.truthy(JS.getp(abilities, slot)):
					JS.setp(abilities, slot, "Huge Power")
		var hasRegen = JS.includes(JS.values(abilities), "Regenerator")
		if not (hasRegen):
			var slot_2 = ("1" if not (JS.truthy(JS.getp(abilities, "1"))) else ("H" if not (JS.truthy(JS.getp(abilities, "H"))) else "S"))
			if not JS.truthy(JS.getp(abilities, slot_2)):
				JS.setp(abilities, slot_2, "Regenerator")
	JS.setp(JS.getp(this_.modData("Learnsets", "tyranitar"), "learnset"), "shoreup", ["9L1"])
	JS.setp(JS.getp(this_.modData("Learnsets", "bastiodon"), "learnset"), "blastiodon", ["9L1"])
	JS.setp(JS.getp(this_.modData("Learnsets", "seaking"), "learnset"), "boltbeak", ["9L1"])
	JS.setp(JS.getp(this_.modData("Learnsets", "seaking"), "learnset"), "fishiousrend", ["9L1"])
	JS.setp(JS.getp(this_.modData("Learnsets", "ampharos"), "learnset"), "tailglow", ["9L1"])
	JS.setp(JS.getp(this_.modData("Learnsets", "ampharos"), "learnset"), "dracometeor", ["9L1"])
	JS.setp(JS.getp(this_.modData("Learnsets", "serperior"), "learnset"), "dracometeor", ["9L1"])
	JS.setp(JS.getp(this_.modData("Learnsets", "serperior"), "learnset"), "overheat", ["9L1"])
	JS.setp(JS.getp(this_.modData("Learnsets", "serperior"), "learnset"), "makeitrain", ["9L1"])
	JS.setp(JS.getp(this_.modData("Learnsets", "rampardos"), "learnset"), "accelerock", ["9L1"])
	JS.setp(JS.getp(this_.modData("Learnsets", "bibarel"), "learnset"), "bellydrum", ["9L1"])
	JS.setp(JS.getp(this_.modData("Learnsets", "bibarel"), "learnset"), "storedpower", ["9L1"])
	JS.setp(JS.getp(this_.modData("Learnsets", "bibarel"), "learnset"), "powertrip", ["9L1"])
	JS.setp(JS.getp(this_.modData("Learnsets", "golisopod"), "learnset"), "bellydrum", ["9L1"])
	JS.setp(JS.getp(this_.modData("Learnsets", "skuntank"), "learnset"), "shitpulse", ["9L1"])
	JS.setp(this_.modData("Learnsets", "dusknoir"), "learnset", {"explosion": ["9L1"]})
	var _it2 = this_.moves.all()
	var _i3 = 0
	while _i3 < _it2.size():
		var move = _it2[_i3]
		_i3 += 1
		if JS.truthy(JS.getp(JS.getp(move, "flags"), "bite")):
			JS.setp(JS.getp(this_.modData("Learnsets", "bruxish"), "learnset"), JS.getp(move, "id"), ["9L1"])
	for _k4 in JS.keys(JS.getp(JS.getp(JS.getp(this_.data, "Learnsets"), "incineroar"), "learnset")):
		var moveid = _k4
		if (JS.getp(this_.moves.get_(moveid), "type") == "Dark"):
			JS.del(JS.getp(this_.modData("Learnsets", "incineroar"), "learnset"), moveid)

static func _actions_runMegaEvo_2(this_, pokemon = null):
	var speciesid = (pokemon.canMegaEvo if (pokemon.canMegaEvo) else pokemon.canUltraBurst)
	if not (speciesid):
		return false
	pokemon.formeChange(speciesid, pokemon.getItem(), true)
	pokemon.canMegaEvo = JS.NULL
	this_.battle.runEvent("AfterMega", pokemon)
	return true

static func _actions_switchIn_3(this_, pokemon = null, pos = null, sourceEffect = null, isDrag = null):
	if sourceEffect == null:
		sourceEffect = JS.NULL
	if ((not (pokemon)) or (pokemon.isActive)):
		this_.battle.hint("A switch failed because the Pokémon trying to switch in is already in.")
		return false
	var side = pokemon.side
	if (pos >= side.active.size()):
		JS.throw_error(JS.error(("Invalid switch position " + JS.string(pos) + " / " + JS.string(side.active.size())), "Error"))
		return null
	var oldActive = JS.getp(side.active, pos)
	var unfaintedActive = (oldActive if JS.truthy((null if JS.nullish(oldActive) else oldActive.hp)) else JS.NULL)
	if unfaintedActive:
		oldActive.beingCalledBack = true
		var switchCopyFlag = false
		if ((JS.truthy(sourceEffect)) and ((JS.type_of(JS.getp((sourceEffect), "selfSwitch")) == "string"))):
			switchCopyFlag = JS.getp((sourceEffect), "selfSwitch")
		if ((not (oldActive.skipPursuit)) and (not (isDrag))):
			this_.battle.runEvent("BeforeSwitchOut", oldActive)
			if (JS.to_num(this_.battle.gen) >= 5):
				this_.battle.eachEvent("Update")
		oldActive.skipPursuit = false
		oldActive.pursuitActivated = false
		if not (JS.truthy(this_.battle.runEvent("SwitchOut", oldActive))):
			return false
		if not (JS.truthy(oldActive.hp)):
			return false
		this_.battle.singleEvent("End", oldActive.getAbility(), oldActive.abilityState, oldActive)
		this_.battle.singleEvent("End", oldActive.getItem(), oldActive.itemState, oldActive)
		this_.battle.queue.cancelAction(oldActive)
		var newMove = JS.NULL
		if ((JS.seq(this_.battle.gen, 4)) and (JS.truthy(sourceEffect))):
			newMove = oldActive.lastMove
		if switchCopyFlag:
			pokemon.copyVolatileFrom(oldActive, switchCopyFlag)
		if JS.truthy(newMove):
			pokemon.lastMove = newMove
		oldActive.clearVolatile()
	if oldActive:
		oldActive.isActive = false
		oldActive.isStarted = false
		oldActive.usedItemThisTurn = false
		oldActive.statsRaisedThisTurn = false
		oldActive.statsLoweredThisTurn = false
		oldActive.position = pokemon.position
		if oldActive.fainted:
			oldActive.status = ""
		if (JS.to_num(this_.battle.gen) <= 4):
			pokemon.lastItem = oldActive.lastItem
			oldActive.lastItem = ""
		pokemon.position = pos
		JS.setp(side.pokemon, pokemon.position, pokemon)
		JS.setp(side.pokemon, oldActive.position, oldActive)
	pokemon.isActive = true
	JS.setp(side.active, pos, pokemon)
	pokemon.activeTurns = 0
	pokemon.activeMoveActions = 0
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		JS.setp(moveSlot, "used", false)
	pokemon.abilityState = this_.battle.initEffectState({"id": pokemon.ability, "target": pokemon})
	pokemon.itemState = this_.battle.initEffectState({"id": pokemon.item, "target": pokemon})
	this_.battle.runEvent("BeforeSwitchIn", pokemon)
	if JS.truthy(sourceEffect):
		this_.battle.add(("drag" if isDrag else "switch"), pokemon, pokemon.getFullDetails, ("[from] " + JS.string(sourceEffect)))
	else:
		this_.battle.add(("drag" if isDrag else "switch"), pokemon, pokemon.getFullDetails)
	pokemon.previouslySwitchedIn = JS.to_num(pokemon.previouslySwitchedIn) + 1
	if ((isDrag) and ((JS.to_num(this_.battle.gen) >= 5))):
		this_.runSwitch(pokemon)
	else:
		this_.battle.queue.insertChoice({"choice": "runSwitch", "pokemon": pokemon})
	if pokemon.hasType("Flying"):
		this_.battle.field.addPseudoWeather("Tailwind", pokemon)
	return true

static func _actions_canTerastallize_4(this_, pokemon = null):
	if (not JS.seq(this_.dex.gen, 9)):
		return JS.NULL
	return pokemon.teraType

static func _actions_canMegaEvo_5(this_, pokemon = null):
	var species = pokemon.baseSpecies
	var altForme = (this_.dex.species.get_(JS.getp(JS.getp(species, "otherFormes"), 0)) if JS.truthy(JS.getp(species, "otherFormes")) else JS.getp(species, "otherFormes"))
	var item = pokemon.getItem()
	if (((((((((((((JS.to_num(this_.battle.gen) <= 7)) or (JS.call_method(this_.battle.ruleTable, "has", ["+tag:past"])))) or (JS.call_method(this_.battle.ruleTable, "has", ["+tag:future"])))) and ((null if JS.nullish(altForme) else JS.getp(altForme, "isMega"))))) and ((null if JS.nullish(altForme) else JS.getp(altForme, "requiredMove"))))) and (JS.includes(pokemon.baseMoves, JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(altForme, "requiredMove")]))))) and (not (JS.getp(item, "zMove")))):
		return JS.getp(altForme, "name")
	if (((JS.getp(species, "baseSpecies") == "Magearna")) and (not (JS.getp(species, "isMega")))):
		return ("Magearna-Original-Mega" if JS.getp(species, "name").contains("Original") else "Magearna-Mega")
	if not (JS.truthy(JS.getp(item, "megaStone"))):
		return JS.NULL
	return JS.getp(JS.getp(item, "megaStone"), JS.getp(species, "name"))

static func _actions_modifyDamage_6(this_, baseDamage = null, pokemon = null, target = null, move = null, suppressMessages = null):
	if suppressMessages == null:
		suppressMessages = false
	var tr_ = this_.battle.trunc
	if not (JS.getp(move, "type")):
		JS.setp(move, "type", "???")
	var type = JS.getp(move, "type")
	baseDamage = baseDamage + 2
	if JS.getp(move, "spreadHit"):
		var spreadModifier = (0.5 if (this_.battle.gameType == "freeforall") else 0.75)
		this_.battle.debug(("Spread modifier: " + JS.string(spreadModifier)))
		baseDamage = this_.battle.modify(baseDamage, spreadModifier)
	elif ((JS.seq(JS.getp(move, "multihitType"), "parentalbond")) and ((JS.to_num(JS.getp(move, "hit")) > 1))):
		var bondModifier = (0.25 if (JS.to_num(this_.battle.gen) > 6) else 0.5)
		this_.battle.debug(("Parental Bond modifier: " + JS.string(bondModifier)))
		baseDamage = this_.battle.modify(baseDamage, bondModifier)
	baseDamage = this_.battle.priorityEvent("WeatherModifyDamage", pokemon, target, move, baseDamage)
	var isCrit = JS.getp(target.getMoveHitData(move), "crit")
	if isCrit:
		baseDamage = JS.invoke(tr_, [(baseDamage * ((JS.getp(move, "critModifier") if JS.truthy(JS.getp(move, "critModifier")) else ((1.5 if (JS.to_num(this_.battle.gen) >= 6) else 2)))))])
	baseDamage = this_.battle.randomizer(baseDamage)
	if (not (type == "???")):
		var stab = 1
		var pokeTypes = pokemon.getTypes(false, true)
		var isPrimarySTAB = (JS.getp(move, "forceSTAB") if (JS.getp(move, "forceSTAB")) else (((pokemon.hasType(type)) and (JS.seq(JS.getp(pokeTypes, 0), type)))))
		var isSecondarySTAB = (JS.getp(move, "forceSTAB") if (JS.getp(move, "forceSTAB")) else (((((pokemon.hasType(type)) and ((pokeTypes.size() > 1)))) and (JS.seq(JS.getp(pokeTypes, 1), type)))))
		var isSTAB = ((((JS.getp(move, "forceSTAB")) or (pokemon.hasType(type)))) or (JS.includes(pokemon.getTypes(false, true), type)))
		if isPrimarySTAB:
			stab = 1.7
		if isSecondarySTAB:
			stab = 1.2
		if JS.seq(pokemon.terastallized, "Stellar"):
			if ((not (JS.includes(pokemon.stellarBoostedTypes, type))) or (JS.getp(move, "stellarBoosted"))):
				stab = (2.3 if isSTAB else [4915, 4096])
				JS.setp(move, "stellarBoosted", true)
				if (not (JS.getp(pokemon.species, "name") == "Terapagos-Stellar")):
					pokemon.stellarBoostedTypes.append(type)
		else:
			if ((JS.seq(pokemon.terastallized, type)) and (JS.includes(pokeTypes, type))):
				stab = 2.3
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
			baseDamage = JS.invoke(tr_, [JS.div(baseDamage, 2)])
			i_2 = i_2 - 1
	if ((isCrit) and (not (suppressMessages))):
		this_.battle.add("-crit", target)
	if ((((JS.seq(pokemon.status, "brn")) and ((JS.getp(move, "category") == "Physical")))) and (not (pokemon.hasAbility("guts")))):
		if (((JS.to_num(this_.battle.gen) < 6)) or ((not JS.seq(JS.getp(move, "id"), "facade")))):
			baseDamage = this_.battle.modify(baseDamage, 0.5)
	if ((JS.seq(pokemon.status, "psn")) and ((JS.getp(move, "category") == "Special"))):
		if (((JS.to_num(this_.battle.gen) < 6)) or ((not JS.seq(JS.getp(move, "id"), "facade")))):
			baseDamage = this_.battle.modify(baseDamage, 0.5)
	if ((JS.seq(this_.battle.gen, 5)) and (not (JS.truthy(baseDamage)))):
		baseDamage = 1
	baseDamage = this_.battle.runEvent("ModifyDamage", pokemon, target, move, baseDamage)
	var bypassProtect = JS.getp(target.getMoveHitData(move), "bypassProtect")
	if JS.truthy(bypassProtect):
		baseDamage = this_.battle.modify(baseDamage, 0.25)
		if (((not JS.seq(bypassProtect, true))) and ((JS.getp(bypassProtect, "effectType") == "Ability"))):
			this_.battle.add("-ability", pokemon, JS.getp(bypassProtect, "name"))
		this_.battle.add("-zbroken", target)
	if (((not JS.seq(this_.battle.gen, 5))) and (not (JS.truthy(baseDamage)))):
		return 1
	return JS.invoke(tr_, [baseDamage, 16])

static func _actions_getDamage_7(this_, source = null, target = null, move = null, suppressMessages = null):
	if suppressMessages == null:
		suppressMessages = false
	if (JS.type_of(move) == "string"):
		move = this_.dex.getActiveMove(move)
	if (JS.type_of(move) == "number"):
		var basePower = move
		move = this_.dex.Move.new({"basePower": basePower, "type": "???", "category": "Physical", "willCrit": false})
		JS.setp(move, "hit", 0)
	if not (target.runImmunity(move, (not suppressMessages))):
		return false
	if JS.getp(move, "ohko"):
		return (target.hp if JS.seq(this_.battle.gen, 3) else target.maxhp)
	if JS.truthy(JS.getp(move, "damageCallback")):
		return JS.call_fn(JS.getp(move, "damageCallback"), this_.battle, [source, target])
	if JS.seq(JS.getp(move, "damage"), "level"):
		return source.level
	elif JS.truthy(JS.getp(move, "damage")):
		return JS.getp(move, "damage")
	var category = this_.battle.getCategory(move)
	var basePower_2 = JS.getp(move, "basePower")
	if JS.truthy(JS.getp(move, "basePowerCallback")):
		basePower_2 = JS.call_fn(JS.getp(move, "basePowerCallback"), this_.battle, [source, target, move])
	if not (JS.truthy(basePower_2)):
		return (null if JS.seq(basePower_2, 0) else basePower_2)
	basePower_2 = JS.call_fn(this_.battle.clampIntRange, this_.battle, [basePower_2, 1])
	if (((JS.getp(move, "type") == "Electric")) and ((JS.getp(move, "category") == "Physical"))):
		basePower_2 = basePower_2 + 15
		category = "Special"
	var critMult = null
	var critRatio = this_.battle.runEvent("ModifyCritRatio", source, target, move, (JS.getp(move, "critRatio") if JS.truthy(JS.getp(move, "critRatio")) else 0))
	if (JS.to_num(this_.battle.gen) <= 5):
		critRatio = JS.call_fn(this_.battle.clampIntRange, this_.battle, [critRatio, 0, 5])
		critMult = [0, 16, 8, 4, 3, 2]
	else:
		critRatio = JS.call_fn(this_.battle.clampIntRange, this_.battle, [critRatio, 0, 4])
		if JS.seq(this_.battle.gen, 6):
			critMult = [0, 16, 8, 2, 1]
		else:
			critMult = [0, 24, 8, 2, 1]
	var moveHit = target.getMoveHitData(move)
	JS.setp(moveHit, "crit", (JS.getp(move, "willCrit") if (JS.getp(move, "willCrit")) else false))
	if (JS.getp(move, "willCrit") == null):
		if JS.truthy(critRatio):
			JS.setp(moveHit, "crit", this_.battle.randomChance(1, JS.getp(critMult, critRatio)))
	if JS.getp(moveHit, "crit"):
		JS.setp(moveHit, "crit", this_.battle.runEvent("CriticalHit", target, JS.NULL, move))
	basePower_2 = this_.battle.runEvent("BasePower", source, target, move, basePower_2, true)
	if not (JS.truthy(basePower_2)):
		return 0
	basePower_2 = JS.call_fn(this_.battle.clampIntRange, this_.battle, [basePower_2, 1])
	if ((((not (JS.truthy(JS.getp(source.volatiles, "dynamax")))) and (JS.getp(move, "isMax")))) or (((JS.getp(move, "isMax")) and (JS.getp(this_.dex.moves.get_(JS.getp(move, "baseMove")), "isMax"))))):
		basePower_2 = 0
	var dexMove = this_.dex.moves.get_(JS.getp(move, "id"))
	if ((((((((((source.terastallized) and (((not JS.includes(source.stellarBoostedTypes, JS.getp(move, "type"))) if (source.terastallized == "Stellar") else source.hasType(JS.getp(move, "type")))))) and ((basePower_2 < 60)))) and ((JS.to_num(JS.getp(dexMove, "priority")) <= 0)))) and (not (JS.truthy(JS.getp(dexMove, "multihit")))))) and (not (((((JS.seq(JS.getp(move, "basePower"), 0)) or (JS.seq(JS.getp(move, "basePower"), 150)))) and (JS.truthy(JS.getp(move, "basePowerCallback"))))))):
		basePower_2 = 60
	var level = source.level
	var attacker = (target if JS.seq(JS.getp(move, "overrideOffensivePokemon"), "target") else source)
	var defender = (source if JS.seq(JS.getp(move, "overrideDefensivePokemon"), "source") else target)
	var isPhysical = (JS.getp(move, "category") == "Physical")
	var attackStat = (JS.getp(move, "overrideOffensiveStat") if (JS.getp(move, "overrideOffensiveStat")) else (("atk" if isPhysical else "spa")))
	var defenseStat = (JS.getp(move, "overrideDefensiveStat") if (JS.getp(move, "overrideDefensiveStat")) else (("def" if isPhysical else "spd")))
	var statTable = {"atk": "Atk", "def": "Def", "spa": "SpA", "spd": "SpD", "spe": "Spe"}
	var atkBoosts = JS.getp(attacker.boosts, attackStat)
	var defBoosts = JS.getp(defender.boosts, defenseStat)
	var ignoreNegativeOffensive = (not not (JS.getp(move, "ignoreNegativeOffensive")))
	var ignorePositiveDefensive = (not not (JS.getp(move, "ignorePositiveDefensive")))
	if JS.getp(moveHit, "crit"):
		ignoreNegativeOffensive = true
		ignorePositiveDefensive = true
	var ignoreOffensive = (not not (((JS.getp(move, "ignoreOffensive")) or (((ignoreNegativeOffensive) and ((atkBoosts < 0)))))))
	var ignoreDefensive = (not not (((JS.getp(move, "ignoreDefensive")) or (((ignorePositiveDefensive) and ((defBoosts > 0)))))))
	if ignoreOffensive:
		this_.battle.debug("Negating (sp)atk boost/penalty.")
		atkBoosts = 0
	if ignoreDefensive:
		this_.battle.debug("Negating (sp)def boost/penalty.")
		defBoosts = 0
	var attack = attacker.calculateStat(attackStat, atkBoosts, 1, source)
	var defense = defender.calculateStat(defenseStat, defBoosts, 1, target)
	attackStat = (("atk" if (category == "Physical") else "spa"))
	attack = this_.battle.runEvent(("Modify" + JS.getp(statTable, attackStat)), source, target, move, attack)
	defense = this_.battle.runEvent(("Modify" + JS.getp(statTable, defenseStat)), target, source, move, defense)
	if (((((JS.to_num(this_.battle.gen) <= 4)) and (JS.includes(["explosion", "selfdestruct"], JS.getp(move, "id"))))) and ((defenseStat == "def"))):
		defense = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.floor_(JS.div(defense, 2)), 1])
	var tr_ = this_.battle.trunc
	var baseDamage = JS.invoke(tr_, [JS.div(JS.invoke(tr_, [JS.div(JS.invoke(tr_, [((JS.invoke(tr_, [(JS.div((2 * level), 5) + 2)]) * basePower_2) * attack)]), defense)]), 50)])
	return this_.modifyDamage(baseDamage, source, target, move, suppressMessages)

