class_name PSModBiomechmonsAbilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/biomechmons/abilities.ts.

static var Abilities: Dictionary = {
	"magician": {"inherit": true, "onAfterMoveSecondarySelf": JSFunction.new(PSModBiomechmonsAbilities._magician_onAfterMoveSecondarySelf_1, true)},
	"neutralizinggas": {"inherit": true, "onSwitchIn": JSFunction.new(PSModBiomechmonsAbilities._neutralizinggas_onSwitchIn_2, true), "onEnd": JSFunction.new(PSModBiomechmonsAbilities._neutralizinggas_onEnd_3, true)},
	"pickpocket": {"inherit": true, "onAfterMoveSecondary": JSFunction.new(PSModBiomechmonsAbilities._pickpocket_onAfterMoveSecondary_4, true)},
	"trace": {"inherit": true, "onStart": JSFunction.new(PSModBiomechmonsAbilities._trace_onStart_5, true), "onUpdate": JSFunction.new(PSModBiomechmonsAbilities._trace_onUpdate_6, true)},
}

static func _magician_onAfterMoveSecondarySelf_1(battle, source = null, target = null, move = null):
	if ((((((((((((not (JS.truthy(move))) or (JS.seq(source.switchFlag, true)))) or (not (JS.truthy(JS.getp(move, "hitTargets")))))) or (JS.truthy(source.item)))) or (JS.truthy(JS.getp(source.volatiles, "gem"))))) or (JS.seq(JS.getp(move, "id"), "fling")))) or ((JS.getp(move, "category") == "Status"))):
		return null
	var hitTargets = JS.getp(move, "hitTargets")
	battle.speedSort(hitTargets)
	var _it1 = hitTargets
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if (not JS.seq(pokemon, source)):
			var yourItem = pokemon.takeItem(source)
			if not (yourItem):
				continue
			if not (source.setItem(yourItem)):
				if not (JS.getp(battle.dex.items.get_(JS.getp(yourItem, "id")), "exists")):
					pokemon.setItem(JS.getp(yourItem, "id"))
					continue
				pokemon.item = JS.getp(yourItem, "id")
				continue
			battle.add("-item", source, yourItem, "[from] ability: Magician", ("[of] " + JS.string(pokemon)))
			return null

static func _neutralizinggas_onSwitchIn_2(battle, pokemon = null):
	battle.add("-ability", pokemon, "Neutralizing Gas")
	JS.setp(pokemon.abilityState, "ending", false)
	var strongWeathers = ["desolateland", "primordialsea", "deltastream"]
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if target.hasItem("Ability Shield"):
			battle.add("-block", target, "item: Ability Shield")
			continue
		if JS.truthy(JS.getp(target.volatiles, "commanding")):
			continue
		if target.illusion:
			battle.singleEvent("End", battle.dex.abilities.get_("Illusion"), target.abilityState, target, pokemon, "neutralizinggas")
		if JS.truthy(JS.getp(target.volatiles, "slowstart")):
			JS.del(target.volatiles, "slowstart")
			battle.add("-end", target, "Slow Start", "[silent]")
		if JS.includes(strongWeathers, JS.getp(target.getAbility(), "id")):
			battle.singleEvent("End", battle.dex.abilities.get_(JS.getp(target.getAbility(), "id")), target.abilityState, target, pokemon, "neutralizinggas")
		if not (JS.getp(battle.dex.abilities.get_(target.ability), "exists")):
			var _f3 = func(e = null):
				return (JS.getp(e, "inSlot") == "Ability")
			var isItem = JS.call_method((JS.getp(JS.getp(target.m, "scrambled"), "items")), "findIndex", [_f3])
			if (isItem >= 0):
				target.removeVolatile(("item:" + JS.string(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(target.m, "scrambled"), "items"), isItem), "thing")]))))
			else:
				var _f4 = func(e_3 = null):
					return (JS.getp(e_3, "inSlot") == "Ability")
				if (JS.call_method((JS.getp(JS.getp(target.m, "scrambled"), "moves")), "findIndex", [_f4]) >= 0):
					var _f5 = func(e_4 = null):
						return (JS.getp(e_4, "inSlot") == "Ability")
					var isMove = JS.call_method((JS.getp(JS.getp(target.m, "scrambled"), "moves")), "findIndex", [_f5])
					var _f6 = func(m = null):
						return JS.seq(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(target.m, "scrambled"), "moves"), isMove), "thing")]), JS.getp(m, "id"))
					var indexOfMove = JS.find_index(target.moveSlots, _f6)
					if (indexOfMove >= 0):
						JS.splice(target.moveSlots, indexOfMove, 1, [])

