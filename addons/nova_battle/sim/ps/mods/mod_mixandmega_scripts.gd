class_name PSModMixandmegaScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/mixandmega/scripts.ts.

static var Scripts: Dictionary = {
	"gen": 9,
	"init": JSFunction.new(PSModMixandmegaScripts._Scripts_init_1, true),
	"start": JSFunction.new(PSModMixandmegaScripts._Scripts_start_2, true),
	"runAction": JSFunction.new(PSModMixandmegaScripts._Scripts_runAction_3, true),
	"actions": {"canMegaEvo": JSFunction.new(PSModMixandmegaScripts._actions_canMegaEvo_4, true), "runMegaEvo": JSFunction.new(PSModMixandmegaScripts._actions_runMegaEvo_5, true), "terastallize": JSFunction.new(PSModMixandmegaScripts._actions_terastallize_6, true), "getMixedSpecies": JSFunction.new(PSModMixandmegaScripts._actions_getMixedSpecies_7, true), "getFormeChangeDeltas": JSFunction.new(PSModMixandmegaScripts._actions_getFormeChangeDeltas_8, true), "mutateOriginalSpecies": JSFunction.new(PSModMixandmegaScripts._actions_mutateOriginalSpecies_9, true)},
}

static func _Scripts_init_1(this_):
	JS.setp(this_.modData("Abilities", "dragonize"), "isNonstandard", JS.NULL)
	JS.setp(this_.modData("Abilities", "megasol"), "isNonstandard", JS.NULL)
	JS.setp(this_.modData("Abilities", "piercingdrill"), "isNonstandard", JS.NULL)
	JS.setp(this_.modData("Abilities", "spicyspray"), "isNonstandard", JS.NULL)
	for _k1 in JS.keys(JS.getp(this_.data, "Items")):
		var i = _k1
		var item = JS.getp(JS.getp(this_.data, "Items"), i)
		if ((((((not (JS.truthy(JS.getp(item, "megaStone")))) and (not (JS.getp(item, "onDrive"))))) and (not (((JS.getp(item, "onPlate")) and (not (JS.getp(item, "zMove")))))))) and (not (JS.getp(item, "onMemory")))):
			continue
		JS.setp(this_.modData("Items", i), "onTakeItem", false)
		if ((JS.seq(JS.getp(item, "isNonstandard"), "Past")) or (JS.seq(JS.getp(item, "isNonstandard"), "Future"))):
			JS.setp(this_.modData("Items", i), "isNonstandard", JS.NULL)
		if JS.truthy(JS.getp(item, "megaStone")):
			var _it2 = JS.values(JS.getp(item, "megaStone"))
			var _i3 = 0
			while _i3 < _it2.size():
				var megaEvo = _it2[_i3]
				_i3 += 1
				JS.setp(this_.modData("FormatsData", JS.call_fn(this_.toID, this_, [megaEvo])), "isNonstandard", JS.NULL)

