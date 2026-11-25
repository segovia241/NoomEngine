extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (spiritshackle).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func secondary__on_hit(battle, target = null, source = null, move = null):
	if source.isActive:
		target.addVolatile("trapped", source, move, "trapper")

