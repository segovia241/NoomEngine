extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (struggle).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_move(battle, move = null, pokemon = null, target = null):
	JS.setp(move, "type", "???")
	battle.add("-activate", pokemon, "move: Struggle")