static func _Scripts_start_2(this_):
	if this_.deserialized:
		return null
	var _f1 = func(side = null):
		return (not not (side))
	if not (JS.every(this_.sides, _f1)):
		JS.throw_error(JS.error(("Missing sides: " + JS.join(this_.sides, ",")), "Error"))
		return null
	if this_.started:
		JS.throw_error(JS.error("Battle already started", "Error"))
		return null
	var format = this_.format
	this_.started = true
	if (this_.gameType == "multi"):
		JS.getp(this_.sides, 1).foe = JS.getp(this_.sides, 2)
		JS.getp(this_.sides, 0).foe = JS.getp(this_.sides, 3)
		JS.getp(this_.sides, 2).foe = JS.getp(this_.sides, 1)
		JS.getp(this_.sides, 3).foe = JS.getp(this_.sides, 0)
		JS.getp(this_.sides, 1).allySide = JS.getp(this_.sides, 3)
		JS.getp(this_.sides, 0).allySide = JS.getp(this_.sides, 2)
		JS.getp(this_.sides, 2).allySide = JS.getp(this_.sides, 0)
		JS.getp(this_.sides, 3).allySide = JS.getp(this_.sides, 1)
		JS.getp(this_.sides, 2).sideConditions = JS.getp(this_.sides, 0).sideConditions
		JS.getp(this_.sides, 3).sideConditions = JS.getp(this_.sides, 1).sideConditions
	else:
		JS.getp(this_.sides, 1).foe = JS.getp(this_.sides, 0)
		JS.getp(this_.sides, 0).foe = JS.getp(this_.sides, 1)
		if (this_.sides.size() > 2):
			JS.getp(this_.sides, 2).foe = JS.getp(this_.sides, 3)
			JS.getp(this_.sides, 3).foe = JS.getp(this_.sides, 2)
	this_.add("gen", this_.gen)
	this_.add("tier", JS.getp(format, "name"))
	if this_.rated:
		if JS.seq(this_.rated, "Rated battle"):
			this_.rated = true
		this_.add("rated", (this_.rated if (JS.type_of(this_.rated) == "string") else ""))
	(null if JS.nullish(JS.getp(format, "onBegin")) else JS.call_fn(JS.getp(format, "onBegin"), this_, []))
	var _it2 = JS.iter(JS.call_method(this_.ruleTable, "keys", []))
	var _i3 = 0
	while _i3 < _it2.size():
		var rule = _it2[_i3]
		_i3 += 1
		if "+*-!".contains(JS.char_at(rule, 0)):
			continue
		var subFormat = this_.dex.formats.get_(rule)
		(null if JS.nullish(JS.getp(subFormat, "onBegin")) else JS.call_fn(JS.getp(subFormat, "onBegin"), this_, []))
	var _it4 = this_.getAllPokemon()
	var _i5 = 0
	while _i5 < _it4.size():
		var pokemon = _it4[_i5]
		_i5 += 1
		var item = pokemon.getItem()
		if ((((JS.getp(item, "forcedForme")) and (not (JS.getp(item, "zMove"))))) and ((not JS.seq(JS.getp(item, "forcedForme"), JS.getp(pokemon.species, "name"))))):
			var rawSpecies = JS.call_method((this_.actions), "getMixedSpecies", [JS.getp(pokemon.m, "originalSpecies"), JS.getp(item, "forcedForme"), pokemon])
			var species = pokemon.setSpecies(rawSpecies)
			if not (JS.truthy(species)):
				continue
			pokemon.baseSpecies = rawSpecies
			pokemon.details = pokemon.getUpdatedDetails()
			pokemon.ability = JS.call_fn(this_.toID, this_, [JS.getp(JS.getp(species, "abilities"), "0")])
			pokemon.baseAbility = pokemon.ability
	var _f6 = func(side_2 = null):
		return (not JS.getp(side_2.pokemon, 0))
	if JS.some(this_.sides, _f6):
		JS.throw_error(JS.error("Battle not started: A player has an empty team.", "Error"))
		return null
	if this_.debugMode:
		this_.checkEVBalance()
	if JS.truthy(JS.getp(format, "customRules")):
		var plural = ("" if JS.seq(JS.getp(format, "customRules").size(), 1) else "s")
		var open = (" open" if (JS.getp(format, "customRules").size() <= 5) else "")
		this_.add(("raw|<div class=\"infobox\"><details class=\"readmore\"" + open + "><summary><strong>" + JS.string(JS.getp(format, "customRules").size()) + " custom rule" + plural + ":</strong></summary> " + JS.join(JS.getp(format, "customRules"), ", ") + "</details></div>"))
	this_.runPickTeam()
	this_.queue.addChoice({"choice": "start"})
	this_.midTurn = true
	if not (this_.requestState):
		this_.turnLoop()

