extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (firstimpression).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null):
	if (JS.to_num(source.activeMoveActions) > 1):
		battle.hint("First Impression only works on your first turn out.")
		return false

