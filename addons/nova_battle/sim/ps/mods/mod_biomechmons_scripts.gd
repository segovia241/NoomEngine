class_name PSModBiomechmonsScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/biomechmons/scripts.ts.

static var Scripts: Dictionary = {
	"pokemon": {"isGrounded": JSFunction.new(PSModBiomechmonsScripts._pokemon_isGrounded_1, true), "getAbility": JSFunction.new(PSModBiomechmonsScripts._pokemon_getAbility_2, true), "hasAbility": JSFunction.new(PSModBiomechmonsScripts._pokemon_hasAbility_3, true), "ignoringAbility": JSFunction.new(PSModBiomechmonsScripts._pokemon_ignoringAbility_4, true), "setAbility": JSFunction.new(PSModBiomechmonsScripts._pokemon_setAbility_5, true), "getItem": JSFunction.new(PSModBiomechmonsScripts._pokemon_getItem_6, true), "hasItem": JSFunction.new(PSModBiomechmonsScripts._pokemon_hasItem_7, true), "takeItem": JSFunction.new(PSModBiomechmonsScripts._pokemon_takeItem_8, true), "setItem": JSFunction.new(PSModBiomechmonsScripts._pokemon_setItem_9, true), "eatItem": JSFunction.new(PSModBiomechmonsScripts._pokemon_eatItem_10, true), "useItem": JSFunction.new(PSModBiomechmonsScripts._pokemon_useItem_11, true), "transformInto": JSFunction.new(PSModBiomechmonsScripts._pokemon_transformInto_12, true)},
	"field": {"suppressingWeather": JSFunction.new(PSModBiomechmonsScripts._field_suppressingWeather_13, true)},
}

static func _pokemon_isGrounded_1(this_, negateImmunity = null):
	if JS.has_key(this_.battle.field.pseudoWeather, "gravity"):
		return true
	if ((JS.has_key(this_.volatiles, "ingrain")) and ((JS.to_num(this_.battle.gen) >= 4))):
		return true
	if JS.has_key(this_.volatiles, "smackdown"):
		return true
	var item = (("" if this_.ignoringItem() else this_.item))
	if ((JS.seq(item, "ironball")) or (((JS.truthy(JS.getp(this_.volatiles, "item:ironball"))) and (not (this_.ignoringItem()))))):
		return true
	if ((((not (negateImmunity)) and (this_.hasType("Flying")))) and (not (((this_.hasType("???")) and (JS.has_key(this_.volatiles, "roost")))))):
		return false
	if ((this_.hasAbility(["levitate", "eelevate"])) and (not (this_.battle.suppressingAbility(this_)))):
		return JS.NULL
	if JS.has_key(this_.volatiles, "magnetrise"):
		return false
	if JS.has_key(this_.volatiles, "telekinesis"):
		return false
	if ((JS.seq(item, "airballoon")) or (((JS.truthy(JS.getp(this_.volatiles, "item:airballoon"))) and (not (this_.ignoringItem()))))):
		return false
	return true

static func _pokemon_getAbility_2(this_):
	var ability = this_.battle.dex.abilities.getByID(this_.ability)
	if JS.getp(ability, "exists"):
		return ability
	var abil = [this_.battle.dex.items.getByID(this_.ability)]
	if not (JS.getp(abil[0], "exists")):
		abil[0] = this_.battle.dex.moves.getByID(this_.ability)
	var _t2 = (JS.getp(abil[0], "name") if (JS.getp(abil[0], "name")) else this_.ability)
	var _t3 = {}
	var _f1 = func():
		return (JS.getp(abil[0], "name") if (JS.getp(abil[0], "name")) else JS.getp(this_, "id"))
	return {"id": this_.ability, "name": _t2, "flags": _t3, "effectType": "Ability", "toString": _f1}

static func _pokemon_hasAbility_3(this_, ability = null):
	if this_.ignoringAbility():
		return false
	if (ability is Array):
		var _f1 = func(abil = null):
			return this_.hasAbility(abil)
		return JS.some(ability, _f1)
	var abilityid = JS.call_fn(this_.battle.toID, this_.battle, [ability])
	return ((JS.seq(this_.ability, abilityid)) or (not (not (JS.truthy(JS.getp(this_.volatiles, ("ability:" + JS.string(abilityid))))))))