static func _Scripts_runAction_3(this_, action = null):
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
					var rawSpecies = JS.NULL
					var item = pokemon.getItem()
					if JS.seq(JS.getp(item, "id"), "rustedsword"):
						rawSpecies = JS.call_method((this_.actions), "getMixedSpecies", [JS.getp(pokemon.m, "originalSpecies"), "Zacian-Crowned", pokemon])
					elif JS.seq(JS.getp(item, "id"), "rustedshield"):
						rawSpecies = JS.call_method((this_.actions), "getMixedSpecies", [JS.getp(pokemon.m, "originalSpecies"), "Zamazenta-Crowned", pokemon])
					if not (rawSpecies):
						continue
					var species = pokemon.setSpecies(rawSpecies)
					if not (JS.truthy(species)):
						continue
					pokemon.baseSpecies = rawSpecies
					pokemon.details = pokemon.getUpdatedDetails()
					pokemon.ability = JS.call_fn(this_.toID, this_, [JS.getp(JS.getp(species, "abilities"), "0")])
					pokemon.baseAbility = pokemon.ability
					var behemothMove = {"Rusted Sword": "behemothblade", "Rusted Shield": "behemothbash"}
					var ironHeadIndex = JS.index_of(pokemon.baseMoves, "ironhead")
					if (ironHeadIndex >= 0):
						var move = this_.dex.moves.get_(JS.getp(behemothMove, JS.getp(pokemon.getItem(), "name")))
						var pp = this_.calculatePP(move, JS.getp(pokemon.ppUps, ironHeadIndex))
						JS.setp(pokemon.baseMoveSlots, ironHeadIndex, {"move": JS.getp(move, "name"), "id": JS.getp(move, "id"), "pp": pp, "maxpp": pp, "target": JS.getp(move, "target"), "disabled": false, "disabledSource": "", "used": false})
						pokemon.moveSlots = JS.arr_slice(pokemon.baseMoveSlots)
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
				var _it12 = this_.getAllPokemon()
				var _i13 = 0
				while _i13 < _it12.size():
					var pokemon_2 = _it12[_i13]
					_i13 += 1
					this_.singleEvent("Start", this_.dex.conditions.getByID(JS.getp(pokemon_2.species, "id")), pokemon_2.speciesState, pokemon_2)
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
			var _f14 = func(pokemon_3 = null):
				return [pokemon_3, pokemon_3.hp]
			residualPokemon = JS.map(this_.getAllActive(), _f14)
			this_.fieldEvent("Residual")
			this_.add("upkeep")
			break
		break
	if _cont3:
		pass
	var _it15 = this_.sides
	var _i16 = 0
	while _i16 < _it15.size():
		var side_3 = _it15[_i16]
		_i16 += 1
		var _it17 = side_3.active
		var _i18 = 0
		while _i18 < _it17.size():
			var pokemon_4 = _it17[_i18]
			_i18 += 1
			if pokemon_4.forceSwitchFlag:
				if JS.truthy(pokemon_4.hp):
					this_.actions.dragIn(pokemon_4.side, pokemon_4.position)
				pokemon_4.forceSwitchFlag = false
	this_.clearActiveMove()
	this_.resolveFaints()
	if this_.ended:
		return true
	if ((not (JS.truthy(this_.queue.peek()))) or ((((JS.to_num(this_.gen) <= 3)) and (JS.includes(["move", "residual"], JS.getp(this_.queue.peek(), "choice")))))):
		this_.checkFainted()
	elif (((JS.getp(action, "choice") == "megaEvo")) and (JS.seq(this_.gen, 7))):
		this_.eachEvent("Update")
		var _it19 = JS.iter(JS.entries_of(this_.queue.list))
		var _i20 = 0
		while _i20 < _it19.size():
			var _t21 = _it19[_i20]
			var i_2 = JS.getp(_t21, 0)
			var queuedAction = JS.getp(_t21, 1)
			_i20 += 1
			if ((JS.seq(JS.getp(queuedAction, "pokemon"), JS.getp(action, "pokemon"))) and ((JS.getp(queuedAction, "choice") == "move"))):
				JS.splice(this_.queue.list, i_2, 1, [])
				JS.setp(queuedAction, "mega", "done")
				this_.queue.insertChoice(queuedAction, true)
				break
		return false
	else:
		var _t22 = this_.queue.peek()
		if JS.seq((null if JS.nullish(_t22) else JS.getp(_t22, "choice")), "instaswitch"):
			return false
	if (((JS.to_num(this_.gen) >= 5)) and ((not (JS.getp(action, "choice") == "start")))):
		this_.eachEvent("Update")
		var _it23 = residualPokemon
		var _i24 = 0
		while _i24 < _it23.size():
			var _t25 = _it23[_i24]
			var pokemon_5 = JS.getp(_t25, 0)
			var originalHP = JS.getp(_t25, 1)
			_i24 += 1
			this_.runEvent("EmergencyExit", pokemon_5, null, null, originalHP)
	if (JS.getp(action, "choice") == "runSwitch"):
		this_.runEvent("EmergencyExit", JS.getp(action, "pokemon"), null, null, pokemonOriginalHP)
	var _f27 = func(side_4 = null):
		var _f26 = func(pokemon_6 = null):
			return ((pokemon_6) and (not (not (JS.truthy(pokemon_6.switchFlag)))))
		return JS.some(side_4.active, _f26)
	var switches = JS.map(this_.sides, _f27)
	var i_3 = 0
	while (i_3 < this_.sides.size()):
		var reviveSwitch = false
		if ((JS.getp(switches, i_3)) and (not (JS.truthy(this_.canSwitch(JS.getp(this_.sides, i_3)))))):
			var _it28 = JS.getp(this_.sides, i_3).active
			var _i29 = 0
			while _i29 < _it28.size():
				var pokemon_7 = _it28[_i29]
				_i29 += 1
				if JS.truthy(JS.getp(JS.getp(JS.getp(this_.sides, i_3).slotConditions, pokemon_7.position), "revivalblessing")):
					reviveSwitch = true
					continue
				pokemon_7.switchFlag = false
			if not (reviveSwitch):
				JS.setp(switches, i_3, false)
		elif JS.getp(switches, i_3):
			var _it30 = JS.getp(this_.sides, i_3).active
			var _i31 = 0
			while _i31 < _it30.size():
				var pokemon_8 = _it30[_i31]
				_i31 += 1
				if ((((JS.truthy(pokemon_8.switchFlag)) and ((not JS.seq(pokemon_8.switchFlag, "revivalblessing"))))) and (not (pokemon_8.skipPursuit))):
					this_.runEvent("BeforeSwitchOut", pokemon_8)
					pokemon_8.skipPursuit = true
					this_.resolveFaints()
					if this_.ended:
						return true
					if pokemon_8.fainted:
						var _f32 = func(sidePokemon = null):
							return ((sidePokemon) and (not (not (JS.truthy(sidePokemon.switchFlag)))))
						JS.setp(switches, i_3, JS.some(JS.getp(this_.sides, i_3).active, _f32))
		i_3 = i_3 + 1
	var _it33 = switches
	var _i34 = 0
	while _i34 < _it33.size():
		var playerSwitch = _it33[_i34]
		_i34 += 1
		if playerSwitch:
			this_.makeRequest("switch")
			return true
	if (JS.to_num(this_.gen) < 5):
		this_.eachEvent("Update")
	var _t38 = ((JS.to_num(this_.gen) >= 8))
	if _t38:
		var _t35 = this_.queue.peek()
		var _t37 = (JS.seq((null if JS.nullish(_t35) else JS.getp(_t35, "choice")), "move"))
		if not _t37:
			var _t36 = this_.queue.peek()
			_t37 = JS.seq((null if JS.nullish(_t36) else JS.getp(_t36, "choice")), "runDynamax")
		_t38 = _t37
	if _t38:
		this_.updateSpeed()
		var _it39 = this_.queue.list
		var _i40 = 0
		while _i40 < _it39.size():
			var queueAction = _it39[_i40]
			_i40 += 1
			if JS.getp(queueAction, "pokemon"):
				this_.getActionSpeed(queueAction)
		this_.queue.sort()
	return false

