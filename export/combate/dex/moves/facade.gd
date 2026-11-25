extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (facade).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, pokemon = null):
	if ((JS.truthy(pokemon.status)) and ((not JS.seq(pokemon.status, "slp")))):
		return battle.chainModify(2)

