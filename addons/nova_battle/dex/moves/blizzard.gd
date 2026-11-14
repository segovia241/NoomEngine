extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (blizzard).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_move(battle, move = null):
	if battle.field.isWeather(["hail", "snowscape"]):
		JS.setp(move, "accuracy", true)