static func _actions_canMegaEvo_4(this_, pokemon = null):
	if JS.getp(pokemon.species, "isMega"):
		return JS.NULL
	var item = pokemon.getItem()
	if not (JS.truthy(JS.getp(item, "megaStone"))):
		return JS.NULL
	return JS.getp(JS.values(JS.getp(item, "megaStone")), 0)

static func _actions_runMegaEvo_5(this_, pokemon = null):
	if JS.getp(pokemon.species, "isMega"):
		return false
	var isUltraBurst = (not pokemon.canMegaEvo)
	var species = JS.call_method((this_), "getMixedSpecies", [JS.getp(pokemon.m, "originalSpecies"), (pokemon.canMegaEvo if (pokemon.canMegaEvo) else pokemon.canUltraBurst), pokemon])
	if ((JS.call_method(this_.battle.ruleTable, "has", ["natdexmod"])) and (((isUltraBurst) or (JS.seq(JS.getp(this_.dex.species.get_(pokemon.canMegaEvo), "baseSpecies"), JS.getp(pokemon.m, "originalSpecies")))))):
		pokemon.formeChange(species, pokemon.getItem(), true)
	else:
		var oSpecies = this_.dex.species.get_(JS.getp(pokemon.m, "originalSpecies"))
		var oMegaSpecies = this_.dex.species.get_(JS.getp((species), "originalSpecies"))
		pokemon.formeChange(species, pokemon.getItem(), true)
		this_.battle.add("-start", pokemon, JS.getp(oMegaSpecies, "requiredItem"), "[silent]")
		if (not JS.seq(JS.join(JS.getp(oSpecies, "types"), "/"), JS.join(JS.getp(pokemon.species, "types"), "/"))):
			this_.battle.add("-start", pokemon, "typechange", JS.join(JS.getp(pokemon.species, "types"), "/"), "[silent]", "[from] format: Mix and Mega")
	pokemon.canMegaEvo = false
	if ((JS.call_method(this_.battle.ruleTable, "has", ["natdexmod"])) and (isUltraBurst)):
		pokemon.canUltraBurst = JS.NULL
	return true

