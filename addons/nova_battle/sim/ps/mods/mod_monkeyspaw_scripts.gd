class_name PSModMonkeyspawScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/monkeyspaw/scripts.ts.

static var Scripts: Dictionary = {
	"endTurn": JSFunction.new(PSModMonkeyspawScripts._Scripts_endTurn_1, true),
	"runAction": JSFunction.new(PSModMonkeyspawScripts._Scripts_runAction_2, true),
	"actions": {"inherit": true, "canMegaEvo": JSFunction.new(PSModMonkeyspawScripts._actions_canMegaEvo_3, true), "canMegaEvoX": JSFunction.new(PSModMonkeyspawScripts._actions_canMegaEvoX_4, true), "canMegaEvoY": JSFunction.new(PSModMonkeyspawScripts._actions_canMegaEvoY_5, true), "canTerastallize": JSFunction.new(PSModMonkeyspawScripts._actions_canTerastallize_6, true), "runMegaEvo": JSFunction.new(PSModMonkeyspawScripts._actions_runMegaEvo_7, true), "runMegaEvoX": JSFunction.new(PSModMonkeyspawScripts._actions_runMegaEvoX_8, true), "runMegaEvoY": JSFunction.new(PSModMonkeyspawScripts._actions_runMegaEvoY_9, true), "terastallize": JSFunction.new(PSModMonkeyspawScripts._actions_terastallize_10, true)},
	"side": {"wishesRemaining": 4, "wishes": {"luck": 1, "power": 1, "life": 1, "knowledge": 1}},
}

