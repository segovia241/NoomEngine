extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (purify).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null):
	if not (target.cureStatus()):
		battle.add("-fail", source)
		battle.attrLastMove("[still]")
		return battle.NOT_FAIL
	battle.heal(JS.ceil_((source.maxhp * 0.5)), source)

