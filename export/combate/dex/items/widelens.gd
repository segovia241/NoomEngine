extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (widelens).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_source_modify_accuracy(battle, accuracy = null):
	if (JS.type_of(accuracy) == "number"):
		return battle.chainModify([4505, 4096])

