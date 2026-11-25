extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (synchronoise).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_immunity(battle, target = null, source = null):
	var _f1 = func(type = null):
		return (not (type == "???"))
	return target.hasType(JS.filter(source.getTypes(), _f1))

