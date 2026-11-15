class_name PSModChampionsScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/champions/scripts.ts.

static var Scripts: Dictionary = {
	"gen": 9,
	"init": JSFunction.new(PSModChampionsScripts._Scripts_init_1, true),
	"statModify": JSFunction.new(PSModChampionsScripts._Scripts_statModify_2, true),
	"calculatePP": JSFunction.new(PSModChampionsScripts._Scripts_calculatePP_3, true),
	"pokemon": {"getActionSpeed": JSFunction.new(PSModChampionsScripts._pokemon_getActionSpeed_4, true), "formeChange": JSFunction.new(PSModChampionsScripts._pokemon_formeChange_5, true), "clearVolatile": JSFunction.new(PSModChampionsScripts._pokemon_clearVolatile_6, true)},
	"actions": {"canTerastallize": JSFunction.new(PSModChampionsScripts._actions_canTerastallize_7, true), "canMegaEvo": JSFunction.new(PSModChampionsScripts._actions_canMegaEvo_8, true), "modifyDamage": JSFunction.new(PSModChampionsScripts._actions_modifyDamage_9, true), "spreadMoveHit": JSFunction.new(PSModChampionsScripts._actions_spreadMoveHit_10, true), "hitStepMoveHitLoop": JSFunction.new(PSModChampionsScripts._actions_hitStepMoveHitLoop_11, true)},
}

static func _Scripts_init_1(this_):
	for _k1 in JS.keys(JS.getp(this_.data, "Moves")):
		var i = _k1
		if (JS.to_num(JS.getp(JS.getp(JS.getp(this_.data, "Moves"), i), "pp")) > 20):
			JS.setp(this_.modData("Moves", i), "pp", 20)

static func _Scripts_statModify_2(this_, baseStats = null, set_ = null, statName = null):
	var tr_ = this_.trunc
	var stat = JS.getp(baseStats, statName)
	var evs = JS.getp(JS.getp(set_, "evs"), statName)
	if JS.call_method(this_.ruleTable, "has", ["levelclausemod"]):
		var level = JS.getp(set_, "level")
		if (statName == "hp"):
			return ((JS.invoke(tr_, [JS.div((((((2 * stat) + 31) + JS.max_(((2 * evs) - 1), 0))) * level), 100)]) + level) + 10)
		stat = (JS.invoke(tr_, [JS.div((((((2 * stat) + 31) + JS.max_(((2 * evs) - 1), 0))) * level), 100)]) + 5)
	else:
		if (statName == "hp"):
			return ((stat + evs) + 75)
		stat = ((stat + evs) + 20)
	var nature = this_.dex.natures.get_(JS.getp(set_, "nature"))
	if JS.seq(JS.getp(nature, "plus"), statName):
		stat = (JS.min_(stat, 595) if JS.call_method(this_.ruleTable, "has", ["overflowstatmod"]) else stat)
		stat = JS.invoke(tr_, [JS.div(JS.invoke(tr_, [(stat * 110), 16]), 100)])
	elif JS.seq(JS.getp(nature, "minus"), statName):
		stat = (JS.min_(stat, 728) if JS.call_method(this_.ruleTable, "has", ["overflowstatmod"]) else stat)
		stat = JS.invoke(tr_, [JS.div(JS.invoke(tr_, [(stat * 90), 16]), 100)])
	return stat

static func _Scripts_calculatePP_3(this_, move = null, ppUps = null):
	return (JS.getp(move, "pp") if JS.getp(move, "noPPBoosts") else (((JS.div(JS.getp(move, "pp"), 5) + 1)) * 4))

static func _pokemon_getActionSpeed_4(this_):
	var speed = this_.getStat("spe", false, false)
	var trickRoomCheck = ((not this_.battle.field.getPseudoWeather("trickroom")) if JS.call_method(this_.battle.ruleTable, "has", ["twisteddimensionmod"]) else this_.battle.field.getPseudoWeather("trickroom"))
	if trickRoomCheck:
		speed = (-speed)
	return speed