static func _pokemon_ignoringAbility_4(this_):
	var neutralizinggas = false
	var _it1 = this_.battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		var _f3 = func(abils = null):
			return JS.seq(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(abils, "thing")]), "neutralizinggas")
		if ((((((JS.seq(pokemon.ability, ("neutralizinggas"))) or (JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "abilities")), "some", [_f3])))) and (not (JS.truthy(JS.getp(pokemon.volatiles, "gastroacid")))))) and (not (JS.truthy(JS.getp(pokemon.abilityState, "ending"))))):
			neutralizinggas = true
			break
	var _f4 = func(abils_2 = null):
		return JS.seq(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(abils_2, "thing")]), "neutralizinggas")
	return (not not ((((((JS.to_num(this_.battle.gen) >= 5)) and (not (this_.isActive)))) or (((((JS.truthy(JS.getp(this_.volatiles, "gastroacid"))) or (((neutralizinggas) and ((((not JS.seq(this_.ability, ("neutralizinggas")))) or (JS.call_method((JS.getp(JS.getp(this_.m, "scrambled"), "abilities")), "some", [_f4])))))))) and (not (JS.truthy(JS.getp(JS.getp(this_.getAbility(), "flags"), "cantsuppress")))))))))

static func _pokemon_setAbility_5(this_, ability = null, source = null, sourceEffect = null, isFromFormeChange = null, isTransform = null):
	if isFromFormeChange == null:
		isFromFormeChange = false
	if isTransform == null:
		isTransform = false
	var _f1 = func(e = null):
		return JS.getp(e, "thing")
	var _t5 = JS.iter(JS.call_method((JS.getp(JS.getp(this_.m, "scrambled"), "abilities")), "map", [_f1]))
	var _f2 = func(e_2 = null):
		return JS.getp(e_2, "thing")
	var _t6 = JS.iter(JS.call_method((JS.getp(JS.getp(this_.m, "scrambled"), "items")), "map", [_f2]))
	var _f3 = func(e_3 = null):
		return JS.getp(e_3, "thing")
	var _t7 = JS.iter(JS.call_method((JS.getp(JS.getp(this_.m, "scrambled"), "moves")), "map", [_f3]))
	var _f4 = func(e_4 = null):
		return JS.getp(e_4, "move")
	var allThings = JSSet.new(JS.map(([] + _t5 + _t6 + _t7 + [this_.ability] + JS.iter(JS.map(this_.moveSlots, _f4)) + [this_.item]), this_.battle.toID))
	var isBMMAbil = false
	var isOldBMMAbil = false
	if not (JS.truthy(this_.hp)):
		return false
	if (JS.type_of(ability) == "string"):
		if JS.getp(this_.battle.dex.abilities.get_(ability), "exists"):
			ability = this_.battle.dex.abilities.get_(ability)
		else:
			var abilString = ability
			var abil = [this_.battle.dex.items.get_(abilString)]
			if not (JS.getp(abil[0], "exists")):
				abil[0] = this_.battle.dex.moves.get_(abilString)
			var _t9 = (JS.getp(abil[0], "id") if JS.truthy(JS.getp(abil[0], "id")) else abilString)
			var _t10 = (JS.getp(abil[0], "name") if (JS.getp(abil[0], "name")) else abilString)
			var _t11 = {}
			var _f8 = func():
				return (JS.getp(abil[0], "name") if (JS.getp(abil[0], "name")) else abilString)
			ability = {"id": _t9, "name": _t10, "flags": _t11, "effectType": "Ability", "toString": _f8}
	if ((JS.truthy(JS.getp(ability, "name").length())) and (not (JS.getp(this_.battle.dex.abilities.get_(ability), "exists")))):
		isBMMAbil = true
	if ((not (JS.truthy(sourceEffect))) and (JS.truthy(this_.battle.effect))):
		sourceEffect = this_.battle.effect
	var oldAbility = null
	if JS.getp(this_.battle.dex.abilities.get_(this_.ability), "exists"):
		oldAbility = this_.battle.dex.abilities.get_(this_.ability)
	else:
		var abil_2 = [this_.battle.dex.items.getByID(this_.ability)]
		if not (JS.getp(abil_2[0], "exists")):
			abil_2[0] = this_.battle.dex.moves.getByID(this_.ability)
		else:
			if not (JS.truthy(this_.battle.runEvent("TakeItem", this_, source, JS.NULL, abil_2[0]))):
				return false
		var _t13 = (JS.getp(abil_2[0], "name") if (JS.getp(abil_2[0], "name")) else this_.ability)
		var _t14 = {}
		var _f12 = func():
			return (JS.getp(abil_2[0], "name") if (JS.getp(abil_2[0], "name")) else JS.getp(this_, "id"))
		oldAbility = {"id": this_.ability, "name": _t13, "flags": _t14, "effectType": "Ability", "toString": _f12}
		isOldBMMAbil = true
	if allThings.has(JS.getp(ability, "id")):
		return false
	if not (isFromFormeChange):
		if ((JS.truthy(JS.getp(JS.getp(ability, "flags"), "cantsuppress"))) or (JS.truthy(JS.getp(JS.getp(this_.getAbility(), "flags"), "cantsuppress")))):
			return false
	if ((not (isFromFormeChange)) and (not (isTransform))):
		var setAbilityEvent = this_.battle.runEvent("SetAbility", this_, source, sourceEffect, ability)
		if not (setAbilityEvent):
			return setAbilityEvent
	this_.battle.singleEvent("End", oldAbility, this_.abilityState, this_, source)
	if isOldBMMAbil:
		var _f15 = func(e_5 = null):
			return (JS.getp(e_5, "inSlot") == "Ability")
		var isItem = JS.call_method((JS.getp(JS.getp(this_.m, "scrambled"), "items")), "findIndex", [_f15])
		if (isItem >= 0):
			this_.removeVolatile(("item:" + JS.string(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(JS.getp(JS.getp(JS.getp(this_.m, "scrambled"), "items"), isItem), "thing")]))))
			JS.call_method(JS.getp(JS.getp(this_.m, "scrambled"), "items"), "splice", [isItem, 1])
		else:
			var _f16 = func(e_7 = null):
				return (JS.getp(e_7, "inSlot") == "Ability")
			if (JS.call_method((JS.getp(JS.getp(this_.m, "scrambled"), "moves")), "findIndex", [_f16]) >= 0):
				var _f17 = func(e_8 = null):
					return (JS.getp(e_8, "inSlot") == "Ability")
				var isMove = JS.call_method((JS.getp(JS.getp(this_.m, "scrambled"), "moves")), "findIndex", [_f17])
				if not (isTransform):
					var _f18 = func(m = null):
						return JS.seq(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(JS.getp(JS.getp(JS.getp(this_.m, "scrambled"), "moves"), isMove), "thing")]), JS.getp(m, "id"))
					var indexOfMove = JS.find_index(this_.baseMoveSlots, _f18)
					if (indexOfMove >= 0):
						JS.splice(this_.baseMoveSlots, indexOfMove, 1, [])
					if (not JS.seq(JS.getp(oldAbility, "id"), "mimic")):
						var _f19 = func(m_2 = null):
							return JS.seq(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(JS.getp(JS.getp(JS.getp(this_.m, "scrambled"), "moves"), isMove), "thing")]), JS.getp(m_2, "id"))
						indexOfMove = JS.find_index(this_.moveSlots, _f19)
					if (indexOfMove >= 0):
						JS.splice(this_.moveSlots, indexOfMove, 1, [])
				JS.call_method(JS.getp(JS.getp(this_.m, "scrambled"), "moves"), "splice", [isMove, 1])
	this_.ability = JS.getp(ability, "id")
	if ((not (isTransform)) and (not (this_.transformed))):
		this_.baseAbility = JS.getp(ability, "id")
	this_.abilityState = this_.battle.initEffectState({"id": JS.getp(ability, "id"), "target": this_})
	if ((((JS.truthy(sourceEffect)) and (not (isFromFormeChange)))) and (not (isTransform))):
		if source:
			this_.battle.add("-ability", this_, JS.getp(ability, "name"), JS.getp(oldAbility, "name"), ("[from] " + JS.getp(sourceEffect, "fullname")), ("[of] " + JS.string(source)))
		else:
			this_.battle.add("-ability", this_, JS.getp(ability, "name"), JS.getp(oldAbility, "name"), ("[from] " + JS.getp(sourceEffect, "fullname")))
	if ((((JS.truthy(JS.getp(ability, "id"))) and ((JS.to_num(this_.battle.gen) > 3)))) and (((((not (isTransform)) or ((not JS.seq(JS.getp(oldAbility, "id"), JS.getp(ability, "id")))))) or ((JS.to_num(this_.battle.gen) <= 4))))):
		this_.battle.singleEvent("Start", ability, this_.abilityState, this_, source)
	if isBMMAbil:
		if JS.getp(this_.battle.dex.items.get_(JS.getp(ability, "id")), "exists"):
			JS.call_method(JS.getp(JS.getp(this_.m, "scrambled"), "items"), "push", [{"thing": JS.getp(ability, "id"), "inSlot": "Ability"}])
			var effect = ("item:" + JS.string(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(ability, "id")])))
			this_.addVolatile(effect)
			JS.setp(JS.getp(this_.volatiles, effect), "inSlot", "Ability")
		else:
			JS.call_method(JS.getp(JS.getp(this_.m, "scrambled"), "moves"), "push", [{"thing": JS.getp(ability, "id"), "inSlot": "Ability"}])
			var move = this_.battle.dex.moves.get_(JS.getp(ability, "id"))
			var ppUps = (0 if JS.getp(move, "noPPBoosts") else 3)
			var basePP = this_.battle.calculatePP(move, ppUps)
			var newMove = {"move": JS.getp(move, "name"), "id": JS.getp(move, "id"), "pp": basePP, "maxpp": basePP, "target": JS.getp(move, "target"), "disabled": false, "used": false}
			if not (isTransform):
				this_.baseMoveSlots.append(newMove)
				this_.moveSlots.append(newMove)
				this_.ppUps.append(ppUps)
	return JS.getp(oldAbility, "id")

