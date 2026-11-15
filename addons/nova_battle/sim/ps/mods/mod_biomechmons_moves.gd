class_name PSModBiomechmonsMoves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/biomechmons/moves.ts.

static var Moves: Dictionary = {
	"covet": {"inherit": true, "onAfterHit": JSFunction.new(PSModBiomechmonsMoves._covet_onAfterHit_1, true)},
	"embargo": {"inherit": true, "condition": {"duration": 5, "onStart": JSFunction.new(PSModBiomechmonsMoves._embargo_onStart_2, true), "onResidualOrder": 21, "onEnd": JSFunction.new(PSModBiomechmonsMoves._embargo_onEnd_3, true)}},
	"magicroom": {"inherit": true, "condition": {"duration": 5, "durationCallback": JSFunction.new(PSModBiomechmonsMoves._magicroom_durationCallback_4, true), "onFieldStart": JSFunction.new(PSModBiomechmonsMoves._magicroom_onFieldStart_5, true), "onFieldRestart": JSFunction.new(PSModBiomechmonsMoves._magicroom_onFieldRestart_6, true), "onFieldResidualOrder": 27, "onFieldResidualSubOrder": 6, "onFieldEnd": JSFunction.new(PSModBiomechmonsMoves._magicroom_onFieldEnd_7, true)}},
	"gastroacid": {"inherit": true, "condition": {"onStart": JSFunction.new(PSModBiomechmonsMoves._gastroacid_onStart_8, true)}},
	"trick": {"inherit": true, "onHit": JSFunction.new(PSModBiomechmonsMoves._trick_onHit_9, true)},
	"sketch": {"inherit": true, "onHit": JSFunction.new(PSModBiomechmonsMoves._sketch_onHit_10, true)},
	"skillswap": {"inherit": true, "onTryHit": JSFunction.new(PSModBiomechmonsMoves._skillswap_onTryHit_11, true), "onHit": JSFunction.new(PSModBiomechmonsMoves._skillswap_onHit_12, true)},
	"switcheroo": {"inherit": true, "onHit": JSFunction.new(PSModBiomechmonsMoves._switcheroo_onHit_13, true)},
	"thief": {"inherit": true, "onAfterHit": JSFunction.new(PSModBiomechmonsMoves._thief_onAfterHit_14, true)},
}

static func _covet_onAfterHit_1(battle, target = null, source = null, move = null):
	if ((JS.truthy(source.item)) or (JS.truthy(JS.getp(source.volatiles, "gem")))):
		return null
	var yourItem = target.takeItem(source)
	if not (yourItem):
		return null
	if ((not (JS.truthy(battle.singleEvent("TakeItem", yourItem, target.itemState, source, target, move, yourItem)))) or (not (source.setItem(yourItem)))):
		if not (JS.getp(battle.dex.items.get_(JS.getp(yourItem, "id")), "exists")):
			target.setItem(JS.getp(yourItem, "id"))
			return null
		target.item = JS.getp(yourItem, "id")
		return null
	battle.add("-item", source, yourItem, "[from] move: Covet", ("[of] " + JS.string(target)))

static func _embargo_onStart_2(battle, pokemon = null):
	battle.add("-start", pokemon, "Embargo")
	battle.singleEvent("End", pokemon.getItem(), pokemon.itemState, pokemon)
	if not (JS.getp(battle.dex.items.get_(pokemon.item), "exists")):
		var _f1 = func(e = null):
			return (JS.getp(e, "inSlot") == "Item")
		var isAbil = JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "abilities")), "findIndex", [_f1])
		if (isAbil >= 0):
			pokemon.removeVolatile(("ability:" + JS.string(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(pokemon.m, "scrambled"), "abilities"), isAbil), "thing")]))))
		else:
			var _f2 = func(e_3 = null):
				return (JS.getp(e_3, "inSlot") == "Item")
			if (JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "moves")), "findIndex", [_f2]) >= 0):
				var _f3 = func(e_4 = null):
					return (JS.getp(e_4, "inSlot") == "Item")
				var isMove = JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "moves")), "findIndex", [_f3])
				var _f4 = func(m = null):
					return JS.seq(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(pokemon.m, "scrambled"), "moves"), isMove), "thing")]), JS.getp(m, "id"))
				var slotNo = JS.find_index(pokemon.moveSlots, _f4)
				if (slotNo >= 0):
					JS.splice(pokemon.moveSlots, slotNo, 1, [])

