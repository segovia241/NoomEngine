class_name PSModSharingiscaringScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/sharingiscaring/scripts.ts.

static var Scripts: Dictionary = {
	"gen": 9,
	"inherit": "gen9",
	"pokemon": {"isGrounded": JSFunction.new(PSModSharingiscaringScripts._pokemon_isGrounded_1, true), "hasItem": JSFunction.new(PSModSharingiscaringScripts._pokemon_hasItem_2, true), "useItem": JSFunction.new(PSModSharingiscaringScripts._pokemon_useItem_3, true), "eatItem": JSFunction.new(PSModSharingiscaringScripts._pokemon_eatItem_4, true), "setItem": JSFunction.new(PSModSharingiscaringScripts._pokemon_setItem_5, true)},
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

static func _pokemon_hasItem_2(this_, item = null):
	if (item is Array):
		var _f1 = func(i = null):
			return this_.hasItem(i)
		return JS.some(item, _f1)
	else:
		if (((not JS.seq(JS.call_fn(this_.battle.toID, this_.battle, [item]), this_.item))) and (not (JS.truthy(JS.getp(this_.volatiles, ("item:" + JS.string(JS.call_fn(this_.battle.toID, this_.battle, [item])))))))):
			return false
	return (not this_.ignoringItem())

static func _pokemon_useItem_3(this_, source = null, sourceEffect = null):
	var _f1 = func(v = null):
		return v.begins_with("item:")
	var hasAnyItem = ((not (not (JS.truthy(this_.item)))) or (JS.some(JS.keys(this_.volatiles), _f1)))
	if ((not (JS.truthy(sourceEffect))) and (JS.truthy(this_.battle.effect))):
		sourceEffect = this_.battle.effect
	if ((not (source)) and (JS.truthy((null if JS.nullish(this_.battle.event) else JS.getp(this_.battle.event, "target"))))):
		source = JS.getp(this_.battle.event, "target")
	var item = (sourceEffect if (null if JS.nullish(sourceEffect) else JS.call_method(JS.getp(sourceEffect, "id"), "startsWith", ["item:"])) else this_.getItem())
	if ((((not (JS.truthy(this_.hp))) and (not (JS.getp(item, "isGem"))))) or (not (this_.isActive))):
		return false
	if not (hasAnyItem):
		return false
	if JS.truthy(this_.battle.runEvent("UseItem", this_, JS.NULL, JS.NULL, item)):
		var _sw2 = (JS.call_method(JS.getp(item, "id"), "slice", [5]) if JS.call_method(JS.getp(item, "id"), "startsWith", ["item:"]) else JS.getp(item, "id"))
		if JS.seq(_sw2, "redcard"):
			this_.battle.add("-enditem", this_, JS.getp(item, "fullname"), ("[of] " + JS.string(source)))
		else:
			if JS.getp(item, "isGem"):
				this_.battle.add("-enditem", this_, JS.getp(item, "fullname"), "[from] gem")
			else:
				this_.battle.add("-enditem", this_, JS.getp(item, "fullname"))
		if JS.truthy(JS.getp(item, "boosts")):
			this_.battle.boost(JS.getp(item, "boosts"), this_, source, item)
		this_.battle.singleEvent("Use", item, this_.itemState, this_, source, sourceEffect)
		if JS.call_method(JS.getp(item, "id"), "startsWith", ["item:"]):
			JS.del(this_.volatiles, JS.getp(item, "id"))
			JS.call_method(JS.getp(this_.m, "sharedItemsUsed"), "push", [JS.call_method(JS.getp(item, "id"), "slice", [5])])
		else:
			this_.lastItem = this_.item
			this_.item = ""
			this_.battle.clearEffectState(this_.itemState)
		this_.usedItemThisTurn = true
		this_.battle.runEvent("AfterUseItem", this_, JS.NULL, JS.NULL, item)
		return true
	return false

static func _pokemon_eatItem_4(this_, force = null, source = null, sourceEffect = null):
	var _f1 = func(v = null):
		return v.begins_with("item:")
	var hasAnyItem = ((not (not (JS.truthy(this_.item)))) or (JS.some(JS.keys(this_.volatiles), _f1)))
	if ((not (JS.truthy(sourceEffect))) and (JS.truthy(this_.battle.effect))):
		sourceEffect = this_.battle.effect
	if ((not (source)) and (JS.truthy((null if JS.nullish(this_.battle.event) else JS.getp(this_.battle.event, "target"))))):
		source = JS.getp(this_.battle.event, "target")
	var item = (sourceEffect if (null if JS.nullish(sourceEffect) else JS.call_method(JS.getp(sourceEffect, "id"), "startsWith", ["item:"])) else this_.getItem())
	if not (hasAnyItem):
		return false
	if ((((((not (JS.truthy(this_.hp))) and ((not JS.seq(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(item, "name")]), "jabocaberry"))))) and ((not JS.seq(JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(item, "name")]), "rowapberry"))))) or (not (this_.isActive))):
		return false
	if ((JS.truthy(this_.battle.runEvent("UseItem", this_, JS.NULL, JS.NULL, item))) and (((force) or (JS.truthy(this_.battle.runEvent("TryEatItem", this_, JS.NULL, JS.NULL, item)))))):
		this_.battle.add("-enditem", this_, JS.getp(item, "fullname"), "[eat]")
		this_.battle.singleEvent("Eat", item, this_.itemState, this_, source, sourceEffect)
		this_.battle.runEvent("EatItem", this_, JS.NULL, JS.NULL, item)
		if PSPokemonMod.RESTORATIVE_BERRIES.has((JS.call_method(JS.getp(item, "id"), "slice", [5]) if JS.call_method(JS.getp(item, "id"), "startsWith", ["item:"]) else JS.getp(item, "id"))):
			var _sw2 = this_.pendingStaleness
			if JS.seq(_sw2, "internal"):
				if (not JS.seq(this_.staleness, "external")):
					this_.staleness = "internal"
			elif JS.seq(_sw2, "external"):
				this_.staleness = "external"
			this_.pendingStaleness = null
		if JS.call_method(JS.getp(item, "id"), "startsWith", ["item:"]):
			JS.del(this_.volatiles, JS.getp(item, "id"))
			JS.call_method(JS.getp(this_.m, "sharedItemsUsed"), "push", [JS.call_method(JS.getp(item, "id"), "slice", [5])])
		else:
			this_.lastItem = this_.item
			this_.item = ""
			this_.battle.clearEffectState(this_.itemState)
		this_.usedItemThisTurn = true
		this_.ateBerry = true
		this_.battle.runEvent("AfterUseItem", this_, JS.NULL, JS.NULL, item)
		return true
	return false

