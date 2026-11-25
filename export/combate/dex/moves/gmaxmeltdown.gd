extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (gmaxmeltdown).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func self__on_hit(battle, source = null, target = null, effect = null):
	var _it1 = source.foes()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if not (JS.truthy(JS.getp(pokemon.volatiles, "dynamax"))):
			pokemon.addVolatile("torment", source, effect)

