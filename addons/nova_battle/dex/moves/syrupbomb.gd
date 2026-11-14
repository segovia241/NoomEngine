extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (syrupbomb).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, pokemon = null):
	battle.add("-start", pokemon, "Syrup Bomb")

func condition__on_update(battle, pokemon = null):
	if ((JS.truthy(JS.getp(battle.effectState, "source"))) and (not (JS.truthy(JS.getp(JS.getp(battle.effectState, "source"), "isActive"))))):
		pokemon.removeVolatile("syrupbomb")

func condition__on_residual(battle, pokemon = null):
	battle.boost({"spe": -1}, pokemon, JS.getp(battle.effectState, "source"))

func condition__on_end(battle, pokemon = null):
	battle.add("-end", pokemon, "Syrup Bomb", "[silent]")

