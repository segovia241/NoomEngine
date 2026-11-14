extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (transform).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, pokemon = null):
	return pokemon.transformInto(target)

