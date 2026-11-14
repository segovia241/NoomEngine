extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (luckychant).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_side_start(battle, side = null):
	battle.add("-sidestart", side, "move: Lucky Chant")

func condition__on_side_end(battle, side = null):
	battle.add("-sideend", side, "move: Lucky Chant")

