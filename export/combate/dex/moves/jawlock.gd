extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (jawlock).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null, move = null):
	source.addVolatile("trapped", target, move, "trapper")
	target.addVolatile("trapped", source, move, "trapper")

