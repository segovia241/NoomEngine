extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (metalpowder).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_def(battle, def = null, pokemon = null):
	if (((JS.getp(pokemon.species, "name") == "Ditto")) and (not (pokemon.transformed))):
		return battle.chainModify(2)

