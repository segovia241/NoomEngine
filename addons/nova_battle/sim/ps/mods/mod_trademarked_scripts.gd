class_name PSModTrademarkedScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/trademarked/scripts.ts.

static var Scripts: Dictionary = {
	"gen": 9,
	"inherit": "gen9",
	"endTurn": JSFunction.new(PSModTrademarkedScripts._Scripts_endTurn_1, true),
	"pokemon": {"getAbility": JSFunction.new(PSModTrademarkedScripts._pokemon_getAbility_2, true), "transformInto": JSFunction.new(PSModTrademarkedScripts._pokemon_transformInto_3, true)},
}

static func _Scripts_endTurn_1(this_):
	this_.turn = JS.to_num(this_.turn) + 1
	this_.lastSuccessfulMoveThisTurn = JS.NULL
	var _it1 = this_.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		JS.setp(pokemon.m, "trademarkUsedThisTurn", false)
		pokemon.switchFlag = false
		pokemon.forceSwitchFlag = false
	var dynamaxEnding = []
	var _it3 = this_.getAllActive()
	var _i4 = 0
	while _i4 < _it3.size():
		var pokemon_2 = _it3[_i4]
		_i4 += 1
		if (JS.to_num((null if JS.nullish(JS.getp(pokemon_2.volatiles, "dynamax")) else JS.getp(JS.getp(pokemon_2.volatiles, "dynamax"), "turns"))) <= 0):
			dynamaxEnding.append(pokemon_2)
	if (dynamaxEnding.size() > 1):
		this_.updateSpeed()
		this_.speedSort(dynamaxEnding)
	var _it5 = dynamaxEnding
	var _i6 = 0
	while _i6 < _it5.size():
		var pokemon_3 = _it5[_i6]
		_i6 += 1
		pokemon_3.removeVolatile("dynamax")
	if JS.seq(this_.gen, 1):
		var _it7 = this_.getAllActive()
		var _i8 = 0
		while _i8 < _it7.size():
			var pokemon_4 = _it7[_i8]
			_i8 += 1
			if JS.truthy(JS.getp(pokemon_4.volatiles, "partialtrappinglock")):
				var target = JS.getp(JS.getp(pokemon_4.volatiles, "partialtrappinglock"), "locked")
				if (((JS.to_num(JS.getp(target, "hp")) <= 0)) or (not (JS.truthy(JS.getp(JS.getp(target, "volatiles"), "partiallytrapped"))))):
					JS.del(pokemon_4.volatiles, "partialtrappinglock")
			if JS.truthy(JS.getp(pokemon_4.volatiles, "partiallytrapped")):
				var source = JS.getp(JS.getp(pokemon_4.volatiles, "partiallytrapped"), "source")
				if (((JS.to_num(JS.getp(source, "hp")) <= 0)) or (not (JS.truthy(JS.getp(JS.getp(source, "volatiles"), "partialtrappinglock"))))):
					JS.del(pokemon_4.volatiles, "partiallytrapped")
	var trappedBySide = []
	var stalenessBySide = []
	var _it9 = this_.sides
	var _i10 = 0
	while _i10 < _it9.size():
		var side = _it9[_i10]
		_i10 += 1
		var sideTrapped = true
		var sideStaleness = null
		var _it11 = side.active
		var _i12 = 0
		while _i12 < _it11.size():
			var pokemon_5 = _it11[_i12]
			_i12 += 1
			if not (pokemon_5):
				continue
			pokemon_5.moveThisTurn = ""
			pokemon_5.newlySwitched = false
			pokemon_5.moveLastTurnResult = pokemon_5.moveThisTurnResult
			pokemon_5.moveThisTurnResult = null
			if (not JS.seq(this_.turn, 1)):
				pokemon_5.usedItemThisTurn = false
				pokemon_5.statsRaisedThisTurn = false
				pokemon_5.statsLoweredThisTurn = false
				pokemon_5.hurtThisTurn = JS.NULL
			pokemon_5.maybeDisabled = false
			pokemon_5.maybeLocked = false
			var _it13 = pokemon_5.moveSlots
			var _i14 = 0
			while _i14 < _it13.size():
				var moveSlot = _it13[_i14]
				_i14 += 1
				JS.setp(moveSlot, "disabled", false)
				JS.setp(moveSlot, "disabledSource", "")
			this_.runEvent("DisableMove", pokemon_5)
			var _it15 = pokemon_5.moveSlots
			var _i16 = 0
			while _i16 < _it15.size():
				var moveSlot_2 = _it15[_i16]
				_i16 += 1
				var activeMove = this_.dex.getActiveMove(JS.getp(moveSlot_2, "id"))
				this_.singleEvent("DisableMove", activeMove, JS.NULL, pokemon_5)
				if ((JS.truthy(JS.getp(JS.getp(activeMove, "flags"), "cantusetwice"))) and (JS.seq((null if JS.nullish(pokemon_5.lastMove) else JS.getp(pokemon_5.lastMove, "id")), JS.getp(moveSlot_2, "id")))):
					pokemon_5.disableMove(JS.getp(pokemon_5.lastMove, "id"))
			if ((JS.truthy(pokemon_5.getLastAttackedBy())) and ((JS.to_num(this_.gen) >= 7))):
				pokemon_5.knownType = true
			var i = (pokemon_5.attackedBy.size() - 1)
			while (i >= 0):
				var attack = JS.getp(pokemon_5.attackedBy, i)
				if JS.getp(attack, "source").isActive:
					JS.setp(attack, "thisTurn", false)
				else:
					JS.splice(pokemon_5.attackedBy, JS.index_of(pokemon_5.attackedBy, attack), 1, [])
				i = i - 1
			if (((JS.to_num(this_.gen) >= 7)) and (not (pokemon_5.terastallized))):
				var seenPokemon = (pokemon_5.illusion if (pokemon_5.illusion) else pokemon_5)
				var realTypeString = JS.join(seenPokemon.getTypes(true), "/")
				if (not JS.seq(realTypeString, seenPokemon.apparentType)):
					this_.add("-start", pokemon_5, "typechange", realTypeString, "[silent]")
					seenPokemon.apparentType = realTypeString
					if pokemon_5.addedType:
						this_.add("-start", pokemon_5, "typeadd", pokemon_5.addedType, "[silent]")
			pokemon_5.maybeTrapped = false
			pokemon_5.trapped = pokemon_5.maybeTrapped
			this_.runEvent("TrapPokemon", pokemon_5)
			if ((not (pokemon_5.knownType)) or (this_.dex.getImmunity("trapped", pokemon_5))):
				this_.runEvent("MaybeTrapPokemon", pokemon_5)
			if (JS.to_num(this_.gen) > 2):
				var _it17 = pokemon_5.foes()
				var _i18 = 0
				while _i18 < _it17.size():
					var source_2 = _it17[_i18]
					_i18 += 1
					var species = ((source_2.illusion if (source_2.illusion) else source_2)).species
					if not (JS.truthy(JS.getp(species, "abilities"))):
						continue
					for _k19 in JS.keys(JS.getp(species, "abilities")):
						var abilitySlot = _k19
						var abilityName = JS.getp(JS.getp(species, "abilities"), abilitySlot)
						if JS.seq(abilityName, source_2.ability):
							continue
						var ruleTable = this_.ruleTable
						if ((((JS.call_method(ruleTable, "has", ["+hackmons"])) or (not (JS.call_method(ruleTable, "has", ["obtainableabilities"]))))) and (not (JS.getp(this_.format, "team")))):
							continue
						elif (((abilitySlot == "H")) and (JS.getp(species, "unreleasedHidden"))):
							continue
						var ability = this_.dex.abilities.get_(abilityName)
						if JS.call_method(ruleTable, "has", [("-ability:" + JS.string(JS.getp(ability, "id")))]):
							continue
						if ((pokemon_5.knownType) and (not (this_.dex.getImmunity("trapped", pokemon_5)))):
							continue
						this_.singleEvent("FoeMaybeTrapPokemon", ability, {}, pokemon_5, source_2)
			if pokemon_5.fainted:
				continue
			sideTrapped = ((sideTrapped) and (pokemon_5.trapped))
			var staleness = (pokemon_5.volatileStaleness if (pokemon_5.volatileStaleness) else pokemon_5.staleness)
			if staleness:
				sideStaleness = (sideStaleness if JS.seq(sideStaleness, "external") else staleness)
			pokemon_5.activeTurns = JS.to_num(pokemon_5.activeTurns) + 1
		trappedBySide.append(sideTrapped)
		stalenessBySide.append(sideStaleness)
		side.faintedLastTurn = side.faintedThisTurn
		side.faintedThisTurn = JS.NULL
	if this_.maybeTriggerEndlessBattleClause(trappedBySide, stalenessBySide):
		return null
	var _f20 = func(side_2 = null):
		return JS.seq(side_2.pokemonLeft, 1)
	if (((this_.gameType == "triples")) and (JS.every(this_.sides, _f20))):
		var actives = this_.getAllActive()
		if (((actives.size() > 1)) and (not (JS.getp(actives, 0).isAdjacent(JS.getp(actives, 1))))):
			this_.swapPosition(JS.getp(actives, 0), 1, "[silent]")
			this_.swapPosition(JS.getp(actives, 1), 1, "[silent]")
			this_.add("-center")
	this_.add("turn", this_.turn)
	if (this_.gameType == "multi"):
		var _it21 = this_.sides
		var _i22 = 0
		while _i22 < _it21.size():
			var side_3 = _it21[_i22]
			_i22 += 1
			if side_3.canDynamaxNow():
				if JS.seq(this_.turn, 1):
					this_.addSplit(side_3.id, ["-candynamax", side_3.id])
				else:
					this_.add("-candynamax", side_3.id)
	if JS.seq(this_.gen, 2):
		this_.quickClawRoll = this_.randomChance(60, 256)
	if JS.seq(this_.gen, 3):
		this_.quickClawRoll = this_.randomChance(1, 5)
	this_.makeRequest("move")