static func _Scripts_endTurn_1(this_):
	this_.turn = JS.to_num(this_.turn) + 1
	this_.lastSuccessfulMoveThisTurn = JS.NULL
	var dynamaxEnding = []
	var _it1 = this_.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if (JS.to_num((null if JS.nullish(JS.getp(pokemon.volatiles, "dynamax")) else JS.getp(JS.getp(pokemon.volatiles, "dynamax"), "turns"))) <= 0):
			dynamaxEnding.append(pokemon)
	if (dynamaxEnding.size() > 1):
		this_.updateSpeed()
		this_.speedSort(dynamaxEnding)
	var _it3 = dynamaxEnding
	var _i4 = 0
	while _i4 < _it3.size():
		var pokemon_2 = _it3[_i4]
		_i4 += 1
		pokemon_2.removeVolatile("dynamax")
	if JS.seq(this_.gen, 1):
		var _it5 = this_.getAllActive()
		var _i6 = 0
		while _i6 < _it5.size():
			var pokemon_3 = _it5[_i6]
			_i6 += 1
			if JS.truthy(JS.getp(pokemon_3.volatiles, "partialtrappinglock")):
				var target = JS.getp(JS.getp(pokemon_3.volatiles, "partialtrappinglock"), "locked")
				if (((JS.to_num(JS.getp(target, "hp")) <= 0)) or (not (JS.truthy(JS.getp(JS.getp(target, "volatiles"), "partiallytrapped"))))):
					JS.del(pokemon_3.volatiles, "partialtrappinglock")
			if JS.truthy(JS.getp(pokemon_3.volatiles, "partiallytrapped")):
				var source = JS.getp(JS.getp(pokemon_3.volatiles, "partiallytrapped"), "source")
				if (((JS.to_num(JS.getp(source, "hp")) <= 0)) or (not (JS.truthy(JS.getp(JS.getp(source, "volatiles"), "partialtrappinglock"))))):
					JS.del(pokemon_3.volatiles, "partiallytrapped")
	var trappedBySide = []
	var stalenessBySide = []
	var _it7 = this_.sides
	var _i8 = 0
	while _i8 < _it7.size():
		var side = _it7[_i8]
		_i8 += 1
		var sideTrapped = true
		var sideStaleness = null
		var _it9 = side.active
		var _i10 = 0
		while _i10 < _it9.size():
			var pokemon_4 = _it9[_i10]
			_i10 += 1
			if not (pokemon_4):
				continue
			pokemon_4.moveThisTurn = ""
			pokemon_4.newlySwitched = false
			pokemon_4.moveLastTurnResult = pokemon_4.moveThisTurnResult
			pokemon_4.moveThisTurnResult = null
			if (not JS.seq(this_.turn, 1)):
				pokemon_4.usedItemThisTurn = false
				pokemon_4.statsRaisedThisTurn = false
				pokemon_4.statsLoweredThisTurn = false
				pokemon_4.hurtThisTurn = JS.NULL
			pokemon_4.maybeDisabled = false
			pokemon_4.maybeLocked = false
			var _it11 = pokemon_4.moveSlots
			var _i12 = 0
			while _i12 < _it11.size():
				var moveSlot = _it11[_i12]
				_i12 += 1
				JS.setp(moveSlot, "disabled", false)
				JS.setp(moveSlot, "disabledSource", "")
			this_.runEvent("DisableMove", pokemon_4)
			var _it13 = pokemon_4.moveSlots
			var _i14 = 0
			while _i14 < _it13.size():
				var moveSlot_2 = _it13[_i14]
				_i14 += 1
				var activeMove = this_.dex.getActiveMove(JS.getp(moveSlot_2, "id"))
				this_.singleEvent("DisableMove", activeMove, JS.NULL, pokemon_4)
				if ((JS.truthy(JS.getp(JS.getp(activeMove, "flags"), "cantusetwice"))) and (JS.seq((null if JS.nullish(pokemon_4.lastMove) else JS.getp(pokemon_4.lastMove, "id")), JS.getp(moveSlot_2, "id")))):
					pokemon_4.disableMove(JS.getp(pokemon_4.lastMove, "id"))
			if ((JS.truthy(pokemon_4.getLastAttackedBy())) and ((JS.to_num(this_.gen) >= 7))):
				pokemon_4.knownType = true
			var i = (pokemon_4.attackedBy.size() - 1)
			while (i >= 0):
				var attack = JS.getp(pokemon_4.attackedBy, i)
				if JS.getp(attack, "source").isActive:
					JS.setp(attack, "thisTurn", false)
				else:
					JS.splice(pokemon_4.attackedBy, JS.index_of(pokemon_4.attackedBy, attack), 1, [])
				i = i - 1
			if (((JS.to_num(this_.gen) >= 7)) and (not (pokemon_4.terastallized))):
				var seenPokemon = (pokemon_4.illusion if (pokemon_4.illusion) else pokemon_4)
				var realTypeString = JS.join(seenPokemon.getTypes(true), "/")
				if (not JS.seq(realTypeString, seenPokemon.apparentType)):
					this_.add("-start", pokemon_4, "typechange", realTypeString, "[silent]")
					seenPokemon.apparentType = realTypeString
					if pokemon_4.addedType:
						this_.add("-start", pokemon_4, "typeadd", pokemon_4.addedType, "[silent]")
			pokemon_4.maybeTrapped = false
			pokemon_4.trapped = pokemon_4.maybeTrapped
			this_.runEvent("TrapPokemon", pokemon_4)
			if ((not (pokemon_4.knownType)) or (this_.dex.getImmunity("trapped", pokemon_4))):
				this_.runEvent("MaybeTrapPokemon", pokemon_4)
			if (JS.to_num(this_.gen) > 2):
				var _it15 = pokemon_4.foes()
				var _i16 = 0
				while _i16 < _it15.size():
					var source_2 = _it15[_i16]
					_i16 += 1
					var species = ((source_2.illusion if (source_2.illusion) else source_2)).species
					if not (JS.truthy(JS.getp(species, "abilities"))):
						continue
					for _k17 in JS.keys(JS.getp(species, "abilities")):
						var abilitySlot = _k17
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
						if ((pokemon_4.knownType) and (not (this_.dex.getImmunity("trapped", pokemon_4)))):
							continue
						this_.singleEvent("FoeMaybeTrapPokemon", ability, {}, pokemon_4, source_2)
			if pokemon_4.fainted:
				continue
			sideTrapped = ((sideTrapped) and (pokemon_4.trapped))
			var staleness = (pokemon_4.volatileStaleness if (pokemon_4.volatileStaleness) else pokemon_4.staleness)
			if staleness:
				sideStaleness = (sideStaleness if JS.seq(sideStaleness, "external") else staleness)
			pokemon_4.activeTurns = JS.to_num(pokemon_4.activeTurns) + 1
		trappedBySide.append(sideTrapped)
		stalenessBySide.append(sideStaleness)
		side.faintedLastTurn = side.faintedThisTurn
		side.faintedThisTurn = JS.NULL
	if this_.maybeTriggerEndlessBattleClause(trappedBySide, stalenessBySide):
		return null
	var _f18 = func(side_2 = null):
		return JS.seq(side_2.pokemonLeft, 1)
	if (((this_.gameType == "triples")) and (JS.every(this_.sides, _f18))):
		var actives = this_.getAllActive()
		if (((actives.size() > 1)) and (not (JS.getp(actives, 0).isAdjacent(JS.getp(actives, 1))))):
			this_.swapPosition(JS.getp(actives, 0), 1, "[silent]")
			this_.swapPosition(JS.getp(actives, 1), 1, "[silent]")
			this_.add("-center")
	this_.add("turn", this_.turn)
	if (this_.gameType == "multi"):
		var _it19 = this_.sides
		var _i20 = 0
		while _i20 < _it19.size():
			var side_3 = _it19[_i20]
			_i20 += 1
			if side_3.canDynamaxNow():
				if JS.seq(this_.turn, 1):
					this_.addSplit(side_3.id, ["-candynamax", side_3.id])
				else:
					this_.add("-candynamax", side_3.id)
	if JS.seq(this_.gen, 2):
		this_.quickClawRoll = this_.randomChance(60, 256)
	if JS.seq(this_.gen, 3):
		this_.quickClawRoll = this_.randomChance(1, 5)
	var buf = "<div class=\"broadcast-blue\"><details><summary>What does which wish do?</summary>"
	buf = buf + "&bullet; <b>Mega Evolution:</b> <span style=\"font-size: 9px;\">Revive one fainted Pokemon</span><br />"
	buf = buf + "&bullet; <b>Mega Evolution X:</b> <span style=\"font-size: 9px;\">Gain a +2 boost in the current Pokemon's dominant attack and defense stat</span><br />"
	buf = buf + "&bullet; <b>Mega Evolution Y:</b> <span style=\"font-size: 9px;\">Give the current Pokemon innate Serene Grace + Focus Energy for the rest of the game</span><br />"
	buf = buf + "&bullet; <b>Terastallize:</b> <span style=\"font-size: 9px;\">Scout the active Pokemon for one of their moves</span><br />"
	buf = buf + "</details></div>"
	this_.add(("raw|" + buf))
	this_.makeRequest("move")