static func _pokemon_formeChange_5(this_, speciesId = null, source = null, isPermanent = null, abilitySlot = null, message = null):
	if abilitySlot == null:
		abilitySlot = "0"
	var rawSpecies = this_.battle.dex.species.get_(speciesId)
	var species = this_.setSpecies(rawSpecies, source)
	if not (JS.truthy(species)):
		return false
	if (JS.to_num(this_.battle.gen) <= 2):
		return true
	var apparentSpecies = (JS.getp(this_.illusion.species, "name") if this_.illusion else JS.getp(species, "baseSpecies"))
	if isPermanent:
		this_.baseSpecies = rawSpecies
		this_.details = this_.getUpdatedDetails()
		var details = ((this_.illusion if (this_.illusion) else this_)).details
		if this_.terastallized:
			details = details + (", tera:" + this_.terastallized)
		this_.battle.add("detailschange", this_, details)
		this_.updateMaxHp()
		if not (JS.truthy(source)):
			this_.formeRegression = true
		elif (JS.getp(source, "effectType") == "Item"):
			this_.canTerastallize = JS.NULL
			if JS.getp(source, "zMove"):
				this_.battle.add("-burst", this_, apparentSpecies, JS.getp(species, "requiredItem"))
				this_.moveThisTurnResult = true
			elif JS.getp(source, "isPrimalOrb"):
				if this_.illusion:
					this_.ability = ""
					this_.battle.add("-primal", this_.illusion, JS.getp(species, "requiredItem"))
				else:
					this_.battle.add("-primal", this_, JS.getp(species, "requiredItem"))
			else:
				this_.battle.add("-mega", this_, apparentSpecies, JS.getp(species, "requiredItem"))
				this_.moveThisTurnResult = true
		elif (JS.getp(source, "effectType") == "Status"):
			this_.battle.add("-formechange", this_, JS.getp(species, "name"), message)
	else:
		if ((null if JS.nullish(source) else JS.getp(source, "effectType")) == "Ability"):
			this_.battle.add("-formechange", this_, JS.getp(species, "name"), message, ("[from] ability: " + JS.getp(source, "name")))
		else:
			this_.battle.add("-formechange", this_, (JS.getp(this_.illusion.species, "name") if this_.illusion else JS.getp(species, "name")), message)
	if ((isPermanent) and (((not (JS.truthy(source))) or (not (JS.includes(["disguise", "iceface"], JS.getp(source, "id"))))))):
		if ((this_.illusion) and (JS.truthy(source))):
			this_.ability = ""
		var ability = (JS.getp(JS.getp(species, "abilities"), abilitySlot) if JS.truthy(JS.getp(JS.getp(species, "abilities"), abilitySlot)) else JS.getp(JS.getp(species, "abilities"), "0"))
		if ((JS.truthy(source)) or (not (JS.truthy(JS.getp(JS.getp(this_.getAbility(), "flags"), "cantsuppress"))))):
			this_.setAbility(ability, JS.NULL, JS.NULL, true)
		this_.baseAbility = JS.call_fn(this_.battle.toID, this_.battle, [ability])
	if this_.terastallized:
		this_.knownType = true
		this_.apparentType = this_.terastallized
	return true

