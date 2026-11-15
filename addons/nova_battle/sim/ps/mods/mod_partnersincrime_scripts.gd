class_name PSModPartnersincrimeScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/partnersincrime/scripts.ts.

static var Scripts: Dictionary = {
	"gen": 9,
	"inherit": "gen9",
	"fieldEvent": JSFunction.new(PSModPartnersincrimeScripts._Scripts_fieldEvent_1, true),
	"endTurn": JSFunction.new(PSModPartnersincrimeScripts._Scripts_endTurn_2, true),
	"pokemon": {"setAbility": JSFunction.new(PSModPartnersincrimeScripts._pokemon_setAbility_3, true), "hasAbility": JSFunction.new(PSModPartnersincrimeScripts._pokemon_hasAbility_4, true), "transformInto": JSFunction.new(PSModPartnersincrimeScripts._pokemon_transformInto_5, true), "deductPP": JSFunction.new(PSModPartnersincrimeScripts._pokemon_deductPP_6, true)},
}

static func _Scripts_fieldEvent_1(this_, eventid = null, targets = null):
	var callbackName = ("on" + eventid)
	var getKey = null
	if (eventid == "Residual"):
		getKey = "duration"
	var handlers = this_.findFieldEventHandlers(this_.field, ("onField" + eventid), getKey)
	var _it1 = this_.sides
	var _i2 = 0
	while _i2 < _it1.size():
		var side = _it1[_i2]
		_i2 += 1
		if (((JS.to_num(side.n) < 2)) or (not (side.allySide))):
			handlers = JS.concat(handlers, [this_.findSideEventHandlers(side, ("onSide" + eventid), getKey)])
		var _it3 = side.active
		var _i4 = 0
		while _i4 < _it3.size():
			var active = _it3[_i4]
			_i4 += 1
			if not (active):
				continue
			if (eventid == "SwitchIn"):
				handlers = JS.concat(handlers, [this_.findPokemonEventHandlers(active, ("onAny" + eventid))])
			if ((JS.truthy(targets)) and (not (JS.includes(targets, active)))):
				continue
			var _f5 = func(mon = null):
				return ((((mon) and ((not JS.seq(mon, active))))) and (not (mon.fainted)))
			var ally = JS.find(active.side.active, _f5)
			if (((((((eventid == "SwitchIn")) and ((null if JS.nullish(ally) else JS.getp(ally.m, "innate"))))) and (JS.truthy(targets)))) and (not (JS.includes(targets, ally)))):
				var volatileState = JS.getp(ally.volatiles, JS.getp(ally.m, "innate"))
				if JS.truthy(volatileState):
					var volatile = this_.dex.conditions.getByID(JS.getp(ally.m, "innate"))
					var callback = JS.getp(volatile, callbackName)
					if (((((JS.to_num(this_.gen) >= 5)) and (not (JS.truthy(JS.getp(volatile, "onSwitchIn")))))) and (not (JS.truthy(JS.getp(volatile, "onAnySwitchIn"))))):
						callback = JS.getp(volatile, "onStart")
					if (not (callback == null)):
						var allyHandler = this_.resolvePriority({"effect": volatile, "callback": callback, "state": volatileState, "end": Callable(ally, "removeVolatile"), "effectHolder": ally}, callbackName)
						JS.setp(allyHandler, "speed", JS.getp(this_.resolvePriority({"effect": volatile, "callback": callback, "state": volatileState, "end": Callable(ally, "removeVolatile"), "effectHolder": active}, callbackName), "speed"))
						handlers.append(allyHandler)
			handlers = JS.concat(handlers, [this_.findPokemonEventHandlers(active, callbackName, getKey)])
			handlers = JS.concat(handlers, [this_.findSideEventHandlers(side, callbackName, null, active)])
			handlers = JS.concat(handlers, [this_.findFieldEventHandlers(this_.field, callbackName, null, active)])
			handlers = JS.concat(handlers, [this_.findBattleEventHandlers(callbackName, getKey, active)])
	this_.speedSort(handlers)
	while JS.truthy(handlers.size()):
		var handler = JS.getp(handlers, 0)
		handlers.pop_front()
		var effect = JS.getp(handler, "effect")
		if ((JS.getp((JS.getp(handler, "effectHolder")), "fainted")) or ((null if JS.nullish(((null if JS.nullish(JS.getp(handler, "state")) else JS.getp(JS.getp(handler, "state"), "pic")))) else JS.getp(((null if JS.nullish(JS.getp(handler, "state")) else JS.getp(JS.getp(handler, "state"), "pic"))), "fainted")))):
			if not (JS.truthy((null if JS.nullish(JS.getp(handler, "state")) else JS.getp(JS.getp(handler, "state"), "isSlotCondition")))):
				continue
		if (((((eventid == "Residual")) and (JS.truthy(JS.getp(handler, "end"))))) and (JS.truthy((null if JS.nullish(JS.getp(handler, "state")) else JS.getp(JS.getp(handler, "state"), "duration"))))):
			JS.setp(JS.getp(handler, "state"), "duration", JS.to_num(JS.getp(JS.getp(handler, "state"), "duration")) - 1)
			if not (JS.truthy(JS.getp(JS.getp(handler, "state"), "duration"))):
				var endCallArgs = (JS.getp(handler, "endCallArgs") if JS.truthy(JS.getp(handler, "endCallArgs")) else [JS.getp(handler, "effectHolder"), JS.getp(effect, "id")])
				JS.call_method(JS.getp(handler, "end"), "call", (JS.iter(endCallArgs)))
				if this_.ended:
					return null
				continue
		if ((null if JS.nullish(JS.getp(handler, "state")) else JS.getp(JS.getp(handler, "state"), "target")) is PSPokemon):
			var expectedStateLocation = null
			if (((JS.getp(effect, "effectType") == "Ability")) and (not (JS.getp(JS.getp(handler, "state"), "id").begins_with("ability:")))):
				expectedStateLocation = JS.getp(JS.getp(handler, "state"), "target").abilityState
			elif (((JS.getp(effect, "effectType") == "Item")) and (not (JS.getp(JS.getp(handler, "state"), "id").begins_with("item:")))):
				expectedStateLocation = JS.getp(JS.getp(handler, "state"), "target").itemState
			elif (JS.getp(effect, "effectType") == "Status"):
				expectedStateLocation = JS.getp(JS.getp(handler, "state"), "target").statusState
			else:
				expectedStateLocation = JS.getp(JS.getp(JS.getp(handler, "state"), "target").volatiles, JS.getp(effect, "id"))
			if (not JS.seq(expectedStateLocation, JS.getp(handler, "state"))):
				continue
		elif ((((null if JS.nullish(JS.getp(handler, "state")) else JS.getp(JS.getp(handler, "state"), "target")) is PSSide)) and (not (JS.truthy(JS.getp(JS.getp(handler, "state"), "isSlotCondition"))))):
			if (not JS.seq(JS.getp(JS.getp(JS.getp(handler, "state"), "target").sideConditions, JS.getp(effect, "id")), JS.getp(handler, "state"))):
				continue
		elif ((null if JS.nullish(JS.getp(handler, "state")) else JS.getp(JS.getp(handler, "state"), "target")) is PSField):
			var expectedStateLocation_2 = null
			if (JS.getp(effect, "effectType") == "Weather"):
				expectedStateLocation_2 = JS.getp(JS.getp(handler, "state"), "target").weatherState
			elif (JS.getp(effect, "effectType") == "Terrain"):
				expectedStateLocation_2 = JS.getp(JS.getp(handler, "state"), "target").terrainState
			else:
				expectedStateLocation_2 = JS.getp(JS.getp(JS.getp(handler, "state"), "target").pseudoWeather, JS.getp(effect, "id"))
			if (not JS.seq(expectedStateLocation_2, JS.getp(handler, "state"))):
				continue
		var handlerEventid = eventid
		if JS.truthy(JS.getp((JS.getp(handler, "effectHolder")), "sideConditions")):
			handlerEventid = ("Side" + eventid)
		if JS.truthy(JS.getp((JS.getp(handler, "effectHolder")), "pseudoWeather")):
			handlerEventid = ("Field" + eventid)
		if JS.truthy(JS.getp(handler, "callback")):
			this_.singleEvent(handlerEventid, effect, JS.getp(handler, "state"), JS.getp(handler, "effectHolder"), JS.NULL, JS.NULL, null, JS.getp(handler, "callback"))
		this_.resolveFaints()
		if this_.ended:
			return null

