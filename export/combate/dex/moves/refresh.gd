extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (refresh).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, pokemon = null):
	if JS.includes(["", "slp", "frz"], pokemon.status):
		return false
	pokemon.cureStatus()