static func _pokemon_clearVolatile_6(this_, includeSwitchFlags = null):
	if includeSwitchFlags == null:
		includeSwitchFlags = true
	this_.boosts = {"atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0, "accuracy": 0, "evasion": 0}
	this_.moveSlots = JS.arr_slice(this_.baseMoveSlots)
	this_.transformed = false
	this_.ability = this_.baseAbility
	this_.hpType = this_.baseHpType
	this_.hpPower = this_.baseHpPower
	if JS.seq(this_.canTerastallize, false):
		this_.canTerastallize = this_.teraType
	for _k1 in JS.keys(this_.volatiles):
		var i = _k1
		if JS.truthy(JS.getp(JS.getp(this_.volatiles, i), "linkedStatus")):
			this_.removeLinkedVolatiles(JS.getp(JS.getp(this_.volatiles, i), "linkedStatus"), JS.getp(JS.getp(this_.volatiles, i), "linkedPokemon"))
	if (((JS.getp(this_.species, "name") == "Eternatus-Eternamax")) and (JS.truthy(JS.getp(this_.volatiles, "dynamax")))):
		this_.volatiles = {"dynamax": JS.getp(this_.volatiles, "dynamax")}
	else:
		this_.volatiles = {}
	if includeSwitchFlags:
		this_.switchFlag = false
		this_.forceSwitchFlag = false
	this_.lastMove = JS.NULL
	this_.lastMoveEncore = JS.NULL
	this_.lastMoveUsed = JS.NULL
	this_.moveThisTurn = ""
	this_.moveLastTurnResult = null
	this_.moveThisTurnResult = null
	this_.lastDamage = 0
	this_.attackedBy = []
	this_.hurtThisTurn = JS.NULL
	this_.newlySwitched = true
	this_.beingCalledBack = false
	this_.timesAttacked = 0
	this_.volatileStaleness = null
	JS.del(this_.abilityState, "started")
	JS.del(this_.itemState, "started")
	this_.setSpecies(this_.baseSpecies)

static func _actions_canTerastallize_7(this_, pokemon = null):
	return JS.NULL

static func _actions_canMegaEvo_8(this_, pokemon = null):
	var species = pokemon.baseSpecies
	var altForme = (this_.dex.species.get_(JS.getp(JS.getp(species, "otherFormes"), 0)) if JS.truthy(JS.getp(species, "otherFormes")) else JS.getp(species, "otherFormes"))
	var item = pokemon.getItem()
	if (((((((((((((JS.to_num(this_.battle.gen) <= 7)) or (JS.call_method(this_.battle.ruleTable, "has", ["+tag:past"])))) or (JS.call_method(this_.battle.ruleTable, "has", ["+tag:future"])))) and ((null if JS.nullish(altForme) else JS.getp(altForme, "isMega"))))) and ((null if JS.nullish(altForme) else JS.getp(altForme, "requiredMove"))))) and (JS.includes(pokemon.baseMoves, JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(altForme, "requiredMove")]))))) and (not (JS.getp(item, "zMove")))):
		return JS.getp(altForme, "name")
	return ((null if JS.nullish(JS.getp(item, "megaStone")) else JS.getp(JS.getp(item, "megaStone"), JS.getp(species, "name"))) if ((null if JS.nullish(JS.getp(item, "megaStone")) else JS.getp(JS.getp(item, "megaStone"), JS.getp(species, "name")))) else JS.NULL)

static func _actions_modifyDamage_9(this_, baseDamage = null, pokemon = null, target = null, move = null, suppressMessages = null):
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
		var isSTAB = ((((JS.getp(move, "forceSTAB")) or (pokemon.hasType(type)))) or (JS.includes(pokemon.getTypes(false, true), type)))
		if isSTAB:
			stab = 1.5
		if JS.seq(pokemon.terastallized, "Stellar"):
			if ((not (JS.includes(pokemon.stellarBoostedTypes, type))) or (JS.getp(move, "stellarBoosted"))):
				stab = (2 if isSTAB else [4915, 4096])
				JS.setp(move, "stellarBoosted", true)
				if (not (JS.getp(pokemon.species, "name") == "Terapagos-Stellar")):
					pokemon.stellarBoostedTypes.append(type)
		else:
			if ((JS.seq(pokemon.terastallized, type)) and (JS.includes(pokemon.getTypes(false, true), type))):
				stab = 2
			stab = this_.battle.runEvent("ModifySTAB", pokemon, target, move, stab)
		baseDamage = this_.battle.modify(baseDamage, stab)
	var typeMod = target.runEffectiveness(move)
	typeMod = JS.call_fn(this_.battle.clampIntRange, this_.battle, [typeMod, -6, 6])
	JS.setp(target.getMoveHitData(move), "typeMod", typeMod)
	if (typeMod > 0):
		if not (suppressMessages):
			this_.battle.add("-supereffective", target, JS.min_(typeMod, 2))
		var i = 0
		while (i < typeMod):
			baseDamage = baseDamage * 2
			i = i + 1
	if (typeMod < 0):
		if not (suppressMessages):
			this_.battle.add("-resisted", target, JS.min_((-typeMod), 2))
		var i_2 = 0
		while (i_2 > typeMod):
			baseDamage = JS.invoke(tr_, [JS.div(baseDamage, 2)])
			i_2 = i_2 - 1
	if ((isCrit) and (not (suppressMessages))):
		this_.battle.add("-crit", target)
	if ((((JS.seq(pokemon.status, "brn")) and ((JS.getp(move, "category") == "Physical")))) and (not (pokemon.hasAbility("guts")))):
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

