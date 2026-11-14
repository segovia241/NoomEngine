extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (hiddenpower).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_type(battle, move = null, pokemon = null):
	JS.setp(move, "type", (pokemon.hpType if (pokemon.hpType) else "Dark"))