static func _embargo_onEnd_3(battle, pokemon = null):
	battle.add("-end", pokemon, "Embargo")
	if not (JS.getp(battle.dex.items.get_(pokemon.item), "exists")):
		var _f1 = func(e = null):
			return (JS.getp(e, "inSlot") == "Item")
		var isAbil = JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "abilities")), "findIndex", [_f1])
		if (isAbil >= 0):
			pokemon.addVolatile(("ability:" + JS.string(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(pokemon.m, "scrambled"), "abilities"), isAbil), "thing")]))))
		else:
			var _f2 = func(e_3 = null):
				return (JS.getp(e_3, "inSlot") == "Item")
			if (JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "moves")), "findIndex", [_f2]) >= 0):
				var _f3 = func(e_4 = null):
					return (JS.getp(e_4, "inSlot") == "Item")
				var findMove = JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "moves")), "findIndex", [_f3])
				var _f4 = func(e_5 = null):
					return JS.seq(JS.getp(e_5, "id"), JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(pokemon.m, "scrambled"), "moves"), findMove), "thing")]))
				var findSlot = JS.find(pokemon.baseMoveSlots, _f4)
				pokemon.moveSlots.append(JS.call_fn(battle.dex.deepClone, battle.dex, [findSlot]))

static func _magicroom_durationCallback_4(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-activate", source, "ability: Persistent", "[move] Magic Room")
		return 7
	return 5

static func _magicroom_onFieldStart_5(battle, target = null, source = null):
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-fieldstart", "move: Magic Room", ("[of] " + JS.string(source)), "[persistent]")
	else:
		battle.add("-fieldstart", "move: Magic Room", ("[of] " + JS.string(source)))
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var mon = _it1[_i2]
		_i2 += 1
		battle.singleEvent("End", mon.getItem(), mon.itemState, mon)
		if not (JS.getp(battle.dex.items.get_(mon.item), "exists")):
			var _f3 = func(e = null):
				return (JS.getp(e, "inSlot") == "Item")
			var isAbil = JS.call_method((JS.getp(JS.getp(mon.m, "scrambled"), "abilities")), "findIndex", [_f3])
			if (isAbil >= 0):
				mon.removeVolatile(("ability:" + JS.string(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(mon.m, "scrambled"), "abilities"), isAbil), "thing")]))))
			else:
				var _f4 = func(e_3 = null):
					return (JS.getp(e_3, "inSlot") == "Item")
				if (JS.call_method((JS.getp(JS.getp(mon.m, "scrambled"), "moves")), "findIndex", [_f4]) >= 0):
					var _f5 = func(e_4 = null):
						return (JS.getp(e_4, "inSlot") == "Item")
					var isMove = JS.call_method((JS.getp(JS.getp(mon.m, "scrambled"), "moves")), "findIndex", [_f5])
					var _f6 = func(m = null):
						return JS.seq(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(mon.m, "scrambled"), "moves"), isMove), "thing")]), JS.getp(m, "id"))
					var slotNo = JS.find_index(mon.moveSlots, _f6)
					if (slotNo >= 0):
						JS.splice(mon.moveSlots, slotNo, 1, [])

static func _magicroom_onFieldRestart_6(battle, target = null, source = null):
	battle.field.removePseudoWeather("magicroom")

static func _magicroom_onFieldEnd_7(battle):
	battle.add("-fieldend", "move: Magic Room", ("[of] " + JS.string(JS.getp(battle.effectState, "source"))))
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if not (JS.getp(battle.dex.items.get_(pokemon.item), "exists")):
			var _f3 = func(e = null):
				return (JS.getp(e, "inSlot") == "Item")
			var isAbil = JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "abilities")), "findIndex", [_f3])
			if (isAbil >= 0):
				pokemon.addVolatile(("ability:" + JS.string(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(pokemon.m, "scrambled"), "abilities"), isAbil), "thing")]))))
			else:
				var _f4 = func(e_3 = null):
					return (JS.getp(e_3, "inSlot") == "Item")
				if (JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "moves")), "findIndex", [_f4]) >= 0):
					var _f5 = func(e_4 = null):
						return (JS.getp(e_4, "inSlot") == "Item")
					var findMove = JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "moves")), "findIndex", [_f5])
					var _f6 = func(e_5 = null):
						return JS.seq(JS.getp(e_5, "id"), JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(pokemon.m, "scrambled"), "moves"), findMove), "thing")]))
					var findSlot = JS.find(pokemon.baseMoveSlots, _f6)
					pokemon.moveSlots.append(JS.call_fn(battle.dex.deepClone, battle.dex, [findSlot]))

