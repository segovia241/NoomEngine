extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (sparklingaria).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_move(battle, source = null, target = null, move = null):
	if ((((source.fainted) or (not (JS.truthy(JS.getp(move, "hitTargets")))))) or (JS.getp(move, "hasSheerForce"))):
		var _it1 = battle.getAllActive()
		var _i2 = 0
		while _i2 < _it1.size():
			var pokemon = _it1[_i2]
			_i2 += 1
			JS.del(pokemon.volatiles, "sparklingaria")
		return null
	var numberTargets = JS.getp(move, "hitTargets").size()
	var _it3 = JS.getp(move, "hitTargets")
	var _i4 = 0
	while _i4 < _it3.size():
		var pokemon_2 = _it3[_i4]
		_i4 += 1
		if (((((((not JS.seq(pokemon_2, source))) and (pokemon_2.isActive))) and (((pokemon_2.removeVolatile("sparklingaria")) or ((numberTargets > 1)))))) and (JS.seq(pokemon_2.status, "brn"))):
			pokemon_2.cureStatus()

