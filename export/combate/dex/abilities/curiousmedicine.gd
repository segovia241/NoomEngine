extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (curiousmedicine).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	var _it1 = pokemon.adjacentAllies()
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		ally.clearBoosts()
		battle.add("-clearboost", ally, "[from] ability: Curious Medicine", ("[of] " + JS.string(pokemon)))

