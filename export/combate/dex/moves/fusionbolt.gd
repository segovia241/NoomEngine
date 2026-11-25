extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (fusionbolt).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, pokemon = null):
	if JS.seq(battle.lastSuccessfulMoveThisTurn, "fusionflare"):
		battle.debug("double power")
		return battle.chainModify(2)

