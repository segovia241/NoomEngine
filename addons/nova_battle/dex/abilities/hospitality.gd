extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (hospitality).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	var _it1 = pokemon.adjacentAllies()
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		battle.heal(JS.div(ally.baseMaxhp, 4), ally, pokemon)

