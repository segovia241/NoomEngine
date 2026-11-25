extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (mindreader).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, source = null):
	if JS.truthy(JS.getp(source.volatiles, "lockon")):
		return false

func on_hit(battle, target = null, source = null):
	source.addVolatile("lockon", target)
	battle.add("-activate", source, "move: Mind Reader", ("[of] " + JS.string(target)))

