extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (batonpass).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null):
	if ((not (JS.truthy(battle.canSwitch(target.side)))) or (JS.truthy(JS.getp(target.volatiles, "commanded")))):
		battle.attrLastMove("[still]")
		battle.add("-fail", target)
		return battle.NOT_FAIL

func self__on_hit(battle, source = null):
	source.skipPursuit = true