static func _gastroacid_onStart_8(battle, pokemon = null):
	battle.add("-endability", pokemon)
	battle.singleEvent("End", pokemon.getAbility(), pokemon.abilityState, pokemon, pokemon, "gastroacid")
	if not (JS.getp(battle.dex.abilities.get_(pokemon.ability), "exists")):
		var _f1 = func(e = null):
			return (JS.getp(e, "inSlot") == "Ability")
		var isItem = JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "items")), "findIndex", [_f1])
		if (isItem >= 0):
			pokemon.removeVolatile(("item:" + JS.string(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(pokemon.m, "scrambled"), "items"), isItem), "thing")]))))
		else:
			var _f2 = func(e_3 = null):
				return (JS.getp(e_3, "inSlot") == "Ability")
			if (JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "moves")), "findIndex", [_f2]) >= 0):
				var _f3 = func(e_4 = null):
					return (JS.getp(e_4, "inSlot") == "Ability")
				var isMove = JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "moves")), "findIndex", [_f3])
				var _f4 = func(m = null):
					return JS.seq(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(pokemon.m, "scrambled"), "moves"), isMove), "thing")]), JS.getp(m, "id"))
				var slotNo = JS.find_index(pokemon.moveSlots, _f4)
				if (slotNo >= 0):
					JS.splice(pokemon.moveSlots, slotNo, 1, [])

static func _trick_onHit_9(battle, target = null, source = null, move = null):
	var yourItem = target.takeItem(source)
	var myItem = source.takeItem()
	if ((((JS.truthy(target.item)) or (JS.truthy(source.item)))) or (((not (yourItem)) and (not (myItem))))):
		if yourItem:
			if not (JS.getp(battle.dex.items.get_(JS.getp(yourItem, "id")), "exists")):
				target.setItem(JS.getp(yourItem, "id"))
			else:
				target.item = JS.getp(yourItem, "id")
		if myItem:
			if not (JS.getp(battle.dex.items.get_(JS.getp(myItem, "id")), "exists")):
				source.setItem(JS.getp(myItem, "id"))
			else:
				source.item = JS.getp(myItem, "id")
		return false
	if ((((myItem) and (not (JS.truthy(battle.singleEvent("TakeItem", myItem, source.itemState, target, source, move, myItem)))))) or (((yourItem) and (not (JS.truthy(battle.singleEvent("TakeItem", yourItem, target.itemState, source, target, move, yourItem))))))):
		if yourItem:
			if not (JS.getp(battle.dex.items.get_(JS.getp(yourItem, "id")), "exists")):
				target.setItem(JS.getp(yourItem, "id"))
			else:
				target.item = JS.getp(yourItem, "id")
		if myItem:
			if not (JS.getp(battle.dex.items.get_(JS.getp(myItem, "id")), "exists")):
				source.setItem(JS.getp(myItem, "id"))
			else:
				source.item = JS.getp(myItem, "id")
		return false
	battle.add("-activate", source, "move: Trick", ("[of] " + JS.string(target)))
	if myItem:
		target.setItem(myItem)
		battle.add("-item", target, myItem, "[from] move: Trick")
	else:
		battle.add("-enditem", target, yourItem, "[silent]", "[from] move: Trick")
	if yourItem:
		source.setItem(yourItem)
		battle.add("-item", source, yourItem, "[from] move: Trick")
	else:
		battle.add("-enditem", source, myItem, "[silent]", "[from] move: Trick")

