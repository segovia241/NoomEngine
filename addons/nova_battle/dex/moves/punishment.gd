extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (punishment).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null):
	var power = (60 + (20 * target.positiveBoosts()))
	if (power > 200):
		power = 200
	battle.debug(("BP: " + JS.string(power)))
	return power

