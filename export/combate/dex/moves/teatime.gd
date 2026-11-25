extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (teatime).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit_field(battle, target = null, source = null, move = null):
	var targets = []
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if JS.seq(battle.runEvent("Invulnerability", pokemon, source, move), false):
			battle.add("-miss", source, pokemon)
		elif ((JS.truthy(battle.runEvent("TryHit", pokemon, source, move))) and (JS.getp(pokemon.getItem(), "isBerry"))):
			targets.append(pokemon)
	battle.add("-fieldactivate", "move: Teatime")
	if not (JS.truthy(targets.size())):
		battle.add("-fail", source, "move: Teatime")
		battle.attrLastMove("[still]")
		return battle.NOT_FAIL
	var _it3 = targets
	var _i4 = 0
	while _i4 < _it3.size():
		var pokemon_2 = _it3[_i4]
		_i4 += 1
		pokemon_2.eatItem(true)

