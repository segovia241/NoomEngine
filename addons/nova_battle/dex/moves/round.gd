extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (round).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, target = null, source = null, move = null):
	if (JS.getp(move, "sourceEffect") == "round"):
		battle.debug("BP doubled")
		return (JS.getp(move, "basePower") * 2)
	return JS.getp(move, "basePower")

func on_try(battle, source = null, target = null, move = null):
	var _it1 = battle.queue.list
	var _i2 = 0
	while _i2 < _it1.size():
		var action = _it1[_i2]
		_i2 += 1
		if ((((((not (JS.getp(action, "pokemon"))) or (not (JS.truthy(JS.getp(action, "move")))))) or (JS.getp(action, "maxMove")))) or (JS.getp(action, "zmove"))):
			continue
		if JS.seq(JS.getp(JS.getp(action, "move"), "id"), "round"):
			battle.queue.prioritizeAction(action, move)
			return null