static func _pokemon_getAbility_2(this_):
	var move = this_.battle.dex.moves.get_(JS.call_fn(this_.battle.toID, this_.battle, [this_.ability]))
	if not (JS.getp(move, "exists")):
		return JS.call_fn(JS.getp(this_, "getAbility"), this_, [])
	var _t3 = {}
	var _t4 = ("ability: " + JS.getp(move, "name"))
	var _f1 = func(pokemon = null):
		if JS.truthy(JS.getp(pokemon.m, "trademarkUsedThisTurn")):
			this_.add("cant", pokemon, ("ability: " + JS.getp(move, "name")))
			this_.add("-hint", "Each Pokemon can use a trademark only once per turn to prevent infinite loops.")
		else:
			JS.setp(pokemon.m, "trademarkUsedThisTurn", true)
			var trademark = this_.dex.getActiveMove(JS.getp(move, "id"))
			JS.setp(trademark, "accuracy", true)
			this_.actions.useMove(trademark, pokemon)
			if JS.seq((null if JS.nullish(JS.getp(pokemon.volatiles, "choicelock")) else JS.getp(JS.getp(pokemon.volatiles, "choicelock"), "move")), JS.getp(trademark, "id")):
				this_.debug("removing choicelock caused by trademark")
				pokemon.removeVolatile("choicelock")
	var _f2 = func():
		return JS.getp(move, "name")
	return {"id": JS.getp(move, "id"), "name": JS.getp(move, "name"), "flags": _t3, "fullname": _t4, "effectType": "Ability", "onStart": _f1, "toString": _f2}