static func _actions_spreadMoveHit_10(this_, targets = null, pokemon = null, moveOrMoveName = null, hitEffect = null, isSecondary = null, isSelf = null):
	var target = JS.getp(targets, 0)
	var damage = []
	var _it1 = JS.iter(range(targets.size()))
	var _i2 = 0
	while _i2 < _it1.size():
		var i = _it1[_i2]
		_i2 += 1
		JS.setp(damage, i, true)
	var move = this_.dex.getActiveMove(moveOrMoveName)
	var hitResult = true
	var moveData = hitEffect
	if not (JS.truthy(moveData)):
		moveData = move
	if not (JS.truthy(JS.getp(moveData, "flags"))):
		JS.setp(moveData, "flags", {})
	if (((JS.getp(move, "target") == "all")) and (not (isSelf))):
		hitResult = this_.battle.singleEvent("TryHitField", moveData, {}, (target if (target) else JS.NULL), pokemon, move)
	elif (((((((JS.getp(move, "target") == "foeSide")) or ((JS.getp(move, "target") == "allySide")))) or ((JS.getp(move, "target") == "allyTeam")))) and (not (isSelf))):
		hitResult = this_.battle.singleEvent("TryHitSide", moveData, {}, (target if (target) else JS.NULL), pokemon, move)
	elif target:
		hitResult = this_.battle.singleEvent("TryHit", moveData, {}, target, pokemon, move)
	if not (JS.truthy(hitResult)):
		if JS.seq(hitResult, false):
			this_.battle.add("-fail", pokemon)
			this_.battle.attrLastMove("[still]")
		return [[false], targets]
	if ((not (isSecondary)) and (not (isSelf))):
		if (((((((not (JS.getp(move, "target") == "all"))) and ((not (JS.getp(move, "target") == "allyTeam"))))) and ((not (JS.getp(move, "target") == "allySide"))))) and ((not (JS.getp(move, "target") == "foeSide")))):
			damage = this_.tryPrimaryHitEvent(damage, targets, pokemon, move, moveData, isSecondary)
	var _it3 = JS.iter(range(targets.size()))
	var _i4 = 0
	while _i4 < _it3.size():
		var i_2 = _it3[_i4]
		_i4 += 1
		if JS.seq(JS.getp(damage, i_2), this_.battle.HIT_SUBSTITUTE):
			JS.setp(damage, i_2, true)
			JS.setp(targets, i_2, JS.NULL)
		if ((((JS.getp(targets, i_2)) and (isSecondary))) and (not (JS.truthy(JS.getp(moveData, "self"))))):
			JS.setp(damage, i_2, true)
		if not (JS.truthy(JS.getp(damage, i_2))):
			JS.setp(targets, i_2, false)
	damage = this_.getSpreadDamage(damage, targets, pokemon, move, moveData, isSecondary, isSelf)
	var _it5 = JS.iter(range(targets.size()))
	var _i6 = 0
	while _i6 < _it5.size():
		var i_3 = _it5[_i6]
		_i6 += 1
		if JS.seq(JS.getp(damage, i_3), false):
			JS.setp(targets, i_3, false)
	damage = this_.battle.spreadDamage(damage, targets, pokemon, move)
	var _it7 = JS.iter(range(targets.size()))
	var _i8 = 0
	while _i8 < _it7.size():
		var i_4 = _it7[_i8]
		_i8 += 1
		if JS.seq(JS.getp(damage, i_4), false):
			JS.setp(targets, i_4, false)
	damage = this_.runMoveEffects(damage, targets, pokemon, move, moveData, isSecondary, isSelf)
	var _it9 = JS.iter(range(targets.size()))
	var _i10 = 0
	while _i10 < _it9.size():
		var i_5 = _it9[_i10]
		_i10 += 1
		if ((not (JS.truthy(JS.getp(damage, i_5)))) and ((not JS.seq(JS.getp(damage, i_5), 0)))):
			JS.setp(targets, i_5, false)
	var activeTarget = this_.battle.activeTarget
	if ((JS.truthy(JS.getp(moveData, "self"))) and (not (JS.getp(move, "selfDropped")))):
		this_.selfDrops(targets, pokemon, move, moveData, isSecondary)
	if JS.truthy(JS.getp(moveData, "secondaries")):
		this_.secondaries(targets, pokemon, move, moveData, isSelf)
	this_.battle.activeTarget = activeTarget
	if JS.getp(moveData, "forceSwitch"):
		damage = this_.forceSwitch(damage, targets, pokemon, move)
	var _it11 = JS.iter(range(targets.size()))
	var _i12 = 0
	while _i12 < _it11.size():
		var i_6 = _it11[_i12]
		_i12 += 1
		if ((not (JS.truthy(JS.getp(damage, i_6)))) and ((not JS.seq(JS.getp(damage, i_6), 0)))):
			JS.setp(targets, i_6, false)
	var damagedTargets = []
	var damagedDamage = []
	var _it13 = JS.iter(JS.entries_of(targets))
	var _i14 = 0
	while _i14 < _it13.size():
		var _t15 = _it13[_i14]
		var i_7 = JS.getp(_t15, 0)
		var t = JS.getp(_t15, 1)
		_i14 += 1
		if (((JS.type_of(JS.getp(damage, i_7)) == "number")) and (t)):
			damagedTargets.append(t)
			damagedDamage.append(JS.getp(damage, i_7))
	var pokemonOriginalHP = pokemon.hp
	if ((((JS.truthy(damagedDamage.size())) and (not (isSecondary)))) and (not (isSelf))):
		if (JS.to_num(this_.battle.gen) >= 5):
			this_.battle.runEvent("DamagingHit", damagedTargets, pokemon, move, damagedDamage)
		if JS.truthy(JS.getp(moveData, "onAfterHit")):
			var _it16 = damagedTargets
			var _i17 = 0
			while _i17 < _it16.size():
				var t_2 = _it16[_i17]
				_i17 += 1
				this_.battle.singleEvent("AfterHit", moveData, {}, t_2, pokemon, move)
		if (JS.to_num(this_.battle.gen) < 5):
			this_.battle.runEvent("DamagingHit", damagedTargets, pokemon, move, damagedDamage)
		this_.battle.runEvent("EmergencyExit", pokemon, null, null, pokemonOriginalHP)
	return [damage, targets]