static func _actions_terastallize_6(this_, pokemon = null):
	if JS.seq((null if JS.nullish(pokemon.illusion) else JS.getp(pokemon.illusion.species, "baseSpecies")), "Ogerpon"):
		this_.battle.singleEvent("End", this_.dex.abilities.get_("Illusion"), pokemon.abilityState, pokemon)
	if JS.seq((null if JS.nullish(pokemon.illusion) else JS.getp(pokemon.illusion.species, "baseSpecies")), "Terapagos"):
		this_.battle.singleEvent("End", this_.dex.abilities.get_("Illusion"), pokemon.abilityState, pokemon)
	var type = pokemon.teraType
	if (((not (JS.getp(pokemon.species, "baseSpecies") == "Ogerpon"))) and (JS.getp(pokemon.getItem(), "name").ends_with("Mask"))):
		type = JS.getp(this_.dex.species.get_(JS.getp(pokemon.getItem(), "forcedForme")), "requiredTeraType")
	this_.battle.add("-terastallize", pokemon, type)
	pokemon.terastallized = type
	var _it1 = pokemon.side.pokemon
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		ally.canTerastallize = JS.NULL
	pokemon.addedType = ""
	pokemon.knownType = true
	pokemon.apparentType = type
	if (JS.getp(pokemon.species, "baseSpecies") == "Ogerpon"):
		var tera = ("tealtera" if JS.seq(JS.getp(pokemon.species, "id"), "ogerpon") else "tera")
		pokemon.formeChange((JS.string(JS.getp(pokemon.species, "id")) + tera), pokemon.getItem(), true)
	else:
		if JS.getp(pokemon.getItem(), "name").ends_with("Mask"):
			var species = JS.call_method((this_), "getMixedSpecies", [JS.getp(pokemon.m, "originalSpecies"), (JS.getp(pokemon.getItem(), "forcedForme") + "-Tera"), pokemon])
			var oSpecies = this_.dex.species.get_(JS.getp(pokemon.m, "originalSpecies"))
			var originalTeraSpecies = this_.dex.species.get_(JS.getp((species), "originalSpecies"))
			pokemon.formeChange(species, pokemon.getItem(), true)
			this_.battle.add("-start", pokemon, JS.getp(originalTeraSpecies, "requiredItem"), "[silent]")
			if (((not JS.seq(JS.getp(oSpecies, "types").size(), JS.getp(pokemon.species, "types").size()))) or ((not JS.seq(JS.getp(JS.getp(oSpecies, "types"), 1), JS.getp(JS.getp(pokemon.species, "types"), 1))))):
				this_.battle.add("-start", pokemon, "typechange", JS.join(JS.getp(pokemon.species, "types"), "/"), "[silent]")
	if (((JS.getp(pokemon.species, "name") == "Terapagos-Terastal")) and ((type == "Stellar"))):
		pokemon.formeChange("Terapagos-Stellar", JS.NULL, true)
	this_.battle.runEvent("AfterTerastallization", pokemon)