static func _Scripts_endTurn_2(this_):
	this_.turn = JS.to_num(this_.turn) + 1
	this_.lastSuccessfulMoveThisTurn = JS.NULL
	var _it1 = this_.sides
	var _i2 = 0
	while _i2 < _it1.size():
		var side = _it1[_i2]
		_i2 += 1
		var _it3 = side.active
		var _i4 = 0
		while _i4 < _it3.size():
			var pokemon = _it3[_i4]
			_i4 += 1
			var _f5 = func(move = null):
				return JS.call_method(JS.getp(pokemon.m, "curMoves"), "includes", [JS.getp(move, "id")])
			pokemon.moveSlots = JS.filter(pokemon.moveSlots, _f5)
			JS.setp(pokemon.m, "curMoves", JS.call_fn(this_.dex.deepClone, this_.dex, [pokemon.moves]))
			var _f6 = func(mon = null):
				return ((((mon) and ((not JS.seq(mon, pokemon))))) and (not (mon.fainted)))
			var ally = JS.find(side.active, _f6)
			var allyMoves = (JS.call_fn(this_.dex.deepClone, this_.dex, [ally.moveSlots]) if ally else [])
			if ally:
				var _f8 = func(move_2 = null):
					var _t7 = (not JS.includes(pokemon.moves, JS.getp(move_2, "id")))
					return (JS.call_method(JS.getp(ally.m, "curMoves"), "includes", [JS.getp(move_2, "id")]) if (_t7) else _t7)
				allyMoves = JS.call_method(allyMoves, "filter", [_f8])
				var _it9 = JS.iter(allyMoves)
				var _i10 = 0
				while _i10 < _it9.size():
					var aMove = _it9[_i10]
					_i10 += 1
					var _t11 = JS.call_method(JS.getp(pokemon.m, "trackPP"), "get", [JS.getp(aMove, "id")])
					JS.setp(aMove, "pp", JS.call_fn(this_.clampIntRange, this_, [(JS.to_num(JS.getp(aMove, "maxpp")) - JS.to_num(((_t11 if JS.truthy(_t11) else 0)))), 0]))
			pokemon.moveSlots = JS.concat(pokemon.moveSlots, [allyMoves])
	var dynamaxEnding = []
	var _it12 = this_.getAllActive()
	var _i13 = 0
	while _i13 < _it12.size():
		var pokemon_2 = _it12[_i13]
		_i13 += 1
		if (JS.to_num((null if JS.nullish(JS.getp(pokemon_2.volatiles, "dynamax")) else JS.getp(JS.getp(pokemon_2.volatiles, "dynamax"), "turns"))) <= 0):
			dynamaxEnding.append(pokemon_2)
	if (dynamaxEnding.size() > 1):
		this_.updateSpeed()
		this_.speedSort(dynamaxEnding)
	var _it14 = dynamaxEnding
	var _i15 = 0
	while _i15 < _it14.size():
		var pokemon_3 = _it14[_i15]
		_i15 += 1
		pokemon_3.removeVolatile("dynamax")
	if JS.seq(this_.gen, 1):
		var _it16 = this_.getAllActive()
		var _i17 = 0
		while _i17 < _it16.size():
			var pokemon_4 = _it16[_i17]
			_i17 += 1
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
	var _it18 = this_.sides
	var _i19 = 0
	while _i19 < _it18.size():
		var side_2 = _it18[_i19]
		_i19 += 1
		var sideTrapped = true
		var sideStaleness = null
		var _it20 = side_2.active
		var _i21 = 0
		while _i21 < _it20.size():
			var pokemon_5 = _it20[_i21]
			_i21 += 1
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
			var _it22 = pokemon_5.moveSlots
			var _i23 = 0
			while _i23 < _it22.size():
				var moveSlot = _it22[_i23]
				_i23 += 1
				JS.setp(moveSlot, "disabled", false)
				JS.setp(moveSlot, "disabledSource", "")
			if JS.truthy(JS.getp(pokemon_5.volatiles, "encore")):
				var encoredMove = JS.getp(JS.getp(pokemon_5.volatiles, "encore"), "move")
				if not (JS.includes(pokemon_5.moves, encoredMove)):
					pokemon_5.removeVolatile("encore")
			this_.runEvent("DisableMove", pokemon_5)
			var _it24 = pokemon_5.moveSlots
			var _i25 = 0
			while _i25 < _it24.size():
				var moveSlot_2 = _it24[_i25]
				_i25 += 1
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
			if (JS.to_num(this_.gen) >= 7):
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
				var _it26 = pokemon_5.foes()
				var _i27 = 0
				while _i27 < _it26.size():
					var source_2 = _it26[_i27]
					_i27 += 1
					var species = ((source_2.illusion if (source_2.illusion) else source_2)).species
					if not (JS.truthy(JS.getp(species, "abilities"))):
						continue
					for _k28 in JS.keys(JS.getp(species, "abilities")):
						var abilitySlot = _k28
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
		side_2.faintedLastTurn = side_2.faintedThisTurn
		side_2.faintedThisTurn = JS.NULL
	if this_.maybeTriggerEndlessBattleClause(trappedBySide, stalenessBySide):
		return null
	var _f29 = func(side_3 = null):
		return JS.seq(side_3.pokemonLeft, 1)
	if (((this_.gameType == "triples")) and (JS.every(this_.sides, _f29))):
		var actives = this_.getAllActive()
		if (((actives.size() > 1)) and (not (JS.getp(actives, 0).isAdjacent(JS.getp(actives, 1))))):
			this_.swapPosition(JS.getp(actives, 0), 1, "[silent]")
			this_.swapPosition(JS.getp(actives, 1), 1, "[silent]")
			this_.add("-center")
	this_.add("turn", this_.turn)
	if (this_.gameType == "multi"):
		var _it30 = this_.sides
		var _i31 = 0
		while _i31 < _it30.size():
			var side_4 = _it30[_i31]
			_i31 += 1
			if side_4.canDynamaxNow():
				if JS.seq(this_.turn, 1):
					this_.addSplit(side_4.id, ["-candynamax", side_4.id])
				else:
					this_.add("-candynamax", side_4.id)
	if JS.seq(this_.gen, 2):
		this_.quickClawRoll = this_.randomChance(60, 256)
	if JS.seq(this_.gen, 3):
		this_.quickClawRoll = this_.randomChance(1, 5)
	this_.makeRequest("move")

