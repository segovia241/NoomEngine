extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (spiderweb).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null, move = null):
	return target.addVolatile("trapped", source, move, "trapper")