static func _pokemon_getItem_6(this_):
	var item = this_.battle.dex.items.getByID(this_.item)
	if JS.getp(item, "exists"):
		return item
	var bmmItem = [this_.battle.dex.abilities.getByID(this_.item)]
	if not (JS.getp(bmmItem[0], "exists")):
		bmmItem[0] = this_.battle.dex.moves.getByID(this_.item)
	var _t2 = (JS.getp(bmmItem[0], "name") if (JS.getp(bmmItem[0], "name")) else this_.name)
	var _f1 = func():
		return (JS.getp(bmmItem[0], "name") if (JS.getp(bmmItem[0], "name")) else JS.getp(this_, "id"))
	return {"id": this_.item, "name": _t2, "effectType": "Item", "toString": _f1}

static func _pokemon_hasItem_7(this_, item = null):
	if this_.ignoringItem():
		return false
	if (item is Array):
		var _f1 = func(i = null):
			return this_.hasItem(i)
		return JS.some(item, _f1)
	var itemId = JS.call_fn(this_.battle.toID, this_.battle, [item])
	return ((JS.seq(this_.item, itemId)) or (not (not (JS.truthy(JS.getp(this_.volatiles, ("item:" + JS.string(itemId))))))))

static func _pokemon_takeItem_8(this_, source = null):
	if not (JS.truthy(this_.item)):
		return false
	if not (source):
		source = this_
	if (JS.to_num(this_.battle.gen) <= 4):
		if source.itemKnockedOff:
			return false
		var _f1 = func(e = null):
			return JS.seq(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(e, "thing")]), "multitype")
		if ((JS.seq(JS.call_fn(this_.battle.toID, this_.battle, [this_.ability]), "multitype")) or ((JS.call_method((JS.getp(JS.getp(this_.m, "scrambled"), "abilities")), "findIndex", [_f1]) >= 0))):
			return false
		var _f2 = func(e_2 = null):
			return JS.seq(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(e_2, "thing")]), "multitype")
		if ((JS.seq(JS.call_fn(this_.battle.toID, this_.battle, [source.ability]), "multitype")) or ((JS.call_method((JS.getp(JS.getp(source.m, "scrambled"), "abilities")), "findIndex", [_f2]) >= 0))):
			return false
	var item = this_.getItem()
	if JS.truthy(this_.battle.runEvent("TakeItem", this_, source, JS.NULL, item)):
		this_.item = ""
		var _f3 = func(e_3 = null):
			return (JS.getp(e_3, "inSlot") == "Item")
		var wrongSlot = [JS.call_method((JS.getp(JS.getp(this_.m, "scrambled"), "abilities")), "findIndex", [_f3])]
		if (wrongSlot[0] >= 0):
			var dexAbil = this_.battle.dex.abilities.get_(JS.getp(JS.getp(JS.getp(JS.getp(this_.m, "scrambled"), "abilities"), wrongSlot[0]), "thing"))
			if JS.truthy(JS.getp(JS.getp(dexAbil, "flags"), "failskillswap")):
				return false
			this_.removeVolatile(("ability:" + JS.string(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(JS.getp(JS.getp(JS.getp(this_.m, "scrambled"), "abilities"), wrongSlot[0]), "thing")]))))
			JS.call_method(JS.getp(JS.getp(this_.m, "scrambled"), "abilities"), "splice", [wrongSlot[0], 1])
		else:
			var _f4 = func(e_5 = null):
				return (JS.getp(e_5, "inSlot") == "Item")
			if (JS.call_method((JS.getp(JS.getp(this_.m, "scrambled"), "moves")), "findIndex", [_f4]) >= 0):
				var _f5 = func(e_6 = null):
					return (JS.getp(e_6, "inSlot") == "Item")
				wrongSlot[0] = JS.call_method((JS.getp(JS.getp(this_.m, "scrambled"), "moves")), "findIndex", [_f5])
				var _f6 = func(m = null):
					return JS.seq(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(JS.getp(JS.getp(JS.getp(this_.m, "scrambled"), "moves"), wrongSlot[0]), "thing")]), JS.getp(m, "id"))
				var indexOfMove = JS.find_index(this_.baseMoveSlots, _f6)
				if (indexOfMove >= 0):
					JS.splice(this_.baseMoveSlots, indexOfMove, 1, [])
				if (not JS.seq(JS.getp(item, "id"), "mimic")):
					var _f7 = func(m_2 = null):
						return JS.seq(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(JS.getp(JS.getp(JS.getp(this_.m, "scrambled"), "moves"), wrongSlot[0]), "thing")]), JS.getp(m_2, "id"))
					indexOfMove = JS.find_index(this_.moveSlots, _f7)
				if (indexOfMove >= 0):
					JS.splice(this_.moveSlots, indexOfMove, 1, [])
				JS.call_method(JS.getp(JS.getp(this_.m, "scrambled"), "moves"), "splice", [wrongSlot[0], 1])
		var oldItemState = this_.itemState
		this_.battle.clearEffectState(this_.itemState)
		this_.pendingStaleness = null
		this_.battle.singleEvent("End", item, oldItemState, this_)
		this_.battle.runEvent("AfterTakeItem", this_, JS.NULL, JS.NULL, item)
		return item
	return false