static func _actions_getMixedSpecies_7(this_, originalForme = null, formeChange = null, pokemon = null):
	var originalSpecies = this_.dex.species.get_(originalForme)
	var formeChangeSpecies = this_.dex.species.get_(formeChange)
	if JS.seq(JS.getp(originalSpecies, "baseSpecies"), JS.getp(formeChangeSpecies, "baseSpecies")):
		if ((JS.call_method(this_.battle.ruleTable, "has", ["natdexmod"])) or (((not (JS.getp(formeChangeSpecies, "isMega"))) and (not (JS.getp(formeChangeSpecies, "isPrimal")))))):
			return formeChangeSpecies
	var deltas = JS.call_method((this_), "getFormeChangeDeltas", [formeChangeSpecies, pokemon])
	var species = JS.call_method((this_), "mutateOriginalSpecies", [originalSpecies, deltas])
	return species

static func _actions_getFormeChangeDeltas_8(this_, formeChangeSpecies = null, pokemon = null):
	var baseSpecies = this_.dex.species.get_((JS.getp(formeChangeSpecies, "battleOnly") if JS.getp(formeChangeSpecies, "isMega") else JS.getp(formeChangeSpecies, "baseSpecies")))
	if (JS.getp(formeChangeSpecies, "name") == "Zygarde-Mega"):
		baseSpecies = this_.dex.species.get_("Zygarde-Complete")
	var deltas = {"ability": JS.getp(JS.getp(formeChangeSpecies, "abilities"), "0"), "baseStats": {}, "weighthg": (JS.getp(formeChangeSpecies, "weighthg") - JS.getp(baseSpecies, "weighthg")), "heightm": JS.div(((((JS.getp(formeChangeSpecies, "heightm") * 10)) - ((JS.getp(baseSpecies, "heightm") * 10)))), 10), "originalSpecies": JS.getp(formeChangeSpecies, "name"), "requiredItem": JS.getp(formeChangeSpecies, "requiredItem")}
	var statId = null
	for _k1 in JS.keys(JS.getp(formeChangeSpecies, "baseStats")):
		statId = _k1
		JS.setp(JS.getp(deltas, "baseStats"), statId, (JS.to_num(JS.getp(JS.getp(formeChangeSpecies, "baseStats"), statId)) - JS.to_num(JS.getp(JS.getp(baseSpecies, "baseStats"), statId))))
	var formeType = JS.NULL
	if JS.includes(["Arceus", "Silvally"], JS.getp(baseSpecies, "name")):
		JS.setp(deltas, "type", JS.getp(JS.getp(formeChangeSpecies, "types"), 0))
		formeType = "Primary"
	elif (JS.getp(formeChangeSpecies, "types").size() > JS.getp(baseSpecies, "types").size()):
		JS.setp(deltas, "type", JS.getp(JS.getp(formeChangeSpecies, "types"), 1))
	elif (JS.getp(formeChangeSpecies, "types").size() < JS.getp(baseSpecies, "types").size()):
		JS.setp(deltas, "type", ("mono" if JS.call_method(this_.battle.ruleTable, "has", ["mixandmegaoldaggronite"]) else JS.getp(JS.getp(baseSpecies, "types"), 0)))
	elif (not JS.seq(JS.getp(JS.getp(formeChangeSpecies, "types"), 1), JS.getp(JS.getp(baseSpecies, "types"), 1))):
		JS.setp(deltas, "type", JS.getp(JS.getp(formeChangeSpecies, "types"), 1))
	elif (not JS.seq(JS.getp(JS.getp(formeChangeSpecies, "types"), 0), JS.getp(JS.getp(baseSpecies, "types"), 0))):
		JS.setp(deltas, "type", JS.getp(JS.getp(formeChangeSpecies, "types"), 0))
		formeType = "Primary"
		JS.setp(deltas, "isMega", true)
	if ((JS.getp(formeChangeSpecies, "isMega")) and (not (formeType))):
		formeType = "Mega"
	if JS.getp(formeChangeSpecies, "isPrimal"):
		formeType = "Primal"
	if JS.getp(formeChangeSpecies, "name").ends_with("Crowned"):
		formeType = "Crowned"
	if formeType:
		JS.setp(deltas, "formeType", formeType)
	if ((((((not (JS.getp(deltas, "formeType"))) and (JS.getp(JS.getp(formeChangeSpecies, "abilities"), "H")))) and (pokemon))) and (JS.seq(JS.getp(JS.getp(pokemon.baseSpecies, "abilities"), "H"), JS.getp(pokemon.getAbility(), "name")))):
		JS.setp(deltas, "ability", JS.getp(JS.getp(formeChangeSpecies, "abilities"), "H"))
	return deltas

