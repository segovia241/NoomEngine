class_name PSModSharedpowerMoves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/sharedpower/moves.ts.

static var Moves: Dictionary = {
	"gastroacid": {"inherit": true, "condition": {"onStart": JSFunction.new(PSModSharedpowerMoves._gastroacid_onStart_1, true)}},
}

static func _gastroacid_onStart_1(battle, pokemon = null):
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