static func _pokemon_setItem_9(this_, item = null, source = null, effect = null):
	var _f1 = func(e = null):
		return JS.getp(e, "thing")
	var _t5 = JS.iter(JS.call_method((JS.getp(JS.getp(this_.m, "scrambled"), "abilities")), "map", [_f1]))
	var _f2 = func(e_2 = null):
		return JS.getp(e_2, "thing")
	var _t6 = JS.iter(JS.call_method((JS.getp(JS.getp(this_.m, "scrambled"), "items")), "map", [_f2]))
	var _f3 = func(e_3 = null):
		return JS.getp(e_3, "thing")
	var _t7 = JS.iter(JS.call_method((JS.getp(JS.getp(this_.m, "scrambled"), "moves")), "map", [_f3]))
	var _f4 = func(e_4 = null):
		return JS.getp(e_4, "move")
	var allThings = JSSet.new(JS.map(([] + _t5 + _t6 + _t7 + [this_.ability] + JS.iter(JS.map(this_.moveSlots, _f4)) + [this_.item]), this_.battle.toID))
	var isBMMItem = false
	var isOldBMMItem = false
	if ((not (JS.truthy(this_.hp))) or (not (this_.isActive))):
		return false
	if (JS.type_of(item) == "string"):
		if ((not (JS.truthy(item.length()))) or (JS.getp(this_.battle.dex.items.get_(item), "exists"))):
			item = this_.battle.dex.items.get_(item)
		else:
			var itemString = item
			var newData = [this_.battle.dex.abilities.get_(itemString)]
			if not (JS.getp(newData[0], "exists")):
				newData[0] = this_.battle.dex.moves.get_(itemString)
			else:
				if JS.truthy(JS.getp(JS.getp((newData[0]), "flags"), "failskillswap")):
					return false
			var _t9 = (JS.getp(newData[0], "id") if JS.truthy(JS.getp(newData[0], "id")) else itemString)
			var _t10 = (JS.getp(newData[0], "name") if (JS.getp(newData[0], "name")) else itemString)
			var _f8 = func():
				return (JS.getp(newData[0], "name") if (JS.getp(newData[0], "name")) else itemString)
			item = {"id": _t9, "name": _t10, "effectType": "Item", "toString": _f8}
	if ((JS.truthy(JS.getp(item, "name").length())) and (not (JS.getp(this_.battle.dex.items.get_(item), "exists")))):
		isBMMItem = true
	if allThings.has(JS.getp(item, "id")):
		return false
	var effectid = (JS.getp(this_.battle.effect, "id") if JS.truthy(this_.battle.effect) else "")
	if PSPokemonMod.RESTORATIVE_BERRIES.has("leppaberry"):
		var inflicted = JS.includes(["trick", "switcheroo"], effectid)
		var _t11 = (source if (inflicted) else inflicted)
		var external = ((not source.isAlly(this_)) if (_t11) else _t11)
		this_.pendingStaleness = ("external" if external else "internal")
	else:
		this_.pendingStaleness = null
	var oldItem = this_.getItem()
	if not (JS.getp(this_.battle.dex.items.get_(oldItem), "exists")):
		isOldBMMItem = true
	var oldItemState = this_.itemState
	this_.item = JS.getp(item, "id")
	this_.itemState = this_.battle.initEffectState({"id": JS.getp(item, "id"), "target": this_})
	if JS.getp(oldItem, "exists"):
		this_.battle.singleEvent("End", oldItem, oldItemState, this_)
	if isOldBMMItem:
		var _f12 = func(e_5 = null):
			return (JS.getp(e_5, "inSlot") == "Item")
		var isAbil = JS.call_method((JS.getp(JS.getp(this_.m, "scrambled"), "abilities")), "findIndex", [_f12])
		if (isAbil >= 0):
			this_.removeVolatile(("ability:" + JS.string(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(JS.getp(JS.getp(JS.getp(this_.m, "scrambled"), "items"), isAbil), "thing")]))))
			JS.call_method(JS.getp(JS.getp(this_.m, "scrambled"), "abilities"), "splice", [isAbil, 1])
		else:
			var _f13 = func(e_7 = null):
				return (JS.getp(e_7, "inSlot") == "Item")
			if (JS.call_method((JS.getp(JS.getp(this_.m, "scrambled"), "moves")), "findIndex", [_f13]) >= 0):
				var _f14 = func(e_8 = null):
					return (JS.getp(e_8, "inSlot") == "Item")
				var isMove = JS.call_method((JS.getp(JS.getp(this_.m, "scrambled"), "moves")), "findIndex", [_f14])
				var _f15 = func(m = null):
					return JS.seq(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(JS.getp(JS.getp(JS.getp(this_.m, "scrambled"), "moves"), isMove), "thing")]), JS.getp(m, "id"))
				var indexOfMove = JS.find_index(this_.baseMoveSlots, _f15)
				if (indexOfMove >= 0):
					JS.splice(this_.baseMoveSlots, indexOfMove, 1, [])
				if (not JS.seq(JS.getp(oldItem, "id"), "mimic")):
					var _f16 = func(m_2 = null):
						return JS.seq(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(JS.getp(JS.getp(JS.getp(this_.m, "scrambled"), "moves"), isMove), "thing")]), JS.getp(m_2, "id"))
					indexOfMove = JS.find_index(this_.moveSlots, _f16)
				if (indexOfMove >= 0):
					JS.splice(this_.moveSlots, indexOfMove, 1, [])
				JS.call_method(JS.getp(JS.getp(this_.m, "scrambled"), "moves"), "splice", [isMove, 1])
	if JS.truthy(JS.getp(item, "id")):
		this_.battle.singleEvent("Start", item, this_.itemState, this_, source, effect)
	if isBMMItem:
		if JS.getp(this_.battle.dex.abilities.get_(JS.getp(item, "id")), "exists"):
			JS.call_method(JS.getp(JS.getp(this_.m, "scrambled"), "abilities"), "push", [{"thing": JS.getp(item, "id"), "inSlot": "Item"}])
			var abileffect = ("ability:" + JS.string(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(item, "id")])))
			this_.addVolatile(abileffect)
			JS.setp(JS.getp(this_.volatiles, abileffect), "inSlot", "Item")
		else:
			JS.call_method(JS.getp(JS.getp(this_.m, "scrambled"), "moves"), "push", [{"thing": JS.getp(item, "id"), "inSlot": "Item"}])
			var move = this_.battle.dex.moves.get_(JS.getp(item, "id"))
			var ppUps = (0 if JS.getp(move, "noPPBoosts") else 3)
			var basePP = this_.battle.calculatePP(move, ppUps)
			var newMove = {"move": JS.getp(move, "name"), "id": JS.getp(move, "id"), "pp": basePP, "maxpp": basePP, "target": JS.getp(move, "target"), "disabled": false, "used": false}
			this_.baseMoveSlots.append(newMove)
			this_.moveSlots.append(newMove)
			this_.ppUps.append(ppUps)
	return true

