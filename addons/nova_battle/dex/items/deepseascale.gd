extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (deepseascale).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_sp_d(battle, spd = null, pokemon = null):
	if (JS.getp(pokemon.baseSpecies, "name") == "Clamperl"):
		return battle.chainModify(2)