static func _pokemon_transformInto_3(this_, pokemon = null, effect = null):
	var species = pokemon.species
	if ((((((((((((((((pokemon.fainted) or (this_.illusion))) or (pokemon.illusion))) or (((JS.truthy(JS.getp(pokemon.volatiles, "substitute"))) and ((JS.to_num(this_.battle.gen) >= 5)))))) or (((pokemon.transformed) and ((JS.to_num(this_.battle.gen) >= 2)))))) or (((this_.transformed) and ((JS.to_num(this_.battle.gen) >= 5)))))) or ((JS.getp(species, "name") == "Eternatus-Eternamax")))) or (((JS.includes(["Ogerpon", "Terapagos"], JS.getp(species, "baseSpecies"))) and (((this_.terastallized) or (pokemon.terastallized))))))) or (JS.seq(this_.terastallized, "Stellar"))):
		return false
	if (((this_.battle.dex.currentMod == "gen1stadium")) and ((((JS.getp(species, "name") == "Ditto")) or ((((JS.getp(this_.species, "name") == "Ditto")) and (JS.includes(pokemon.moves, "transform"))))))):
		return false
	if not (JS.truthy(this_.setSpecies(species, effect, true))):
		return false
	this_.transformed = true
	this_.weighthg = pokemon.weighthg
	var types = pokemon.getTypes(true, true)
	this_.setType((JS.getp(JS.getp(pokemon.volatiles, "roost"), "typeWas") if JS.truthy(JS.getp(pokemon.volatiles, "roost")) else types), true)
	this_.addedType = pokemon.addedType
	this_.knownType = ((this_.isAlly(pokemon)) and (pokemon.knownType))
	this_.apparentType = pokemon.apparentType
	var statName = null
	for _k1 in JS.keys(this_.storedStats):
		statName = _k1
		JS.setp(this_.storedStats, statName, JS.getp(pokemon.storedStats, statName))
		if JS.truthy(this_.modifiedStats):
			JS.setp(this_.modifiedStats, statName, JS.getp(pokemon.modifiedStats, statName))
	this_.moveSlots = []
	this_.hpType = ((this_.hpType if (JS.to_num(this_.battle.gen) >= 5) else pokemon.hpType))
	this_.hpPower = ((this_.hpPower if (JS.to_num(this_.battle.gen) >= 5) else pokemon.hpPower))
	this_.timesAttacked = pokemon.timesAttacked
	var _it2 = JS.iter(JS.entries_of(pokemon.moveSlots))
	var _i3 = 0
	while _i3 < _it2.size():
		var _t4 = _it2[_i3]
		var i = JS.getp(_t4, 0)
		var moveSlot = JS.getp(_t4, 1)
		_i3 += 1
		var moveName = JS.getp(moveSlot, "move")
		if JS.seq(JS.getp(moveSlot, "id"), "hiddenpower"):
			moveName = ("Hidden Power " + this_.hpType)
		var move = this_.battle.dex.moves.get_(JS.getp(moveSlot, "id"))
		var pp = JS.min_(5, JS.getp(move, "pp"))
		this_.moveSlots.append({"move": moveName, "id": JS.getp(moveSlot, "id"), "pp": pp, "maxpp": (pp if (JS.to_num(this_.battle.gen) >= 5) else this_.battle.calculatePP(move, (JS.getp(this_.ppUps, i) if JS.truthy(JS.getp(this_.ppUps, i)) else 0))), "target": JS.getp(moveSlot, "target"), "disabled": false, "used": false, "virtual": true})
	var boostName = null
	for _k5 in JS.keys(pokemon.boosts):
		boostName = _k5
		JS.setp(this_.boosts, boostName, JS.getp(pokemon.boosts, boostName))
	if (JS.to_num(this_.battle.gen) >= 6):
		var volatilesToCopy = ["dragoncheer", "focusenergy", "gmaxchistrike", "laserfocus"]
		var _it6 = volatilesToCopy
		var _i7 = 0
		while _i7 < _it6.size():
			var volatile = _it6[_i7]
			_i7 += 1
			this_.removeVolatile(volatile)
		var _it8 = volatilesToCopy
		var _i9 = 0
		while _i9 < _it8.size():
			var volatile_2 = _it8[_i9]
			_i9 += 1
			if JS.truthy(JS.getp(pokemon.volatiles, volatile_2)):
				this_.addVolatile(volatile_2)
				if (volatile_2 == "gmaxchistrike"):
					JS.setp(JS.getp(this_.volatiles, volatile_2), "layers", JS.getp(JS.getp(pokemon.volatiles, volatile_2), "layers"))
				if (volatile_2 == "dragoncheer"):
					JS.setp(JS.getp(this_.volatiles, volatile_2), "hasDragonType", JS.getp(JS.getp(pokemon.volatiles, volatile_2), "hasDragonType"))
	if JS.truthy(effect):
		this_.battle.add("-transform", this_, pokemon, ("[from] " + JS.getp(effect, "fullname")))
	else:
		this_.battle.add("-transform", this_, pokemon)
	if this_.terastallized:
		this_.knownType = true
		this_.apparentType = this_.terastallized
	if (JS.to_num(this_.battle.gen) > 2):
		this_.setAbility(pokemon.getAbility(), this_, JS.NULL, true, true)
	if JS.seq(this_.battle.gen, 4):
		if JS.seq(JS.getp(this_.species, "num"), 487):
			if (((JS.getp(this_.species, "name") == "Giratina")) and (JS.seq(this_.item, "griseousorb"))):
				this_.formeChange("Giratina-Origin")
			elif (((JS.getp(this_.species, "name") == "Giratina-Origin")) and ((not JS.seq(this_.item, "griseousorb")))):
				this_.formeChange("Giratina")
		if JS.seq(JS.getp(this_.species, "num"), 493):
			var item = this_.getItem()
			var targetForme = ((("Arceus-" + JS.getp(item, "onPlate")) if (null if JS.nullish(item) else JS.getp(item, "onPlate")) else "Arceus"))
			if (not JS.seq(JS.getp(this_.species, "name"), targetForme)):
				this_.formeChange(targetForme)
	if (((JS.getp(this_.species, "baseSpecies") == "Ogerpon")) and (this_.canTerastallize)):
		this_.canTerastallize = false
	if (((JS.getp(this_.species, "baseSpecies") == "Terapagos")) and (this_.canTerastallize)):
		this_.canTerastallize = false
	return true

