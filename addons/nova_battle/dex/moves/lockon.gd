extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (lockon).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, source = null):
	if JS.truthy(JS.getp(source.volatiles, "lockon")):
		return false

func on_hit(battle, target = null, source = null):
	source.addVolatile("lockon", target)
	battle.add("-activate", source, "move: Lock-On", ("[of] " + JS.string(target)))

func condition__on_source_invulnerability(battle, target = null, source = null, move = null):
	if ((((JS.truthy(move)) and (JS.seq(source, JS.getp(battle.effectState, "target"))))) and (JS.seq(target, JS.getp(battle.effectState, "source")))):
		return 0

func condition__on_source_accuracy(battle, accuracy = null, target = null, source = null, move = null):
	if ((((JS.truthy(move)) and (JS.seq(source, JS.getp(battle.effectState, "target"))))) and (JS.seq(target, JS.getp(battle.effectState, "source")))):
		return true