static func _sketch_onHit_10(battle, target = null, source = null):
	var move = target.lastMove
	if ((((source.transformed) or (not (JS.truthy(move))))) or (JS.includes(source.moves, JS.getp(move, "id")))):
		return false
	if ((((JS.truthy(JS.getp(JS.getp(move, "flags"), "nosketch"))) or (JS.getp(move, "isZ")))) or (JS.getp(move, "isMax"))):
		return false
	var sketchIndex = JS.index_of(source.moves, "sketch")
	if (sketchIndex < 0):
		return false
	if JS.seq(JS.call_fn(battle.toID, battle, [source.item]), "sketch"):
		source.setItem(JS.getp(move, "name"))
		battle.add("-activate", source, "move: Sketch", JS.getp(move, "name"))
		return null
	elif JS.seq(JS.call_fn(battle.toID, battle, [source.ability]), "sketch"):
		source.setAbility(JS.getp(move, "name"))
		battle.add("-activate", source, "move: Sketch", JS.getp(move, "name"))
		return null
	var sketchedMove = {"move": JS.getp(move, "name"), "id": JS.getp(move, "id"), "pp": JS.getp(move, "pp"), "maxpp": JS.getp(move, "pp"), "target": JS.getp(move, "target"), "disabled": false, "used": false}
	JS.setp(source.moveSlots, sketchIndex, sketchedMove)
	JS.setp(source.baseMoveSlots, sketchIndex, sketchedMove)
	battle.add("-activate", source, "move: Sketch", JS.getp(move, "name"))

static func _skillswap_onTryHit_11(battle, target = null, source = null):
	var targetAbility = target.getAbility()
	var sourceAbility = source.getAbility()
	if ((((JS.truthy(JS.getp(JS.getp(sourceAbility, "flags"), "failskillswap"))) or (JS.truthy(JS.getp(JS.getp(targetAbility, "flags"), "failskillswap"))))) or (JS.truthy(JS.getp(target.volatiles, "dynamax")))):
		return false
	var sourceCanBeSet = battle.runEvent("SetAbility", source, source, battle.effect, targetAbility)
	if ((not (JS.getp(battle.dex.abilities.get_(sourceAbility), "exists"))) and (JS.getp(battle.dex.items.get_(JS.getp(sourceAbility, "id")), "exists"))):
		sourceCanBeSet = battle.runEvent("TakeItem", source, source, battle.effect, battle.dex.items.get_(JS.getp(sourceAbility, "id")))
	if not (JS.truthy(sourceCanBeSet)):
		return sourceCanBeSet
	var targetCanBeSet = battle.runEvent("SetAbility", target, source, battle.effect, sourceAbility)
	if ((not (JS.getp(battle.dex.abilities.get_(targetAbility), "exists"))) and (JS.getp(battle.dex.items.get_(JS.getp(targetAbility, "id")), "exists"))):
		targetCanBeSet = battle.runEvent("TakeItem", target, source, battle.effect, battle.dex.items.get_(JS.getp(targetAbility, "id")))
	if not (JS.truthy(targetCanBeSet)):
		return targetCanBeSet

