extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (retaliate).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, pokemon = null):
	if pokemon.side.faintedLastTurn:
		battle.debug("Boosted for a faint last turn")
		return battle.chainModify(2)

