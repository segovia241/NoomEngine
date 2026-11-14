extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (captivate).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_immunity(battle, pokemon = null, source = null):
	return (((((pokemon.gender == "M")) and ((source.gender == "F")))) or ((((pokemon.gender == "F")) and ((source.gender == "M")))))

