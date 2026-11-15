extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (mortalspin).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_hit(battle, target = null, pokemon = null, move = null):
	if not (JS.getp(move, "hasSheerForce")):
		if pokemon.removeVolatile("leechseed"):
			battle.add("-end", pokemon, "Leech Seed", "[from] move: Mortal Spin", ("[of] " + JS.string(pokemon)))
		var sideConditions = ["spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge"]
		var _it1 = sideConditions
		var _i2 = 0
		while _i2 < _it1.size():
			var condition = _it1[_i2]
			_i2 += 1
			if pokemon.side.removeSideCondition(condition):
				battle.add("-sideend", pokemon.side, JS.getp(battle.dex.conditions.get_(condition), "name"), "[from] move: Mortal Spin", ("[of] " + JS.string(pokemon)))
		if JS.truthy(JS.getp(pokemon.volatiles, "partiallytrapped")):
			pokemon.removeVolatile("partiallytrapped")

func on_after_sub_damage(battle, damage = null, target = null, pokemon = null, move = null):
	if not (JS.getp(move, "hasSheerForce")):
		if ((JS.truthy(pokemon.hp)) and (pokemon.removeVolatile("leechseed"))):
			battle.add("-end", pokemon, "Leech Seed", "[from] move: Mortal Spin", ("[of] " + JS.string(pokemon)))
		var sideConditions = ["spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge"]
		var _it1 = sideConditions
		var _i2 = 0
		while _i2 < _it1.size():
			var condition = _it1[_i2]
			_i2 += 1
			if ((JS.truthy(pokemon.hp)) and (pokemon.side.removeSideCondition(condition))):
				battle.add("-sideend", pokemon.side, JS.getp(battle.dex.conditions.get_(condition), "name"), "[from] move: Mortal Spin", ("[of] " + JS.string(pokemon)))
		if ((JS.truthy(pokemon.hp)) and (JS.truthy(JS.getp(pokemon.volatiles, "partiallytrapped")))):
			pokemon.removeVolatile("partiallytrapped")

