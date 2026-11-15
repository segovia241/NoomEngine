class_name PSModPokebilitiesMoves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/pokebilities/moves.ts.

static var Moves: Dictionary = {
	"gastroacid": {"inherit": true, "condition": {"onStart": JSFunction.new(PSModPokebilitiesMoves._gastroacid_onStart_1, true)}},
}

static func _gastroacid_onStart_1(battle, pokemon = null):
	battle.add("-endability", pokemon)
	battle.singleEvent("End", pokemon.getAbility(), pokemon.abilityState, pokemon, pokemon, "gastroacid")
	if JS.truthy(JS.getp(pokemon.m, "innates")):
		var _it1 = JS.iter(JS.getp(pokemon.m, "innates"))
		var _i2 = 0
		while _i2 < _it1.size():
			var innate = _it1[_i2]
			_i2 += 1
			pokemon.removeVolatile(("ability" + JS.string(innate)))