static func _actions_mutateOriginalSpecies_9(this_, speciesOrForme = null, deltas = null):
	if not (JS.truthy(deltas)):
		JS.throw_error(JS.error("Must specify deltas!", "TypeError"))
		return null
	var species = JS.call_fn(this_.dex.deepClone, this_.dex, [this_.dex.species.get_(speciesOrForme)])
	JS.setp(species, "abilities", {"0": JS.getp(deltas, "ability")})
	if JS.seq(JS.getp(deltas, "formeType"), "Primary"):
		var secondType = JS.getp(JS.getp(species, "types"), 1)
		JS.setp(species, "types", [JS.getp(deltas, "type")])
		if ((JS.truthy(secondType)) and ((not JS.seq(secondType, JS.getp(deltas, "type"))))):
			JS.call_method(JS.getp(species, "types"), "push", [secondType])
	elif JS.seq(JS.getp(JS.getp(species, "types"), 0), JS.getp(deltas, "type")):
		JS.setp(species, "types", [JS.getp(deltas, "type")])
	elif JS.seq(JS.getp(deltas, "type"), "mono"):
		JS.setp(species, "types", [JS.getp(JS.getp(species, "types"), 0)])
	elif JS.truthy(JS.getp(deltas, "type")):
		JS.setp(species, "types", [JS.getp(JS.getp(species, "types"), 0), JS.getp(deltas, "type")])
	var baseStats = JS.getp(species, "baseStats")
	for _k1 in JS.keys(baseStats):
		var statName = _k1
		JS.setp(baseStats, statName, JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.add(JS.getp(baseStats, statName), JS.getp(JS.getp(deltas, "baseStats"), statName)), 1, 255]))
	JS.setp(species, "weighthg", JS.max_(1, JS.add(JS.getp(species, "weighthg"), JS.getp(deltas, "weighthg"))))
	JS.setp(species, "heightm", JS.max_(0.1, JS.div(((((JS.to_num(JS.getp(species, "heightm")) * 10)) + ((JS.to_num(JS.getp(deltas, "heightm")) * 10)))), 10)))
	JS.setp(species, "originalSpecies", JS.getp(deltas, "originalSpecies"))
	JS.setp(species, "requiredItem", JS.getp(deltas, "requiredItem"))
	if ((JS.seq(JS.getp(deltas, "formeType"), "Mega")) or (JS.truthy(JS.getp(deltas, "isMega")))):
		JS.setp(species, "isMega", true)
	if JS.seq(JS.getp(deltas, "formeType"), "Primal"):
		JS.setp(species, "isPrimal", true)
	return species

