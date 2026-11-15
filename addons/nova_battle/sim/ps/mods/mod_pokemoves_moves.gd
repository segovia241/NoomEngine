class_name PSModPokemovesMoves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/pokemoves/moves.ts.

static var Moves: Dictionary = {
	"conversion": {"inherit": true, "onHit": JSFunction.new(PSModPokemovesMoves._conversion_onHit_1, true)},
	"gastroacid": {"inherit": true, "condition": {"onStart": JSFunction.new(PSModPokemovesMoves._gastroacid_onStart_2, true)}},
}

static func _conversion_onHit_1(battle, target = null):
	var moveSlotID = JS.getp(JS.getp(target.moveSlots, 0), "id")
	var type = JS.getp(battle.dex.moves.get_(moveSlotID), "type")
	if JS.getp(battle.dex.species.get_(moveSlotID), "exists"):
		type = JS.getp(JS.getp(battle.dex.species.get_(moveSlotID), "types"), 0)
	if ((target.hasType(type)) or (not (target.setType(type)))):
		return false
	battle.add("-start", target, "typechange", type)

static func _gastroacid_onStart_2(battle, pokemon = null):
	battle.add("-endability", pokemon)
	battle.singleEvent("End", pokemon.getAbility(), pokemon.abilityState, pokemon, pokemon, "gastroacid")
	var _f1 = func(x = null):
		return x.begins_with("ability:")
	var keys = JS.filter(JS.keys(pokemon.volatiles), _f1)
	if JS.truthy(keys.size()):
		var _it2 = keys
		var _i3 = 0
		while _i3 < _it2.size():
			var abil = _it2[_i3]
			_i3 += 1
			pokemon.removeVolatile(abil)

