extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (compoundeyes).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_source_modify_accuracy(battle, accuracy = null):
	if (not (JS.type_of(accuracy) == "number")):
		return null
	battle.debug("compoundeyes - enhancing accuracy")
	return battle.chainModify([5325, 4096])

