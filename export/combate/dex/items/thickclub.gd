extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (thickclub).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_atk(battle, atk = null, pokemon = null):
	if (((JS.getp(pokemon.baseSpecies, "baseSpecies") == "Cubone")) or ((JS.getp(pokemon.baseSpecies, "baseSpecies") == "Marowak"))):
		return battle.chainModify(2)

