extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (lastresort).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null):
	if (source.moveSlots.size() < 2):
		return false
	var hasLastResort = false
	var _it1 = source.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		if JS.seq(JS.getp(moveSlot, "id"), "lastresort"):
			hasLastResort = true
			continue
		if not (JS.getp(moveSlot, "used")):
			return false
	return hasLastResort

