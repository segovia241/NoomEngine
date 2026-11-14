extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (rolloutstorage).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, relayVar = null, source = null, target = null, move = null):
	var bp = JS.max_(1, JS.getp(move, "basePower"))
	bp = bp * JS.num(pow(2, JS.getp(JS.getp(source.volatiles, "rolloutstorage"), "contactHitCount")))
	if JS.truthy(JS.getp(source.volatiles, "defensecurl")):
		bp = bp * 2
	source.removeVolatile("rolloutstorage")
	return bp

