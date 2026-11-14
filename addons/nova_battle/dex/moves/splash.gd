extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (splash).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null, target = null, move = null):
	if battle.field.getPseudoWeather("Gravity"):
		battle.add("cant", source, "move: Gravity", move)
		return JS.NULL

func on_try_hit(battle, target = null, source = null):
	battle.add("-nothing")

