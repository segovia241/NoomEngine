extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (gem).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, user = null, target = null, move = null):
	battle.debug("Gem Boost")
	return battle.chainModify([5325, 4096])

