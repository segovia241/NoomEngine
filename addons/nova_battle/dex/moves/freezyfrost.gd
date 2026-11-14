extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (freezyfrost).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle):
	battle.add("-clearallboost")
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		pokemon.clearBoosts()

