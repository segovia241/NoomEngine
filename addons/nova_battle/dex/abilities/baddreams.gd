extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (baddreams).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_residual(battle, pokemon = null):
	if not (JS.truthy(pokemon.hp)):
		return null
	var _it1 = pokemon.foes()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if ((JS.seq(target.status, "slp")) or (target.hasAbility("comatose"))):
			battle.damage(JS.div(target.baseMaxhp, 8), target, pokemon)