static func _skillswap_onHit_12(battle, target = null, source = null, move = null):
	var targetAbility = target.getAbility()
	var sourceAbility = source.getAbility()
	var sourceIsBMM = (not JS.getp(battle.dex.abilities.get_(sourceAbility), "exists"))
	var targetIsBMM = (not JS.getp(battle.dex.abilities.get_(targetAbility), "exists"))
	if target.isAlly(source):
		battle.add("-activate", source, "move: Skill Swap", "", "", ("[of] " + JS.string(target)))
	else:
		battle.add("-activate", source, "move: Skill Swap", targetAbility, sourceAbility, ("[of] " + JS.string(target)))
	battle.singleEvent("End", sourceAbility, source.abilityState, source)
	if sourceIsBMM:
		var _f1 = func(e = null):
			return (JS.getp(e, "inSlot") == "Ability")
		var isItem = JS.call_method((JS.getp(JS.getp(source.m, "scrambled"), "items")), "findIndex", [_f1])
		if (isItem >= 0):
			source.removeVolatile(("item:" + JS.string(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(source.m, "scrambled"), "items"), isItem), "thing")]))))
			JS.call_method(JS.getp(JS.getp(source.m, "scrambled"), "items"), "splice", [isItem, 1])
		else:
			var _f2 = func(e_3 = null):
				return (JS.getp(e_3, "inSlot") == "Ability")
			if (JS.call_method((JS.getp(JS.getp(source.m, "scrambled"), "moves")), "findIndex", [_f2]) >= 0):
				var _f3 = func(e_4 = null):
					return (JS.getp(e_4, "inSlot") == "Ability")
				var isMove = JS.call_method((JS.getp(JS.getp(source.m, "scrambled"), "moves")), "findIndex", [_f3])
				var _f4 = func(m = null):
					return JS.seq(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(source.m, "scrambled"), "moves"), isMove), "thing")]), JS.getp(m, "id"))
				JS.splice(source.baseMoveSlots, JS.find_index(source.baseMoveSlots, _f4), 1, [])
				var _f5 = func(m_2 = null):
					return JS.seq(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(source.m, "scrambled"), "moves"), isMove), "thing")]), JS.getp(m_2, "id"))
				JS.splice(source.moveSlots, JS.find_index(source.moveSlots, _f5), 1, [])
				JS.call_method(JS.getp(JS.getp(source.m, "scrambled"), "moves"), "splice", [isMove, 1])
	battle.singleEvent("End", targetAbility, target.abilityState, target)
	if targetIsBMM:
		var _f6 = func(e_5 = null):
			return (JS.getp(e_5, "inSlot") == "Ability")
		var isItem_2 = JS.call_method((JS.getp(JS.getp(target.m, "scrambled"), "items")), "findIndex", [_f6])
		if (isItem_2 >= 0):
			target.removeVolatile(("item:" + JS.string(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(target.m, "scrambled"), "items"), isItem_2), "thing")]))))
			JS.call_method(JS.getp(JS.getp(target.m, "scrambled"), "items"), "splice", [isItem_2, 1])
		else:
			var _f7 = func(e_7 = null):
				return (JS.getp(e_7, "inSlot") == "Ability")
			if (JS.call_method((JS.getp(JS.getp(target.m, "scrambled"), "moves")), "findIndex", [_f7]) >= 0):
				var _f8 = func(e_8 = null):
					return (JS.getp(e_8, "inSlot") == "Ability")
				var isMove_2 = JS.call_method((JS.getp(JS.getp(target.m, "scrambled"), "moves")), "findIndex", [_f8])
				var _f9 = func(m_3 = null):
					return JS.seq(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(target.m, "scrambled"), "moves"), isMove_2), "thing")]), JS.getp(m_3, "id"))
				JS.splice(target.baseMoveSlots, JS.find_index(target.baseMoveSlots, _f9), 1, [])
				var _f10 = func(m_4 = null):
					return JS.seq(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(target.m, "scrambled"), "moves"), isMove_2), "thing")]), JS.getp(m_4, "id"))
				JS.splice(target.moveSlots, JS.find_index(target.moveSlots, _f10), 1, [])
				JS.call_method(JS.getp(JS.getp(target.m, "scrambled"), "moves"), "splice", [isMove_2, 1])
	source.baseAbility = JS.getp(targetAbility, "id")
	source.ability = source.baseAbility
	target.baseAbility = JS.getp(sourceAbility, "id")
	target.ability = target.baseAbility
	source.abilityState = battle.initEffectState({"id": JS.call_fn(battle.toID, battle, [source.ability]), "target": source})
	target.abilityState = battle.initEffectState({"id": JS.call_fn(battle.toID, battle, [target.ability]), "target": target})
	source.volatileStaleness = null
	if not (target.isAlly(source)):
		target.volatileStaleness = "external"
	battle.singleEvent("Start", targetAbility, source.abilityState, source)
	if targetIsBMM:
		if JS.getp(battle.dex.items.get_(JS.getp(targetAbility, "id")), "exists"):
			JS.call_method(JS.getp(JS.getp(source.m, "scrambled"), "items"), "push", [{"thing": JS.getp(targetAbility, "id"), "inSlot": "Ability"}])
			var effect = ("item:" + JS.string(JS.call_fn(battle.toID, battle, [JS.getp(targetAbility, "id")])))
			source.addVolatile(effect)
			JS.setp(JS.getp(source.volatiles, effect), "inSlot", "Ability")
		else:
			JS.call_method(JS.getp(JS.getp(source.m, "scrambled"), "moves"), "push", [{"thing": JS.getp(targetAbility, "id"), "inSlot": "Ability"}])
			var bmmMove = battle.dex.moves.get_(JS.getp(targetAbility, "id"))
			var ppUps = (0 if JS.getp(move, "noPPBoosts") else 3)
			var basePP = battle.calculatePP(move, ppUps)
			var newMove = {"move": JS.getp(bmmMove, "name"), "id": JS.getp(bmmMove, "id"), "pp": basePP, "maxpp": basePP, "target": JS.getp(bmmMove, "target"), "disabled": false, "used": false}
			source.baseMoveSlots.append(newMove)
			source.moveSlots.append(newMove)
			source.ppUps.append(ppUps)
	battle.singleEvent("Start", sourceAbility, target.abilityState, target)
	if sourceIsBMM:
		if JS.getp(battle.dex.items.get_(JS.getp(sourceAbility, "id")), "exists"):
			JS.call_method(JS.getp(JS.getp(target.m, "scrambled"), "items"), "push", [{"thing": JS.getp(sourceAbility, "id"), "inSlot": "Ability"}])
			var effect_2 = ("item:" + JS.string(JS.call_fn(battle.toID, battle, [JS.getp(sourceAbility, "id")])))
			target.addVolatile(effect_2)
			JS.setp(JS.getp(target.volatiles, effect_2), "inSlot", "Ability")
		else:
			JS.call_method(JS.getp(JS.getp(target.m, "scrambled"), "moves"), "push", [{"thing": JS.getp(sourceAbility, "id"), "inSlot": "Ability"}])
			var bmmMove_2 = battle.dex.moves.get_(JS.getp(sourceAbility, "id"))
			var ppUps_2 = (0 if JS.getp(move, "noPPBoosts") else 3)
			var basePP_2 = battle.calculatePP(move, ppUps_2)
			var newMove_2 = {"move": JS.getp(bmmMove_2, "name"), "id": JS.getp(bmmMove_2, "id"), "pp": basePP_2, "maxpp": basePP_2, "target": JS.getp(bmmMove_2, "target"), "disabled": false, "used": false}
			target.baseMoveSlots.append(newMove_2)
			target.moveSlots.append(newMove_2)
			target.ppUps.append(ppUps_2)

