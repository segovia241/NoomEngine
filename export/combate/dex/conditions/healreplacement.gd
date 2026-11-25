extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (healreplacement).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, target = null, source = null, sourceEffect = null):
	JS.setp(battle.effectState, "sourceEffect", sourceEffect)
	battle.add("-activate", source, "healreplacement")

func on_switch_in(battle, target = null):
	if not (target.fainted):
		target.heal(target.maxhp)
		battle.add("-heal", target, target.getHealth, ("[from] move: " + JS.string(JS.getp(battle.effectState, "sourceEffect"))), "[zeffect]")
		target.side.removeSlotCondition(target, "healreplacement")

