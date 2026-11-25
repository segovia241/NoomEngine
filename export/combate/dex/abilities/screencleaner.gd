extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (screencleaner).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	var activated = false
	var _it1 = ["reflect", "lightscreen", "auroraveil"]
	var _i2 = 0
	while _i2 < _it1.size():
		var sideCondition = _it1[_i2]
		_i2 += 1
		var _it3 = ([] + [pokemon.side] + JS.iter(pokemon.side.foeSidesWithConditions()))
		var _i4 = 0
		while _i4 < _it3.size():
			var side = _it3[_i4]
			_i4 += 1
			if JS.truthy(side.getSideCondition(sideCondition)):
				if not (activated):
					battle.add("-activate", pokemon, "ability: Screen Cleaner")
					activated = true
				side.removeSideCondition(sideCondition)

