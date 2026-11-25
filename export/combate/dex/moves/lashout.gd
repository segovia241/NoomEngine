extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (lashout).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, source = null):
	if source.statsLoweredThisTurn:
		battle.debug("lashout buff")
		return battle.chainModify(2)

