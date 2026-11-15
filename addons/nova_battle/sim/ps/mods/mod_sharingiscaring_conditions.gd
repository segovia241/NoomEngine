class_name PSModSharingiscaringConditions
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/sharingiscaring/conditions.ts.

static var Conditions: Dictionary = {
	"choicelock": {"inherit": true, "onBeforeMove": JSFunction.new(PSModSharingiscaringConditions._choicelock_onBeforeMove_1, true), "onDisableMove": JSFunction.new(PSModSharingiscaringConditions._choicelock_onDisableMove_2, true)},
}

static func _choicelock_onBeforeMove_1(battle, pokemon = null, target = null, move = null):
	var _t1 = JS.getp(pokemon.getItem(), "isChoice")
	var _f3 = func(v = null):
		var _t2 = v.begins_with("item:")
		return ((JS.getp(battle.dex.items.get_(JS.getp(JS.split(v, ":"), 1)), "isChoice") if (_t2) else _t2))
	var choiceItem = (_t1 if (_t1) else JS.some(JS.keys(pokemon.volatiles), _f3))
	if not (choiceItem):
		pokemon.removeVolatile("choicelock")
		return null
	if ((((((not (pokemon.ignoringItem())) and (not (JS.truthy(JS.getp(pokemon.volatiles, "dynamax")))))) and ((not JS.seq(JS.getp(move, "id"), JS.getp(battle.effectState, "move")))))) and ((not JS.seq(JS.getp(move, "id"), "struggle")))):
		battle.addMove("move", pokemon, JS.getp(move, "name"))
		battle.attrLastMove("[still]")
		battle.debug("Disabled by Choice item lock")
		battle.add("-fail", pokemon)
		return false

static func _choicelock_onDisableMove_2(battle, pokemon = null):
	var _t1 = JS.getp(pokemon.getItem(), "isChoice")
	var _f3 = func(v = null):
		var _t2 = v.begins_with("item:")
		return ((JS.getp(battle.dex.items.get_(JS.getp(JS.split(v, ":"), 1)), "isChoice") if (_t2) else _t2))
	var choiceItem = (_t1 if (_t1) else JS.some(JS.keys(pokemon.volatiles), _f3))
	if ((not (choiceItem)) or (not (pokemon.hasMove(JS.getp(battle.effectState, "move"))))):
		pokemon.removeVolatile("choicelock")
		return null
	if ((pokemon.ignoringItem()) or (JS.truthy(JS.getp(pokemon.volatiles, "dynamax")))):
		return null
	var _it4 = pokemon.moveSlots
	var _i5 = 0
	while _i5 < _it4.size():
		var moveSlot = _it4[_i5]
		_i5 += 1
		if (not JS.seq(JS.getp(moveSlot, "id"), JS.getp(battle.effectState, "move"))):
			pokemon.disableMove(JS.getp(moveSlot, "id"), false, JS.getp(battle.effectState, "sourceEffect"))

