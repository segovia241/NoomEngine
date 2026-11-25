extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (gmaxfinale).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func self__on_hit(battle, target = null, source = null, move = null):
	var _it1 = source.alliesAndSelf()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		battle.heal(JS.div(pokemon.maxhp, 6), pokemon, source, move)

