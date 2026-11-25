extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (frisk).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	var _it1 = pokemon.foes()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if JS.truthy(target.item):
			battle.add("-item", target, JS.getp(target.getItem(), "name"), "[from] ability: Frisk", ("[of] " + JS.string(pokemon)))

