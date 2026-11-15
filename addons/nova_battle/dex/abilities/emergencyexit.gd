extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (emergencyexit).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_emergency_exit(battle, originalHp = null, target = null):
	if ((((not (JS.truthy(target.hp))) or ((JS.to_num(target.hp) > JS.div(target.maxhp, 2))))) or ((originalHp <= JS.div(target.maxhp, 2)))):
		return null
	if ((((not (JS.truthy(battle.canSwitch(target.side)))) or (target.forceSwitchFlag))) or (JS.truthy(target.switchFlag))):
		return null
	var _it1 = battle.sides
	var _i2 = 0
	while _i2 < _it1.size():
		var side = _it1[_i2]
		_i2 += 1
		var _it3 = side.active
		var _i4 = 0
		while _i4 < _it3.size():
			var active = _it3[_i4]
			_i4 += 1
			active.switchFlag = false
	target.switchFlag = true
	battle.add("-activate", target, "ability: Emergency Exit")