static func _neutralizinggas_onEnd_3(battle, source = null):
	if JS.getp(source, "transformed"):
		return null
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if (((not JS.seq(pokemon, source))) and (pokemon.hasAbility("Neutralizing Gas"))):
			return null
	battle.add("-end", source, "ability: Neutralizing Gas")
	if JS.truthy(JS.getp(JS.getp(source, "abilityState"), "ending")):
		return null
	JS.setp(JS.getp(source, "abilityState"), "ending", true)
	var sortedActive = battle.getAllActive()
	battle.speedSort(sortedActive)
	var _it3 = sortedActive
	var _i4 = 0
	while _i4 < _it3.size():
		var pokemon_2 = _it3[_i4]
		_i4 += 1
		if (not JS.seq(pokemon_2, source)):
			if JS.truthy(JS.getp(JS.getp(pokemon_2.getAbility(), "flags"), "cantsuppress")):
				continue
			if pokemon_2.hasItem("abilityshield"):
				continue
			battle.singleEvent("Start", pokemon_2.getAbility(), pokemon_2.abilityState, pokemon_2)
			if JS.seq(pokemon_2.ability, "gluttony"):
				JS.setp(pokemon_2.abilityState, "gluttony", false)
		if not (JS.getp(battle.dex.abilities.get_(pokemon_2.ability), "exists")):
			var _f5 = func(e = null):
				return (JS.getp(e, "inSlot") == "Ability")
			var isItem = JS.call_method((JS.getp(JS.getp(pokemon_2.m, "scrambled"), "items")), "findIndex", [_f5])
			if (isItem >= 0):
				pokemon_2.addVolatile(("item:" + JS.string(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(pokemon_2.m, "scrambled"), "items"), isItem), "thing")]))))
			else:
				var _f6 = func(e_3 = null):
					return (JS.getp(e_3, "inSlot") == "Ability")
				if (JS.call_method((JS.getp(JS.getp(pokemon_2.m, "scrambled"), "moves")), "findIndex", [_f6]) >= 0):
					var _f7 = func(e_4 = null):
						return (JS.getp(e_4, "inSlot") == "Ability")
					var findMove = JS.call_method((JS.getp(JS.getp(pokemon_2.m, "scrambled"), "moves")), "findIndex", [_f7])
					var _f8 = func(e_5 = null):
						return JS.seq(JS.getp(e_5, "id"), JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(pokemon_2.m, "scrambled"), "moves"), findMove), "thing")]))
					var findSlot = JS.find(pokemon_2.baseMoveSlots, _f8)
					pokemon_2.moveSlots.append(JS.call_fn(battle.dex.deepClone, battle.dex, [findSlot]))

static func _pickpocket_onAfterMoveSecondary_4(battle, target = null, source = null, move = null):
	if ((((source) and ((not JS.seq(source, target))))) and (JS.truthy((null if JS.nullish(move) else JS.getp(JS.getp(move, "flags"), "contact"))))):
		if ((((((JS.truthy(target.item)) or (JS.truthy(target.switchFlag)))) or (target.forceSwitchFlag))) or (JS.seq(source.switchFlag, true))):
			return null
		var yourItem = source.takeItem(target)
		if not (yourItem):
			return null
		if not (target.setItem(yourItem)):
			if not (JS.getp(battle.dex.items.get_(JS.getp(yourItem, "id")), "exists")):
				target.setItem(JS.getp(yourItem, "id"))
				return null
			source.item = JS.getp(yourItem, "id")
			return null
		battle.add("-enditem", source, yourItem, "[silent]", "[from] ability: Pickpocket", ("[of] " + JS.string(source)))
		battle.add("-item", target, yourItem, "[from] ability: Pickpocket", ("[of] " + JS.string(source)))

static func _trace_onStart_5(battle, pokemon = null):
	JS.setp(battle.effectState, "seek", true)
	var _f1 = func(foeActive = null):
		return JS.seq(foeActive.ability, "noability")
	if JS.some(pokemon.adjacentFoes(), _f1):
		JS.setp(battle.effectState, "seek", false)
	if ((pokemon.hasItem("Ability Shield")) and (JS.seq(JS.call_fn(battle.toID, battle, [pokemon.ability]), "trace"))):
		battle.add("-block", pokemon, "item: Ability Shield")
		JS.setp(battle.effectState, "seek", false)
	if JS.truthy(JS.getp(battle.effectState, "seek")):
		battle.singleEvent("Update", battle.effect, battle.effectState, pokemon)