static func _Scripts_runAction_2(this_, action = null):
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
			if not (JS.truthy(JS.getp(action, "sourceEffect"))):
				JS.setp(JS.getp(action, "target").m, "revivedByMonkeysPaw", true)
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
			var i_2 = JS.getp(_t19, 0)
			var queuedAction = JS.getp(_t19, 1)
			_i18 += 1
			if ((JS.seq(JS.getp(queuedAction, "pokemon"), JS.getp(action, "pokemon"))) and ((JS.getp(queuedAction, "choice") == "move"))):
				JS.splice(this_.queue.list, i_2, 1, [])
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
	var i_3 = 0
	while (i_3 < this_.sides.size()):
		var reviveSwitch = false
		if ((JS.getp(switches, i_3)) and (not (JS.truthy(this_.canSwitch(JS.getp(this_.sides, i_3)))))):
			var _it26 = JS.getp(this_.sides, i_3).active
			var _i27 = 0
			while _i27 < _it26.size():
				var pokemon_6 = _it26[_i27]
				_i27 += 1
				if JS.truthy(JS.getp(JS.getp(JS.getp(this_.sides, i_3).slotConditions, pokemon_6.position), "revivalblessing")):
					reviveSwitch = true
					continue
				pokemon_6.switchFlag = false
			if not (reviveSwitch):
				JS.setp(switches, i_3, false)
		elif JS.getp(switches, i_3):
			var _it28 = JS.getp(this_.sides, i_3).active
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
						JS.setp(switches, i_3, JS.some(JS.getp(this_.sides, i_3).active, _f30))
		i_3 = i_3 + 1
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
	var _t36 = ((JS.to_num(this_.gen) >= 8))
	if _t36:
		var _t33 = this_.queue.peek()
		var _t35 = (JS.seq((null if JS.nullish(_t33) else JS.getp(_t33, "choice")), "move"))
		if not _t35:
			var _t34 = this_.queue.peek()
			_t35 = JS.seq((null if JS.nullish(_t34) else JS.getp(_t34, "choice")), "runDynamax")
		_t36 = _t35
	if _t36:
		this_.updateSpeed()
		var _it37 = this_.queue.list
		var _i38 = 0
		while _i38 < _it37.size():
			var queueAction = _it37[_i38]
			_i38 += 1
			if JS.getp(queueAction, "pokemon"):
				this_.getActionSpeed(queueAction)
		this_.queue.sort()
	return false

