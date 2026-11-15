extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (shedtail).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, source = null):
	if ((not (JS.truthy(battle.canSwitch(source.side)))) or (JS.truthy(JS.getp(source.volatiles, "commanded")))):
		battle.add("-fail", source)
		return battle.NOT_FAIL
	if JS.truthy(JS.getp(source.volatiles, "substitute")):
		battle.add("-fail", source, "move: Shed Tail")
		return battle.NOT_FAIL
	if (JS.to_num(source.hp) <= JS.ceil_(JS.div(source.maxhp, 2))):
		battle.add("-fail", source, "move: Shed Tail", "[weak]")
		return battle.NOT_FAIL

func on_hit(battle, target = null):
	battle.directDamage(JS.ceil_(JS.div(target.maxhp, 2)))

func self__on_hit(battle, source = null):
	source.skipPursuit = true

