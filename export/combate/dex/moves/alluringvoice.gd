extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (alluringvoice).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func secondary__on_hit(battle, target = null, source = null, move = null):
	if (null if JS.nullish(target) else target.statsRaisedThisTurn):
		target.addVolatile("confusion", source, move)

