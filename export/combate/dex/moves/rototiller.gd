extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (rototiller).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit_field(battle, target = null, source = null):
	var targets = []
	var anyAirborne = false
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if not (pokemon.runImmunity("Ground")):
			battle.add("-immune", pokemon)
			anyAirborne = true
			continue
		if pokemon.hasType("Grass"):
			targets.append(pokemon)
	if ((not (JS.truthy(targets.size()))) and (not (anyAirborne))):
		return false
	var _it3 = targets
	var _i4 = 0
	while _i4 < _it3.size():
		var pokemon_2 = _it3[_i4]
		_i4 += 1
		battle.boost({"atk": 1, "spa": 1}, pokemon_2, source)

