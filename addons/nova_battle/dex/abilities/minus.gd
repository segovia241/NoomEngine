extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (minus).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_sp_a(battle, spa = null, pokemon = null):
	var _it1 = pokemon.allies()
	var _i2 = 0
	while _i2 < _it1.size():
		var allyActive = _it1[_i2]
		_i2 += 1
		if allyActive.hasAbility(["minus", "plus"]):
			return battle.chainModify(1.5)

