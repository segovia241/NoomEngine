extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (psychup).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null):
	var i = null
	for _k1 in JS.keys(target.boosts):
		i = _k1
		JS.setp(source.boosts, i, JS.getp(target.boosts, i))
	var volatilesToCopy = ["dragoncheer", "focusenergy", "gmaxchistrike", "laserfocus"]
	var _it2 = volatilesToCopy
	var _i3 = 0
	while _i3 < _it2.size():
		var volatile = _it2[_i3]
		_i3 += 1
		source.removeVolatile(volatile)
	var _it4 = volatilesToCopy
	var _i5 = 0
	while _i5 < _it4.size():
		var volatile_2 = _it4[_i5]
		_i5 += 1
		if JS.truthy(JS.getp(target.volatiles, volatile_2)):
			source.addVolatile(volatile_2)
			if (volatile_2 == "gmaxchistrike"):
				JS.setp(JS.getp(source.volatiles, volatile_2), "layers", JS.getp(JS.getp(target.volatiles, volatile_2), "layers"))
			if (volatile_2 == "dragoncheer"):
				JS.setp(JS.getp(source.volatiles, volatile_2), "hasDragonType", JS.getp(JS.getp(target.volatiles, volatile_2), "hasDragonType"))
	battle.add("-copyboost", source, target, "[from] move: Psych Up")

