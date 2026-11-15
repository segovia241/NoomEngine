extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (lunardance).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, source = null):
	if not (JS.truthy(battle.canSwitch(source.side))):
		battle.attrLastMove("[still]")
		battle.add("-fail", source)
		return battle.NOT_FAIL

func condition__on_switch_in(battle, target = null):
	battle.singleEvent("Swap", battle.effect, battle.effectState, target)

func condition__on_swap(battle, target = null):
	var _f1 = func(moveSlot = null):
		return (JS.to_num(JS.getp(moveSlot, "pp")) < JS.to_num(JS.getp(moveSlot, "maxpp")))
	if ((not (target.fainted)) and ((((((JS.to_num(target.hp) < JS.to_num(target.maxhp))) or (JS.truthy(target.status)))) or (JS.some(target.moveSlots, _f1))))):
		target.heal(target.maxhp)
		target.clearStatus()
		var _it2 = target.moveSlots
		var _i3 = 0
		while _i3 < _it2.size():
			var moveSlot_2 = _it2[_i3]
			_i3 += 1
			JS.setp(moveSlot_2, "pp", JS.getp(moveSlot_2, "maxpp"))
		battle.add("-heal", target, target.getHealth, "[from] move: Lunar Dance")
		target.side.removeSlotCondition(target, "lunardance")

