extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (triplekick).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null, move = null):
	return (10 * JS.getp(move, "hit"))

