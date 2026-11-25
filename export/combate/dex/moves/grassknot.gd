extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (grassknot).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null):
	var targetWeight = target.getWeight()
	var bp = null
	if (targetWeight >= 2000):
		bp = 120
	elif (targetWeight >= 1000):
		bp = 100
	elif (targetWeight >= 500):
		bp = 80
	elif (targetWeight >= 250):
		bp = 60
	elif (targetWeight >= 100):
		bp = 40
	else:
		bp = 20
	battle.debug(("BP: " + JS.string(bp)))
	return bp

func on_try_hit(battle, target = null, source = null, move = null):
	if JS.truthy(JS.getp(target.volatiles, "dynamax")):
		battle.add("-fail", source, "move: Grass Knot", "[from] Dynamax")
		battle.attrLastMove("[still]")
		return JS.NULL