static func _actions_canMegaEvo_3(this_, pokemon = null):
	if not (JS.truthy(JS.getp(pokemon.side, "wishesRemaining"))):
		return JS.NULL
	if not (JS.truthy(JS.getp(JS.getp(pokemon.side, "wishes"), "life"))):
		return JS.NULL
	return "yes"

static func _actions_canMegaEvoX_4(this_, pokemon = null):
	if not (JS.truthy(JS.getp(pokemon.side, "wishesRemaining"))):
		return JS.NULL
	if not (JS.truthy(JS.getp(JS.getp(pokemon.side, "wishes"), "power"))):
		return JS.NULL
	return "yes"

static func _actions_canMegaEvoY_5(this_, pokemon = null):
	if not (JS.truthy(JS.getp(pokemon.side, "wishesRemaining"))):
		return JS.NULL
	if not (JS.truthy(JS.getp(JS.getp(pokemon.side, "wishes"), "luck"))):
		return JS.NULL
	return "yes"

static func _actions_canTerastallize_6(this_, pokemon = null):
	if not (JS.truthy(JS.getp(pokemon.side, "wishesRemaining"))):
		return JS.NULL
	if not (JS.truthy(JS.getp(JS.getp(pokemon.side, "wishes"), "knowledge"))):
		return JS.NULL
	return "Stellar"

static func _actions_runMegaEvo_7(this_, pokemon = null):
	if not (pokemon.canMegaEvo):
		return false
	var _it1 = pokemon.side.pokemon
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		ally.canMegaEvo = JS.NULL
	JS.setp(pokemon.side, "wishesRemaining", JS.to_num(JS.getp(pokemon.side, "wishesRemaining")) - 1)
	JS.del(JS.getp(pokemon.side, "wishes"), "life")
	this_.battle.add("message", "The Monkey's Paw curls.")
	this_.battle.add("-message", (pokemon.side.name + " wishes for Life."))
	this_.battle.add("-message", "At the cost of great power, the Pokemon revived will move at a slowed pace permanently.")
	this_.battle.add("-message", ("They have " + JS.string(JS.getp(pokemon.side, "wishesRemaining")) + " wish" + ("" if JS.seq(JS.getp(pokemon.side, "wishesRemaining"), 1) else "es") + " remaining."))
	this_.useMove("revivalblessing", pokemon, {"sourceEffect": this_.dex.getActiveMove("monkeyspaw")})
	this_.battle.runEvent("AfterMega", pokemon)
	return true

