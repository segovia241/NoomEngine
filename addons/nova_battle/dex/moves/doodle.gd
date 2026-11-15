extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (doodle).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null, move = null):
	var success = false
	if not (JS.truthy(JS.getp(JS.getp(target.getAbility(), "flags"), "failroleplay"))):
		var _it1 = source.alliesAndSelf()
		var _i2 = 0
		while _i2 < _it1.size():
			var pokemon = _it1[_i2]
			_i2 += 1
			if ((JS.seq(pokemon.ability, target.ability)) or (JS.truthy(JS.getp(JS.getp(pokemon.getAbility(), "flags"), "cantsuppress")))):
				continue
			var oldAbility = pokemon.setAbility(target.ability, JS.NULL, move)
			if JS.truthy(oldAbility):
				success = true
			elif ((not (success)) and (JS.is_null(oldAbility))):
				success = JS.NULL
	if not (success):
		if JS.seq(success, false):
			battle.add("-fail", source)
		battle.attrLastMove("[still]")
		return battle.NOT_FAIL

