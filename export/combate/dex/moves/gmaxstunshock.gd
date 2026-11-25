extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (gmaxstunshock).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func self__on_hit(battle, source = null):
	var _it1 = source.foes()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		var result = battle.random(2)
		if JS.seq(result, 0):
			pokemon.trySetStatus("par", source)
		else:
			pokemon.trySetStatus("psn", source)