static func _trace_onUpdate_6(battle, pokemon = null):
	if not (JS.truthy(JS.getp(battle.effectState, "seek"))):
		return null
	var _f1 = func(target = null):
		return ((not (JS.truthy(JS.getp(JS.getp(target.getAbility(), "flags"), "notrace")))) and ((not JS.seq(target.ability, "noability"))))
	var possibleTargets = JS.filter(pokemon.adjacentFoes(), _f1)
	if not (JS.truthy(possibleTargets.size())):
		return null
	var target_2 = battle.sample(possibleTargets)
	var ability = target_2.getAbility()
	if JS.seq(JS.call_fn(battle.toID, battle, [pokemon.item]), "trace"):
		battle.add("-ability", pokemon, JS.getp(ability, "name"), "Trace")
		pokemon.setItem(JS.getp(ability, "name"))
		return null
	elif JS.seq((null if JS.nullish(JS.getp(pokemon.volatiles, "ability:trace")) else JS.getp(JS.getp(pokemon.volatiles, "ability:trace"), "inSlot")), "Move"):
		if JS.getp(battle.dex.abilities.get_(JS.getp(ability, "name")), "exists"):
			pokemon.removeVolatile("ability:trace")
			var _f2 = func(e = null):
				return ((JS.seq(JS.call_fn(battle.toID, battle, [JS.getp(e, "thing")]), "trace")) and ((JS.getp(e, "inSlot") == "Move")))
			JS.call_method(JS.getp(JS.getp(pokemon.m, "scrambled"), "abilities"), "splice", [JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "abilities")), "findIndex", [_f2]), 1])
			battle.add("-ability", pokemon, JS.getp(ability, "name"), "Trace")
			pokemon.addVolatile(("ability:" + JS.string(JS.getp(ability, "id"))))
			JS.call_method(JS.getp(JS.getp(pokemon.m, "scrambled"), "abilities"), "push", [{"thing": JS.getp(ability, "name"), "inSlot": "Move"}])
		elif JS.getp(battle.dex.items.get_(JS.getp(ability, "name")), "exists"):
			pokemon.removeVolatile("ability:trace")
			var _f3 = func(e_2 = null):
				return ((JS.seq(JS.call_fn(battle.toID, battle, [JS.getp(e_2, "thing")]), "trace")) and ((JS.getp(e_2, "inSlot") == "Move")))
			JS.call_method(JS.getp(JS.getp(pokemon.m, "scrambled"), "abilities"), "splice", [JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "abilities")), "findIndex", [_f3]), 1])
			battle.add("-ability", pokemon, JS.getp(ability, "name"), "Trace")
			pokemon.addVolatile(("item:" + JS.string(JS.getp(ability, "id"))))
			JS.call_method(JS.getp(JS.getp(pokemon.m, "scrambled"), "items"), "push", [{"thing": JS.getp(battle.dex.items.get_(JS.getp(ability, "name")), "name"), "inSlot": "Move"}])
		else:
			var move = battle.dex.moves.get_(JS.getp(ability, "name"))
			if JS.getp(move, "exists"):
				pokemon.removeVolatile("ability:trace")
				var _f4 = func(e_3 = null):
					return ((JS.seq(JS.call_fn(battle.toID, battle, [JS.getp(e_3, "thing")]), "trace")) and ((JS.getp(e_3, "inSlot") == "Move")))
				JS.call_method(JS.getp(JS.getp(pokemon.m, "scrambled"), "abilities"), "splice", [JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "abilities")), "findIndex", [_f4]), 1])
				battle.add("-ability", pokemon, JS.getp(move, "name"), "Trace")
				var ppUps = (0 if JS.getp(move, "noPPBoosts") else 3)
				var basePP = battle.calculatePP(move, ppUps)
				var newMove = {"move": JS.getp(move, "name"), "id": JS.getp(move, "id"), "pp": basePP, "maxpp": basePP, "target": JS.getp(move, "target"), "disabled": false, "used": false}
				pokemon.baseMoveSlots.append(newMove)
				pokemon.moveSlots.append(newMove)
				pokemon.ppUps.append(ppUps)
		return null
	pokemon.setAbility(ability, target_2)

