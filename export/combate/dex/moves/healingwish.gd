extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (healingwish).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, source = null):
	if not (JS.truthy(battle.canSwitch(source.side))):
		battle.attrLastMove("[still]")
		battle.add("-fail", source)
		return battle.NOT_FAIL

func condition__on_switch_in(battle, target = null):
	battle.singleEvent("Swap", battle.effect, battle.effectState, target)

func condition__on_swap(battle, target = null):
	if ((not (target.fainted)) and ((((JS.to_num(target.hp) < JS.to_num(target.maxhp))) or (JS.truthy(target.status))))):
		target.heal(target.maxhp)
		target.clearStatus()
		battle.add("-heal", target, target.getHealth, "[from] move: Healing Wish")
		target.side.removeSlotCondition(target, "healingwish")

