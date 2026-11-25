extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (stoneaxe).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_hit(battle, target = null, source = null, move = null):
	if not (JS.getp(move, "hasSheerForce")):
		var _it1 = source.side.foeSidesWithConditions()
		var _i2 = 0
		while _i2 < _it1.size():
			var side = _it1[_i2]
			_i2 += 1
			side.addSideCondition("stealthrock")

func on_after_sub_damage(battle, damage = null, target = null, source = null, move = null):
	if ((not (JS.getp(move, "hasSheerForce"))) and (JS.truthy(source.hp))):
		var _it1 = source.side.foeSidesWithConditions()
		var _i2 = 0
		while _i2 < _it1.size():
			var side = _it1[_i2]
			_i2 += 1
			side.addSideCondition("stealthrock")

