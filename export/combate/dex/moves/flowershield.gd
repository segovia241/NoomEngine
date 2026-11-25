extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (flowershield).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit_field(battle, t = null, source = null, move = null):
	var targets = []
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if ((pokemon.hasType("Grass")) and (((not (JS.truthy(JS.getp(pokemon.volatiles, "maxguard")))) or (JS.truthy(battle.runEvent("TryHit", pokemon, source, move)))))):
			targets.append(pokemon)
	var success = false
	var _it3 = targets
	var _i4 = 0
	while _i4 < _it3.size():
		var target = _it3[_i4]
		_i4 += 1
		var _t5 = battle.boost({"def": 1}, target, source, move)
		success = (_t5 if JS.truthy(_t5) else success)
	return success