static func _pokemon_eatItem_10(this_, force = null, source = null, sourceEffect = null):
	var item = (sourceEffect if JS.seq((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")), "Item") else (this_.battle.effect if (JS.getp(this_.battle.effect, "effectType") == "Item") else this_.getItem()))
	if not (item):
		return false
	if ((((((not (JS.truthy(this_.hp))) and ((not JS.seq(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(item, "name")]), "jabocaberry"))))) and ((not JS.seq(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(item, "name")]), "rowapberry"))))) or (not (this_.isActive))):
		return false
	if ((not (JS.truthy(sourceEffect))) and (JS.truthy(this_.battle.effect))):
		sourceEffect = this_.battle.effect
	if ((not (source)) and (JS.truthy((null if JS.nullish(this_.battle.event) else JS.getp(this_.battle.event, "target"))))):
		source = JS.getp(this_.battle.event, "target")
	if ((JS.truthy(this_.battle.runEvent("UseItem", this_, JS.NULL, JS.NULL, this_.battle.dex.items.get_(JS.getp(item, "name"))))) and (((force) or (JS.truthy(this_.battle.runEvent("TryEatItem", this_, JS.NULL, JS.NULL, this_.battle.dex.items.get_(JS.getp(item, "name")))))))):
		this_.battle.add("-enditem", this_, this_.battle.dex.items.get_(JS.getp(item, "name")), "[eat]")
		this_.battle.singleEvent("Eat", this_.battle.dex.items.get_(JS.getp(item, "name")), this_.itemState, this_, source, sourceEffect)
		this_.battle.runEvent("EatItem", this_, source, sourceEffect, this_.battle.dex.items.get_(JS.getp(item, "name")))
		if PSPokemonMod.RESTORATIVE_BERRIES.has(JS.getp(item, "id")):
			var _sw1 = this_.pendingStaleness
			if JS.seq(_sw1, "internal"):
				if (not JS.seq(this_.staleness, "external")):
					this_.staleness = "internal"
			elif JS.seq(_sw1, "external"):
				this_.staleness = "external"
			this_.pendingStaleness = null
		var isBMM = (null if JS.nullish(JS.getp(this_.volatiles, JS.getp(item, "id"))) else JS.getp(JS.getp(this_.volatiles, JS.getp(item, "id")), "inSlot"))
		if JS.truthy(isBMM):
			var dexItem = this_.battle.dex.items.get_(JS.getp(item, "name"))
			this_.removeVolatile(JS.getp(item, "id"))
			var _f2 = func(e = null):
				return ((JS.seq(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(e, "thing")]), JS.getp(dexItem, "id"))) and (JS.seq(JS.getp(e, "inSlot"), isBMM)))
			var itemIndex = JS.call_method((JS.getp(JS.getp(this_.m, "scrambled"), "items")), "findIndex", [_f2])
			if (itemIndex >= 0):
				JS.call_method(JS.getp(JS.getp(this_.m, "scrambled"), "items"), "splice", [itemIndex, 1])
			if JS.seq(isBMM, "Ability"):
				this_.setAbility("No Ability")
		else:
			this_.lastItem = this_.item
			this_.item = ""
		this_.battle.clearEffectState(this_.itemState)
		this_.usedItemThisTurn = true
		this_.ateBerry = true
		this_.battle.runEvent("AfterUseItem", this_, JS.NULL, JS.NULL, this_.battle.dex.items.get_(JS.getp(item, "name")))
		return true
	return false

