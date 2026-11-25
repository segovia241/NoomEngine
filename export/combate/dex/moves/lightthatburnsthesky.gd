extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (lightthatburnsthesky).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_move(battle, move = null, pokemon = null):
	if (pokemon.getStat("atk", false, true) > pokemon.getStat("spa", false, true)):
		JS.setp(move, "category", "Physical")

