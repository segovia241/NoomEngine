extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (quickpowder).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_spe(battle, spe = null, pokemon = null):
	if (((JS.getp(pokemon.species, "name") == "Ditto")) and (not (pokemon.transformed))):
		return battle.chainModify(2)

