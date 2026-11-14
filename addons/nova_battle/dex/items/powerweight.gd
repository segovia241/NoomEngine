extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (powerweight).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_spe(battle, spe = null):
	return battle.chainModify(0.5)

