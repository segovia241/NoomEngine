extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (teleport).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null):
	return (not not (JS.truthy(battle.canSwitch(source.side))))

