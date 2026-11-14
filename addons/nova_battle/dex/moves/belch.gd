extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (belch).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_disable_move(battle, pokemon = null):
	if not (pokemon.ateBerry):
		pokemon.disableMove("belch")

func on_try(battle, source = null):
	return source.ateBerry

