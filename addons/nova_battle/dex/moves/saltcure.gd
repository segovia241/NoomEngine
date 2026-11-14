extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (saltcure).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, pokemon = null):
	battle.add("-start", pokemon, "Salt Cure")

func condition__on_residual(battle, pokemon = null):
	battle.damage(JS.div(pokemon.baseMaxhp, ((4 if pokemon.hasType(["Water", "Steel"]) else 8))))

func condition__on_end(battle, pokemon = null):
	battle.add("-end", pokemon, "Salt Cure")

