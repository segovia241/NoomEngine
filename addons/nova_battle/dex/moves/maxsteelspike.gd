extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (maxsteelspike).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func self__on_hit(battle, source = null):
	if not (JS.truthy(JS.getp(source.volatiles, "dynamax"))):
		return null
	var _it1 = source.alliesAndSelf()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		battle.boost({"def": 1}, pokemon)

