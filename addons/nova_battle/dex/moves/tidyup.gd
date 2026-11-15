extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (tidyup).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, pokemon = null):
	var success = false
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var active = _it1[_i2]
		_i2 += 1
		if active.removeVolatile("substitute"):
			success = true
	var removeAll = ["spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge"]
	var sides = ([] + [pokemon.side] + JS.iter(pokemon.side.foeSidesWithConditions()))
	var _it3 = sides
	var _i4 = 0
	while _i4 < _it3.size():
		var side = _it3[_i4]
		_i4 += 1
		var _it5 = removeAll
		var _i6 = 0
		while _i6 < _it5.size():
			var sideCondition = _it5[_i6]
			_i6 += 1
			if side.removeSideCondition(sideCondition):
				battle.add("-sideend", side, JS.getp(battle.dex.conditions.get_(sideCondition), "name"))
				success = true
	if success:
		battle.add("-activate", pokemon, "move: Tidy Up")
	return ((not (not (JS.truthy(battle.boost({"atk": 1, "spe": 1}, pokemon, pokemon, JS.NULL, false, true))))) or (success))

