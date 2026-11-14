extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (gravapple).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null):
	if battle.field.getPseudoWeather("gravity"):
		return battle.chainModify(1.5)