static func _pokemon_setAbility_3(this_, ability = null, source = null, sourceEffect = null, isFromFormeChange = null, isTransform = null):
	if not (JS.truthy(this_.hp)):
		return false
	var BAD_ABILITIES = ["trace", "imposter", "neutralizinggas", "illusion", "wanderingspirit"]
	if (JS.type_of(ability) == "string"):
		ability = this_.battle.dex.abilities.get_(ability)
	if ((not (JS.truthy(sourceEffect))) and (JS.truthy(this_.battle.effect))):
		sourceEffect = this_.battle.effect
	var oldAbility = this_.battle.dex.abilities.get_(this_.ability)
	if not (isFromFormeChange):
		if ((JS.truthy(JS.getp(JS.getp(ability, "flags"), "cantsuppress"))) or (JS.truthy(JS.getp(JS.getp(this_.getAbility(), "flags"), "cantsuppress")))):
			return false
	if ((not (isFromFormeChange)) and (not (isTransform))):
		var setAbilityEvent = this_.battle.runEvent("SetAbility", this_, source, sourceEffect, ability)
		if not (setAbilityEvent):
			return setAbilityEvent
	this_.battle.singleEvent("End", oldAbility, this_.abilityState, this_, source)
	var _f1 = func(mon = null):
		return ((((mon) and ((not JS.seq(mon, this_))))) and (not (mon.fainted)))
	var ally = JS.find(this_.side.active, _f1)
	if (null if JS.nullish(ally) else JS.getp(ally.m, "innate")):
		ally.removeVolatile(JS.getp(ally.m, "innate"))
		JS.del(ally.m, "innate")
	this_.ability = JS.getp(ability, "id")
	this_.abilityState = this_.battle.initEffectState({"id": JS.getp(ability, "id"), "target": this_})
	if ((((JS.truthy(sourceEffect)) and (not (isFromFormeChange)))) and (not (isTransform))):
		if source:
			this_.battle.add("-ability", this_, JS.getp(ability, "name"), JS.getp(oldAbility, "name"), ("[from] " + JS.getp(sourceEffect, "fullname")), ("[of] " + JS.string(source)))
		else:
			this_.battle.add("-ability", this_, JS.getp(ability, "name"), JS.getp(oldAbility, "name"), ("[from] " + JS.getp(sourceEffect, "fullname")))
	if ((((JS.truthy(JS.getp(ability, "id"))) and ((JS.to_num(this_.battle.gen) > 3)))) and (((((not (isTransform)) or ((not JS.seq(JS.getp(oldAbility, "id"), JS.getp(ability, "id")))))) or ((JS.to_num(this_.battle.gen) <= 4))))):
		this_.battle.singleEvent("Start", ability, this_.abilityState, this_, source)
		if ((ally) and ((not JS.seq(ally.ability, this_.ability)))):
			if not (JS.getp(this_.m, "innate")):
				JS.setp(this_.m, "innate", ("ability:" + JS.string(JS.getp(ally.getAbility(), "id"))))
				this_.addVolatile(JS.getp(this_.m, "innate"))
			if not (JS.includes(BAD_ABILITIES, JS.getp(ability, "id"))):
				JS.setp(ally.m, "innate", ("ability:" + JS.string(JS.getp(ability, "id"))))
				ally.addVolatile(JS.getp(ally.m, "innate"))
	return JS.getp(oldAbility, "id")

