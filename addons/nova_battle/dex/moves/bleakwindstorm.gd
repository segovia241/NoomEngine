extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (bleakwindstorm).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_move(battle, move = null, pokemon = null, target = null):
	if ((target) and (JS.includes(["raindance", "primordialsea"], target.effectiveWeather()))):
		JS.setp(move, "accuracy", true)

