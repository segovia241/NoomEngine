extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (healer).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_residual(battle, pokemon = null):
	var _it1 = pokemon.adjacentAllies()
	var _i2 = 0
	while _i2 < _it1.size():
		var allyActive = _it1[_i2]
		_i2 += 1
		if ((JS.truthy(allyActive.status)) and (battle.randomChance(3, 10))):
			battle.add("-activate", pokemon, "ability: Healer")
			allyActive.cureStatus()

