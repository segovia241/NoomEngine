extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (costar).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	var ally = JS.getp(pokemon.allies(), 0)
	if not (ally):
		return null
	var i = null
	for _k1 in JS.keys(ally.boosts):
		i = _k1
		JS.setp(pokemon.boosts, i, JS.getp(ally.boosts, i))
	var volatilesToCopy = ["dragoncheer", "focusenergy", "gmaxchistrike", "laserfocus"]
	var _it2 = volatilesToCopy
	var _i3 = 0
	while _i3 < _it2.size():
		var volatile = _it2[_i3]
		_i3 += 1
		pokemon.removeVolatile(volatile)
	var _it4 = volatilesToCopy
	var _i5 = 0
	while _i5 < _it4.size():
		var volatile_2 = _it4[_i5]
		_i5 += 1
		if JS.truthy(JS.getp(ally.volatiles, volatile_2)):
			pokemon.addVolatile(volatile_2)
			if (volatile_2 == "gmaxchistrike"):
				JS.setp(JS.getp(pokemon.volatiles, volatile_2), "layers", JS.getp(JS.getp(ally.volatiles, volatile_2), "layers"))
			if (volatile_2 == "dragoncheer"):
				JS.setp(JS.getp(pokemon.volatiles, volatile_2), "hasDragonType", JS.getp(JS.getp(ally.volatiles, volatile_2), "hasDragonType"))
	battle.add("-copyboost", pokemon, ally, "[from] ability: Costar")

