extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (psyblade).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, source = null):
	if battle.field.isTerrain("electricterrain"):
		battle.debug("psyblade electric terrain boost")
		return battle.chainModify(1.5)

