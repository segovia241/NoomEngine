extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (ragefist).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null):
	return JS.min_(350, (50 + (50 * pokemon.timesAttacked)))

