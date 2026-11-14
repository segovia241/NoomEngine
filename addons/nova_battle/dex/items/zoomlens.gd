extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (zoomlens).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_source_modify_accuracy(battle, accuracy = null, target = null):
	if (((JS.type_of(accuracy) == "number")) and (not (JS.truthy(battle.queue.willMove(target))))):
		battle.debug("Zoom Lens boosting accuracy")
		return battle.chainModify([4915, 4096])