static func _switcheroo_onHit_13(battle, target = null, source = null, move = null):
	var yourItem = target.takeItem(source)
	var myItem = source.takeItem()
	if ((((JS.truthy(target.item)) or (JS.truthy(source.item)))) or (((not (yourItem)) and (not (myItem))))):
		if yourItem:
			if not (JS.getp(battle.dex.items.get_(JS.getp(yourItem, "id")), "exists")):
				target.setItem(JS.getp(yourItem, "id"))
			else:
				target.item = JS.getp(yourItem, "id")
		if myItem:
			if not (JS.getp(battle.dex.items.get_(JS.getp(myItem, "id")), "exists")):
				source.setItem(JS.getp(myItem, "id"))
			else:
				source.item = JS.getp(myItem, "id")
		return false
	if ((((myItem) and (not (JS.truthy(battle.singleEvent("TakeItem", myItem, source.itemState, target, source, move, myItem)))))) or (((yourItem) and (not (JS.truthy(battle.singleEvent("TakeItem", yourItem, target.itemState, source, target, move, yourItem))))))):
		if yourItem:
			if not (JS.getp(battle.dex.items.get_(JS.getp(yourItem, "id")), "exists")):
				target.setItem(JS.getp(yourItem, "id"))
			else:
				target.item = JS.getp(yourItem, "id")
		if myItem:
			if not (JS.getp(battle.dex.items.get_(JS.getp(myItem, "id")), "exists")):
				source.setItem(JS.getp(myItem, "id"))
			else:
				source.item = JS.getp(myItem, "id")
		return false
	battle.add("-activate", source, "move: Trick", ("[of] " + JS.string(target)))
	if myItem:
		target.setItem(myItem)
		battle.add("-item", target, myItem, "[from] move: Switcheroo")
	else:
		battle.add("-enditem", target, yourItem, "[silent]", "[from] move: Switcheroo")
	if yourItem:
		source.setItem(yourItem)
		battle.add("-item", source, yourItem, "[from] move: Switcheroo")
	else:
		battle.add("-enditem", source, myItem, "[silent]", "[from] move: Switcheroo")

static func _thief_onAfterHit_14(battle, target = null, source = null, move = null):
	if ((JS.truthy(source.item)) or (JS.truthy(JS.getp(source.volatiles, "gem")))):
		return null
	var yourItem = target.takeItem(source)
	if not (yourItem):
		return null
	if ((not (JS.truthy(battle.singleEvent("TakeItem", yourItem, target.itemState, source, target, move, yourItem)))) or (not (source.setItem(yourItem)))):
		if not (JS.getp(battle.dex.items.get_(JS.getp(yourItem, "id")), "exists")):
			target.setItem(JS.getp(yourItem, "id"))
			return null
		target.item = JS.getp(yourItem, "id")
		return null
	battle.add("-enditem", target, yourItem, "[silent]", "[from] move: Thief", ("[of] " + JS.string(source)))
	battle.add("-item", source, yourItem, "[from] move: Thief", ("[of] " + JS.string(target)))

