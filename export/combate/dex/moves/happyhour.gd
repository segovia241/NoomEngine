extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (happyhour).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, source = null):
	battle.add("-activate", target, "move: Happy Hour")

