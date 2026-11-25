extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (serenegrace).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_move(battle, move = null):
	if JS.truthy(JS.getp(move, "secondaries")):
		battle.debug("doubling secondary chance")
		var _it1 = JS.getp(move, "secondaries")
		var _i2 = 0
		while _i2 < _it1.size():
			var secondary = _it1[_i2]
			_i2 += 1
			if JS.truthy(JS.getp(secondary, "chance")):
				JS.setp(secondary, "chance", JS.getp(secondary, "chance") * 2)
	if JS.truthy((null if JS.nullish(JS.getp(move, "self")) else JS.getp(JS.getp(move, "self"), "chance"))):
		JS.setp(JS.getp(move, "self"), "chance", JS.getp(JS.getp(move, "self"), "chance") * 2)