static func _actions_hitStepMoveHitLoop_11(this_, targets = null, pokemon = null, move = null):
	var damage = []
	var _it1 = JS.iter(range(targets.size()))
	var _i2 = 0
	while _i2 < _it1.size():
		var i = _it1[_i2]
		_i2 += 1
		JS.setp(damage, i, 0)
	JS.setp(move, "totalDamage", 0)
	pokemon.lastDamage = 0
	var targetHits = (JS.getp(move, "multihit") if JS.truthy(JS.getp(move, "multihit")) else 1)
	if (targetHits is Array):
		if ((JS.seq(JS.getp(targetHits, 0), 2)) and (JS.seq(JS.getp(targetHits, 1), 5))):
			if (JS.to_num(this_.battle.gen) >= 5):
				targetHits = this_.battle.sample([2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 4, 4, 4, 5, 5, 5])
				if (((targetHits < 4)) and (pokemon.hasItem("loadeddice"))):
					targetHits = (5 - this_.battle.random(2))
			else:
				targetHits = this_.battle.sample([2, 2, 2, 3, 3, 3, 4, 5])
		else:
			targetHits = this_.battle.random(JS.getp(targetHits, 0), JS.add(JS.getp(targetHits, 1), 1))
	if ((JS.seq(targetHits, 10)) and (pokemon.hasItem("loadeddice"))):
		targetHits = targetHits - this_.battle.random(7)
	targetHits = JS.floor_(targetHits)
	var nullDamage = true
	var moveDamage = []
	var isSleepUsable = (JS.getp(move, "sleepUsable") if (JS.getp(move, "sleepUsable")) else JS.getp(this_.dex.moves.get_(JS.getp(move, "sourceEffect")), "sleepUsable"))
	var targetsCopy = [JS.arr_slice(targets, 0)]
	var hit = null
	hit = 1
	while (hit <= targetHits):
		if JS.includes(damage, false):
			break
		if (((((hit > 1)) and (JS.seq(pokemon.status, "slp")))) and (((not (isSleepUsable)) or (JS.seq(this_.battle.gen, 4))))):
			break
		var _f3 = func(target = null):
			return (not JS.truthy((null if JS.nullish(target) else target.hp)))
		if JS.every(targets, _f3):
			break
		JS.setp(move, "hit", hit)
		JS.setp(move, "lastHit", JS.seq(JS.getp(move, "hit"), targetHits))
		if ((JS.getp(move, "smartTarget")) and ((targets.size() > 1))):
			targetsCopy[0] = [JS.getp(targets, (hit - 1))]
			damage = [JS.getp(damage, (hit - 1))]
		else:
			targetsCopy[0] = JS.arr_slice(targets, 0)
		var target_2 = JS.getp(targetsCopy[0], 0)
		if ((target_2) and ((JS.type_of(JS.getp(move, "smartTarget")) == "boolean"))):
			if (hit > 1):
				this_.battle.addMove("-anim", pokemon, JS.getp(move, "name"), target_2)
			else:
				this_.battle.retargetLastMove(target_2)
		if ((((target_2) and (JS.getp(move, "multiaccuracy")))) and ((hit > 1))):
			var accuracy = JS.getp(move, "accuracy")
			var boostTable = [1, JS.div(4, 3), JS.div(5, 3), 2, JS.div(7, 3), JS.div(8, 3), 3]
			if (not JS.seq(accuracy, true)):
				if not (JS.getp(move, "ignoreAccuracy")):
					var boosts = this_.battle.runEvent("ModifyBoost", pokemon, JS.NULL, JS.NULL, JS.merge([pokemon.boosts]))
					var boost = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.getp(boosts, "accuracy"), -6, 6])
					if (boost > 0):
						accuracy = accuracy * JS.to_num(JS.getp(boostTable, boost))
					else:
						accuracy = JS.div(accuracy, JS.getp(boostTable, (-boost)))
				if not (JS.getp(move, "ignoreEvasion")):
					var boosts_2 = this_.battle.runEvent("ModifyBoost", target_2, JS.NULL, JS.NULL, JS.merge([target_2.boosts]))
					var boost_2 = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.getp(boosts_2, "evasion"), -6, 6])
					if (boost_2 > 0):
						accuracy = JS.div(accuracy, JS.getp(boostTable, boost_2))
					elif (boost_2 < 0):
						accuracy = accuracy * JS.to_num(JS.getp(boostTable, (-boost_2)))
			accuracy = this_.battle.runEvent("ModifyAccuracy", target_2, pokemon, move, accuracy)
			if not (JS.getp(move, "alwaysHit")):
				accuracy = this_.battle.runEvent("Accuracy", target_2, pokemon, move, accuracy)
				if (((not JS.seq(accuracy, true))) and (not (this_.battle.randomChance(accuracy, 100)))):
					break
		var moveData = move
		if not (JS.truthy(JS.getp(moveData, "flags"))):
			JS.setp(moveData, "flags", {})
		var moveDamageThisHit = null
		var _t4 = this_.spreadMoveHit(targetsCopy[0], pokemon, move, moveData)
		moveDamageThisHit = JS.getp(_t4, 0)
		targetsCopy[0] = JS.getp(_t4, 1)
		if JS.getp(move, "smartTarget"):
			JS.push(moveDamage, JS.iter(moveDamageThisHit))
		else:
			moveDamage = moveDamageThisHit
		var _f5 = func(val = null):
			return (not JS.seq(val, false))
		if not (JS.some(moveDamage, _f5)):
			break
		nullDamage = false
		var _it6 = JS.iter(JS.entries_of(moveDamage))
		var _i7 = 0
		while _i7 < _it6.size():
			var _t8 = _it6[_i7]
			var i_2 = JS.getp(_t8, 0)
			var md = JS.getp(_t8, 1)
			_i7 += 1
			if ((JS.getp(move, "smartTarget")) and ((not JS.seq(i_2, (hit - 1))))):
				continue
			JS.setp(damage, i_2, (0 if ((JS.seq(md, true)) or (not (JS.truthy(md)))) else md))
			JS.setp(move, "totalDamage", JS.getp(move, "totalDamage") + JS.getp(damage, i_2))
		this_.battle.eachEvent("Update")
		if ((not (JS.truthy(pokemon.hp))) and (JS.seq(targets.size(), 1))):
			hit = hit + 1
			break
		hit = hit + 1
	if JS.seq(hit, 1):
		return JS.fill(damage, false)
	if nullDamage:
		JS.fill(damage, false)
	this_.battle.resolveFaints({"checkWin": (not JS.truthy(pokemon.hp))})
	if ((((JS.truthy(JS.getp(move, "multihit"))) and ((not (JS.type_of(JS.getp(move, "smartTarget")) == "boolean"))))) and (not (((JS.seq(JS.getp(move, "hit"), 1)) and (JS.seq(JS.getp(move, "multihitType"), "parentalbond")))))):
		this_.battle.add("-hitcount", JS.getp(targets, 0), (hit - 1))
	var _f9 = func(val_2 = null, i_3 = null):
		return ((JS.seq(val_2, 0)) and (not (not (JS.getp(targetsCopy[0], i_3)))))
	if ((JS.truthy(JS.getp(move, "totalDamage"))) or (((JS.getp(move, "struggleRecoil")) and (JS.some(damage, _f9))))):
		this_.applyRecoilDamage(JS.getp(move, "totalDamage"), move, pokemon)
	if JS.getp(move, "smartTarget"):
		targetsCopy[0] = JS.arr_slice(targets, 0)
	var _it10 = JS.iter(JS.entries_of(targetsCopy[0]))
	var _i11 = 0
	while _i11 < _it10.size():
		var _t12 = _it10[_i11]
		var i_4 = JS.getp(_t12, 0)
		var target_3 = JS.getp(_t12, 1)
		_i11 += 1
		if ((target_3) and ((not JS.seq(pokemon, target_3)))):
			target_3.gotAttacked(move, JS.getp(moveDamage, i_4), pokemon)
			if (JS.type_of(JS.getp(moveDamage, i_4)) == "number"):
				target_3.timesAttacked = target_3.timesAttacked + (1 if JS.getp(move, "smartTarget") else (hit - 1))
	if ((JS.getp(move, "ohko")) and (not (JS.truthy(JS.getp(targets, 0).hp)))):
		this_.battle.add("-ohko")
	var _f13 = func(val_3 = null):
		return ((not (not (JS.truthy(val_3)))) or (JS.seq(val_3, 0)))
	if not (JS.some(damage, _f13)):
		return damage
	this_.battle.eachEvent("Update")
	var _f14 = func(val_4 = null):
		return (not not (val_4))
	this_.afterMoveSecondaryEvent(JS.filter(targetsCopy[0], _f14), pokemon, move)
	var _it15 = JS.iter(JS.entries_of(damage))
	var _i16 = 0
	while _i16 < _it15.size():
		var _t17 = _it15[_i16]
		var i_5 = JS.getp(_t17, 0)
		var d = JS.getp(_t17, 1)
		_i16 += 1
		var curDamage = (JS.getp(move, "totalDamage") if JS.seq(targets.size(), 1) else d)
		if (((JS.type_of(curDamage) == "number")) and (JS.truthy(JS.getp(targets, i_5).hp))):
			var targetHPBeforeDamage = (((JS.getp(targets, i_5).hurtThisTurn if JS.truthy(JS.getp(targets, i_5).hurtThisTurn) else 0)) + curDamage)
			this_.battle.runEvent("EmergencyExit", JS.getp(targets, i_5), pokemon, null, targetHPBeforeDamage)
	return damage

