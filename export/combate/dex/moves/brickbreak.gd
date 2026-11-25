extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (brickbreak).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, pokemon = null):
	pokemon.side.removeSideCondition("reflect")
	pokemon.side.removeSideCondition("lightscreen")
	pokemon.side.removeSideCondition("auroraveil")

