extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (spotlight).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null):
	if JS.seq(battle.activePerHalf, 1):
		return false

func condition__on_start(battle, pokemon = null):
	battle.add("-singleturn", pokemon, "move: Spotlight")

func condition__on_foe_redirect_target(battle, target = null, source = null, source2 = null, move = null):
	if battle.validTarget(JS.getp(battle.effectState, "target"), source, JS.getp(move, "target")):
		battle.debug("Spotlight redirected target of move")
		return JS.getp(battle.effectState, "target")