static func _actions_runMegaEvoX_8(this_, pokemon = null):
	if not (pokemon.canMegaEvoX):
		return false
	var _it1 = pokemon.side.pokemon
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		ally.canMegaEvoX = JS.NULL
	JS.setp(pokemon.side, "wishesRemaining", JS.to_num(JS.getp(pokemon.side, "wishesRemaining")) - 1)
	JS.del(JS.getp(pokemon.side, "wishes"), "power")
	this_.battle.add("message", "The Monkey's Paw curls.")
	this_.battle.add("-message", (pokemon.side.name + " wishes for Power."))
	this_.battle.add("-message", ("At the cost of great power, " + pokemon.name + " has become very frail."))
	this_.battle.add("-message", ("They have " + JS.string(JS.getp(pokemon.side, "wishesRemaining")) + " wish" + ("" if JS.seq(JS.getp(pokemon.side, "wishesRemaining"), 1) else "es") + " remaining."))
	var positiveBoosts = ["atk", "def"]
	if (pokemon.getStat("spa", false, true) > pokemon.getStat("atk", false, true)):
		positiveBoosts = ["spa", "spd"]
	var boostsTable = {}
	var boost = null
	for _k3 in JS.keys(pokemon.boosts):
		boost = _k3
		if (((((boost == "accuracy")) or ((boost == "evasion")))) or ((boost == "spe"))):
			continue
		if JS.includes(positiveBoosts, boost):
			JS.setp(boostsTable, boost, 2)
		else:
			JS.setp(boostsTable, boost, -2)
	this_.battle.boost(boostsTable, pokemon)
	this_.battle.runEvent("AfterMega", pokemon)
	return true

static func _actions_runMegaEvoY_9(this_, pokemon = null):
	if not (pokemon.canMegaEvoY):
		return false
	var _it1 = pokemon.side.pokemon
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		ally.canMegaEvoY = JS.NULL
	JS.setp(pokemon.side, "wishesRemaining", JS.to_num(JS.getp(pokemon.side, "wishesRemaining")) - 1)
	JS.del(JS.getp(pokemon.side, "wishes"), "luck")
	this_.battle.add("message", "The Monkey's Paw curls.")
	this_.battle.add("-message", (pokemon.side.name + " wishes for Luck."))
	this_.battle.add("-message", ("At the cost of great power, " + pokemon.name + "'s luck becomes double-edged."))
	this_.battle.add("-message", ("They have " + JS.string(JS.getp(pokemon.side, "wishesRemaining")) + " wish" + ("" if JS.seq(JS.getp(pokemon.side, "wishesRemaining"), 1) else "es") + " remaining."))
	JS.setp(pokemon.m, "monkeyPawLuck", true)
	pokemon.addVolatile("focusenergy")
	pokemon.addVolatile("confusion", JS.NULL, this_.dex.conditions.get_("monkeyspaw"))
	this_.battle.runEvent("AfterMega", pokemon)
	return true

static func _actions_terastallize_10(this_, pokemon = null):
	if not (pokemon.canTerastallize):
		return null
	var _it1 = pokemon.side.pokemon
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		ally.canTerastallize = JS.NULL
	JS.setp(pokemon.side, "wishesRemaining", JS.to_num(JS.getp(pokemon.side, "wishesRemaining")) - 1)
	JS.del(JS.getp(pokemon.side, "wishes"), "knowledge")
	this_.battle.add("message", "The Monkey's Paw curls.")
	this_.battle.add("-message", (pokemon.side.name + " wishes for Knowledge."))
	this_.battle.add("-message", "At the cost of great power, the knowledge gained comes with increased threat.")
	this_.battle.add("-message", ("They have " + JS.string(JS.getp(pokemon.side, "wishesRemaining")) + " wish" + ("" if JS.seq(JS.getp(pokemon.side, "wishesRemaining"), 1) else "es") + " remaining."))
	var foeActive = JS.getp(pokemon.foes(), 0)
	if foeActive:
		var move = this_.dex.getActiveMove(JS.getp(this_.battle.sample(foeActive.moveSlots), "id"))
		this_.useMove(move, foeActive, {"target": pokemon, "zMove": (JS.getp(move, "name") if (JS.getp(move, "category") == "Status") else JS.getp(this_.Z_MOVES, JS.getp(move, "type")))})
	this_.battle.runEvent("AfterTerastallization", pokemon)

