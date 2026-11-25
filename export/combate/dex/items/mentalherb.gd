extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (mentalherb).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func fling__effect(battle, pokemon = null):
	var conditions = ["attract", "taunt", "encore", "torment", "disable", "healblock"]
	var _it1 = conditions
	var _i2 = 0
	while _i2 < _it1.size():
		var firstCondition = _it1[_i2]
		_i2 += 1
		if JS.truthy(JS.getp(pokemon.volatiles, firstCondition)):
			var _it3 = conditions
			var _i4 = 0
			while _i4 < _it3.size():
				var secondCondition = _it3[_i4]
				_i4 += 1
				pokemon.removeVolatile(secondCondition)
				if (((firstCondition == "attract")) and ((secondCondition == "attract"))):
					battle.add("-end", pokemon, "move: Attract", "[from] item: Mental Herb")
			return null

func on_update(battle, pokemon = null):
	var conditions = ["attract", "taunt", "encore", "torment", "disable", "healblock"]
	var _it1 = conditions
	var _i2 = 0
	while _i2 < _it1.size():
		var firstCondition = _it1[_i2]
		_i2 += 1
		if JS.truthy(JS.getp(pokemon.volatiles, firstCondition)):
			if not (pokemon.useItem()):
				return null
			var _it3 = conditions
			var _i4 = 0
			while _i4 < _it3.size():
				var secondCondition = _it3[_i4]
				_i4 += 1
				pokemon.removeVolatile(secondCondition)
				if (((firstCondition == "attract")) and ((secondCondition == "attract"))):
					battle.add("-end", pokemon, "move: Attract", "[from] item: Mental Herb")
			return null

