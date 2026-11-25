extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (electroball).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null):
	var ratio = JS.floor_(JS.div(pokemon.getStat("spe"), target.getStat("spe")))
	if not ((not is_inf(float(JS.to_num(ratio))) and not JS.is_nan_(ratio))):
		ratio = 0
	var bp = JS.getp([40, 60, 80, 120, 150], JS.min_(ratio, 4))
	battle.debug(("BP: " + JS.string(bp)))
	return bp

