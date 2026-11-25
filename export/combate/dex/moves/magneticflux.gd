extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (magneticflux).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit_side(battle, side = null, source = null, move = null):
	var _f4 = func(ally = null):
		var _t1 = ally.hasAbility(["plus", "minus"])
		var _t3 = _t1
		if (_t3):
			var _t2 = (not JS.truthy(JS.getp(ally.volatiles, "maxguard")))
			_t3 = ((_t2 if (_t2) else battle.runEvent("TryHit", ally, source, move)))
		return (_t3)
	var targets = JS.filter(side.allies(), _f4)
	if not (JS.truthy(targets.size())):
		return false
	var didSomething = false
	var _it5 = targets
	var _i6 = 0
	while _i6 < _it5.size():
		var target = _it5[_i6]
		_i6 += 1
		var _t7 = battle.boost({"def": 1, "spd": 1}, target, source, move, false, true)
		didSomething = (_t7 if JS.truthy(_t7) else didSomething)
	return didSomething

