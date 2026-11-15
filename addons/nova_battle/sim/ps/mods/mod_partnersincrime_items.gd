class_name PSModPartnersincrimeItems
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/partnersincrime/items.ts.

static var Items: Dictionary = {
	"leppaberry": {"inherit": true, "onEat": JSFunction.new(PSModPartnersincrimeItems._leppaberry_onEat_1, true)},
}

static func _leppaberry_onEat_1(battle, pokemon = null):
	var _f1 = func(move = null):
		return JS.seq(JS.getp(move, "pp"), 0)
	var _t2 = JS.find(pokemon.moveSlots, _f1)
	var _f3 = func(move_2 = null):
		return (JS.to_num(JS.getp(move_2, "pp")) < JS.to_num(JS.getp(move_2, "maxpp")))
	var moveSlot = (_t2 if JS.truthy(_t2) else JS.find(pokemon.moveSlots, _f3))
	if not (JS.truthy(moveSlot)):
		return null
	JS.setp(moveSlot, "pp", JS.getp(moveSlot, "pp") + 10)
	if (JS.to_num(JS.getp(moveSlot, "pp")) > JS.to_num(JS.getp(moveSlot, "maxpp"))):
		JS.setp(moveSlot, "pp", JS.getp(moveSlot, "maxpp"))
	if ((not (JS.truthy(JS.call_method(JS.getp(pokemon.m, "curMoves"), "includes", [JS.getp(moveSlot, "id")])))) and (JS.truthy(JS.call_method(JS.getp(pokemon.m, "trackPP"), "get", [JS.getp(moveSlot, "id")])))):
		JS.call_method(JS.getp(pokemon.m, "trackPP"), "set", [JS.getp(moveSlot, "id"), (JS.getp(moveSlot, "maxpp") - JS.getp(moveSlot, "pp"))])
	battle.add("-activate", pokemon, "item: Leppa Berry", JS.getp(moveSlot, "move"), "[consumed]")

