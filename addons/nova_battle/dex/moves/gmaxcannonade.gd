extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (gmaxcannonade).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func self__on_hit(battle, source = null):
	var _it1 = source.side.foeSidesWithConditions()
	var _i2 = 0
	while _i2 < _it1.size():
		var side = _it1[_i2]
		_i2 += 1
		side.addSideCondition("gmaxcannonade")

func condition__on_side_start(battle, targetSide = null):
	battle.add("-sidestart", targetSide, "G-Max Cannonade")

func condition__on_residual(battle, target = null):
	if not (target.hasType("Water")):
		battle.damage(JS.div(target.baseMaxhp, 6), target)

func condition__on_side_end(battle, targetSide = null):
	battle.add("-sideend", targetSide, "G-Max Cannonade")