static func _pokemon_setItem_5(this_, item = null, source = null, effect = null):
	item = [item]
	if ((not (JS.truthy(this_.hp))) or (not (this_.isActive))):
		return false
	if this_.itemKnockedOff:
		return false
	if (JS.type_of(item[0]) == "string"):
		item[0] = this_.battle.dex.items.get_(item[0])
	var effectid = (JS.getp(this_.battle.effect, "id") if JS.truthy(this_.battle.effect) else "")
	if PSPokemonMod.RESTORATIVE_BERRIES.has("leppaberry"):
		var inflicted = JS.includes(["trick", "switcheroo"], effectid)
		var _t1 = (source if (inflicted) else inflicted)
		var external = ((not source.isAlly(this_)) if (_t1) else _t1)
		this_.pendingStaleness = ("external" if external else "internal")
	else:
		this_.pendingStaleness = null
	var oldItem = this_.getItem()
	var oldItemState = this_.itemState
	this_.item = JS.getp(item[0], "id")
	this_.itemState = this_.battle.initEffectState({"id": JS.getp(item[0], "id"), "target": this_})
	if JS.getp(oldItem, "exists"):
		this_.battle.singleEvent("End", oldItem, oldItemState, this_)
	if JS.truthy(JS.getp(item[0], "id")):
		this_.battle.singleEvent("Start", item[0], this_.itemState, this_, source, effect)
		var _it2 = this_.side.pokemon
		var _i3 = 0
		while _i3 < _it2.size():
			var ally = _it2[_i3]
			_i3 += 1
			if not (JS.truthy(JS.getp(ally.m, "sharedItemsUsed"))):
				continue
			var _f4 = func(i = null):
				return (not JS.seq(i, JS.getp(item[0], "id")))
			JS.setp(ally.m, "sharedItemsUsed", JS.call_method(JS.getp(ally.m, "sharedItemsUsed"), "filter", [_f4]))
	return true

