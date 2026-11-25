extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (yawn).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null):
	if ((JS.truthy(target.status)) or (not (target.runStatusImmunity("slp")))):
		return false

func condition__on_start(battle, target = null, source = null):
	battle.add("-start", target, "move: Yawn", ("[of] " + JS.string(source)))

func condition__on_end(battle, target = null):
	battle.add("-end", target, "move: Yawn", "[silent]")
	target.trySetStatus("slp", JS.getp(battle.effectState, "source"))