static func _pokemon_useItem_11(this_, source = null, sourceEffect = null):
	var item = (sourceEffect if JS.seq((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")), "Item") else (this_.battle.effect if (JS.getp(this_.battle.effect, "effectType") == "Item") else this_.getItem()))
	if ((((not (JS.truthy(this_.hp))) and (not (JS.getp(item, "isGem"))))) or (not (this_.isActive))):
		return false
	if not (item):
		return false
	if ((not (JS.truthy(sourceEffect))) and (JS.truthy(this_.battle.effect))):
		sourceEffect = this_.battle.effect
	if ((not (source)) and (JS.truthy((null if JS.nullish(this_.battle.event) else JS.getp(this_.battle.event, "target"))))):
		source = JS.getp(this_.battle.event, "target")
	if JS.truthy(this_.battle.runEvent("UseItem", this_, JS.NULL, JS.NULL, this_.battle.dex.items.get_(JS.getp(item, "name")))):
		var _sw1 = JS.getp(item, "id")
		if JS.seq(_sw1, "redcard"):
			this_.battle.add("-enditem", this_, this_.battle.dex.items.get_(JS.getp(item, "name")), ("[of] " + JS.string(source)))
		else:
			if JS.getp(item, "isGem"):
				this_.battle.add("-enditem", this_, this_.battle.dex.items.get_(JS.getp(item, "name")), "[from] gem")
			else:
				this_.battle.add("-enditem", this_, this_.battle.dex.items.get_(JS.getp(item, "name")))
		if JS.truthy(JS.getp(item, "boosts")):
			this_.battle.boost(JS.getp(item, "boosts"), this_, source, this_.battle.dex.items.get_(JS.getp(item, "name")))
		this_.battle.singleEvent("Use", this_.battle.dex.items.get_(JS.getp(item, "name")), this_.itemState, this_, source, sourceEffect)
		var isBMM = (null if JS.nullish(JS.getp(this_.volatiles, JS.getp(item, "id"))) else JS.getp(JS.getp(this_.volatiles, JS.getp(item, "id")), "inSlot"))
		if JS.truthy(isBMM):
			var dexItem = this_.battle.dex.items.get_(JS.getp(item, "name"))
			this_.removeVolatile(JS.getp(item, "id"))
			var _f2 = func(e = null):
				return ((JS.seq(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(e, "thing")]), JS.getp(dexItem, "id"))) and (JS.seq(JS.getp(e, "inSlot"), isBMM)))
			var itemIndex = JS.call_method((JS.getp(JS.getp(this_.m, "scrambled"), "items")), "findIndex", [_f2])
			if (itemIndex >= 0):
				JS.call_method(JS.getp(JS.getp(this_.m, "scrambled"), "items"), "splice", [itemIndex, 1])
			if JS.seq(isBMM, "Ability"):
				this_.setAbility("No Ability")
		else:
			this_.lastItem = this_.item
			this_.item = ""
		this_.battle.clearEffectState(this_.itemState)
		this_.usedItemThisTurn = true
		this_.battle.runEvent("AfterUseItem", this_, JS.NULL, JS.NULL, item)
		return true
	return false

static func _pokemon_transformInto_12(this_, pokemon = null, effect = null):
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
		this_.moveSlots.append({"move": moveName, "id": JS.getp(moveSlot, "id"), "pp": JS.min_(5, JS.getp(move, "pp")), "maxpp": (JS.min_(5, JS.getp(move, "pp")) if (JS.to_num(this_.battle.gen) >= 5) else JS.getp(moveSlot, "maxpp")), "target": JS.getp(moveSlot, "target"), "disabled": false, "used": false, "virtual": true})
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
	if ((JS.includes(["Ogerpon", "Terapagos"], JS.getp(this_.species, "baseSpecies"))) and (this_.canTerastallize)):
		this_.canTerastallize = false
	for _k10 in JS.keys(this_.volatiles):
		var volatile_3 = _k10
		if ((JS.truthy(JS.getp(JS.getp(this_.volatiles, volatile_3), "inSlot"))) and (JS.seq(JS.getp(JS.getp(this_.volatiles, volatile_3), "inSlot"), "Move"))):
			this_.removeVolatile(volatile_3)
	for _k11 in JS.keys(pokemon.volatiles):
		var volatile_4 = _k11
		if ((JS.truthy(JS.getp(JS.getp(pokemon.volatiles, volatile_4), "inSlot"))) and (JS.seq(JS.getp(JS.getp(pokemon.volatiles, volatile_4), "inSlot"), "Move"))):
			this_.addVolatile(volatile_4)
			JS.setp(JS.getp(this_.volatiles, volatile_4), "inSlot", "Move")
	return true

static func _field_suppressingWeather_13(this_):
	var _it1 = this_.battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		var _f3 = func(x = null):
			return x.begins_with("ability:")
		var innates = JS.filter(JS.keys(pokemon.volatiles), _f3)
		var _f4 = func(x_2 = null):
			return (JS.getp(this_.battle.dex.abilities.get_(JS.replace(x_2, "ability:", "")), "suppressWeather"))
		if ((((pokemon) and (not (pokemon.ignoringAbility())))) and (((JS.getp(pokemon.getAbility(), "suppressWeather")) or (JS.some(innates, _f4))))):
			return true
	return false

