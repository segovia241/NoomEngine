extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (brightpowder).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_accuracy(battle, accuracy = null):
	if (not (JS.type_of(accuracy) == "number")):
		return null
	battle.debug("brightpowder - decreasing accuracy")
	return battle.chainModify([3686, 4096])

