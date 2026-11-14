extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (reversal).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null):
	var ratio = JS.max_(JS.floor_(JS.div((pokemon.hp * 48), pokemon.maxhp)), 1)
	var bp = null
	if (ratio < 2):
		bp = 200
	elif (ratio < 5):
		bp = 150
	elif (ratio < 10):
		bp = 100
	elif (ratio < 17):
		bp = 80
	elif (ratio < 33):
		bp = 40
	else:
		bp = 20
	battle.debug(("BP: " + JS.string(bp)))
	return bp

