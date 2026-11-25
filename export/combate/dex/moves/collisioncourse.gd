extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (collisioncourse).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, source = null, target = null, move = null):
	if (target.runEffectiveness(move) > 0):
		battle.debug("collision course super effective buff")
		return battle.chainModify([5461, 4096])

