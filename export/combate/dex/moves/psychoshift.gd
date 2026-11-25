extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (psychoshift).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, source = null, move = null):
	if not (JS.truthy(source.status)):
		return false
	JS.setp(move, "status", source.status)

func self__on_hit(battle, pokemon = null):
	pokemon.cureStatus()

