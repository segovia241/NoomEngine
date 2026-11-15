extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (terastarstorm).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_type(battle, move = null, pokemon = null):
	if (JS.getp(pokemon.species, "name") == "Terapagos-Stellar"):
		JS.setp(move, "type", "Stellar")
		if ((pokemon.terastallized) and ((pokemon.getStat("atk", false, true) > pokemon.getStat("spa", false, true)))):
			JS.setp(move, "category", "Physical")

func on_modify_move(battle, move = null, pokemon = null):
	if (JS.getp(pokemon.species, "name") == "Terapagos-Stellar"):
		JS.setp(move, "target", "allAdjacentFoes")

