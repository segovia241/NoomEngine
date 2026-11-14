extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (gyroball).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null):
	var power = (JS.floor_(JS.div((25 * target.getStat("spe")), pokemon.getStat("spe"))) + 1)
	if not ((not is_inf(float(JS.to_num(power))) and not JS.is_nan_(power))):
		power = 1
	if (power > 150):
		power = 150
	battle.debug(("BP: " + JS.string(power)))
	return power

