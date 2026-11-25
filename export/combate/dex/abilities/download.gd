extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (download).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	var totaldef = 0
	var totalspd = 0
	var _it1 = pokemon.foes()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		totaldef = totaldef + target.getStat("def", false, true)
		totalspd = totalspd + target.getStat("spd", false, true)
	if ((JS.truthy(totaldef)) and ((totaldef >= totalspd))):
		battle.boost({"spa": 1})
	elif JS.truthy(totalspd):
		battle.boost({"atk": 1})