static func _pokemon_hasAbility_4(this_, ability = null):
	if this_.ignoringAbility():
		return false
	var ownAbility = this_.ability
	var _f1 = func(mon = null):
		return ((((mon) and ((not JS.seq(mon, this_))))) and (not (mon.fainted)))
	var ally = JS.find(this_.side.active, _f1)
	var allyAbility = (ally.ability if ally else "")
	if not ((ability is Array)):
		if ((JS.seq(ownAbility, JS.call_fn(this_.battle.toID, this_.battle, [ability]))) or (JS.seq(allyAbility, JS.call_fn(this_.battle.toID, this_.battle, [ability])))):
			return true
	else:
		if ((JS.includes(JS.map(ability, this_.battle.toID), ownAbility)) or (JS.includes(JS.map(ability, this_.battle.toID), allyAbility))):
			return true
	return false

static func _pokemon_transformInto_5(this_, pokemon = null, effect = null):
	var species = pokemon.species
	if ((((((((((((((pokemon.fainted) or (this_.illusion))) or (pokemon.illusion))) or (((JS.truthy(JS.getp(pokemon.volatiles, "substitute"))) and ((JS.to_num(this_.battle.gen) >= 5)))))) or (((pokemon.transformed) and ((JS.to_num(this_.battle.gen) >= 2)))))) or (((this_.transformed) and ((JS.to_num(this_.battle.gen) >= 5)))))) or ((JS.getp(species, "name") == "Eternatus-Eternamax")))) or (((JS.includes(["Ogerpon", "Terapagos"], JS.getp(species, "baseSpecies"))) and (((this_.terastallized) or (pokemon.terastallized)))))):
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
	JS.setp(this_.m, "curMoves", JS.getp(pokemon.m, "curMoves"))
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
		this_.setAbility(pokemon.ability, this_, JS.NULL, true, true)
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

static func _pokemon_deductPP_6(this_, move = null, amount = null, target = null):
	var gen = this_.battle.gen
	move = this_.battle.dex.moves.get_(move)
	var ppData = this_.getMoveData(move)
	if not (JS.truthy(ppData)):
		return 0
	JS.setp(ppData, "used", true)
	if ((not (JS.truthy(JS.getp(ppData, "pp")))) and ((gen > 1))):
		return 0
	if not (JS.truthy(amount)):
		amount = 1
	JS.setp(ppData, "pp", JS.getp(ppData, "pp") - amount)
	if (((JS.to_num(JS.getp(ppData, "pp")) < 0)) and ((gen > 1))):
		amount = amount + JS.getp(ppData, "pp")
		JS.setp(ppData, "pp", 0)
	if not (JS.truthy(JS.call_method(JS.getp(this_.m, "curMoves"), "includes", [JS.getp(move, "id")]))):
		var _t1 = JS.call_method(JS.getp(this_.m, "trackPP"), "get", [JS.getp(move, "id")])
		JS.call_method(JS.getp(this_.m, "trackPP"), "set", [JS.getp(move, "id"), JS.add(((_t1 if JS.truthy(_t1) else 0)), amount)])
	return amount

