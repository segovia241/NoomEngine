extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (flameburst).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null, move = null):
	var _it1 = target.adjacentAllies()
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		battle.damage(JS.div(ally.baseMaxhp, 16), ally, source, battle.dex.conditions.get_("Flame Burst"))

func on_after_sub_damage(battle, damage = null, target = null, source = null, move = null):
	var _it1 = target.adjacentAllies()
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		battle.damage(JS.div(ally.baseMaxhp, 16), ally, source, battle.dex.conditions.get_("Flame Burst"))

