extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (growth).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_move(battle, move = null, pokemon = null):
	if JS.includes(["sunnyday", "desolateland"], pokemon.effectiveWeather()):
		JS.setp(move, "boosts", {"atk": 2, "spa": 2})

