extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (aquaring).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, pokemon = null):
	battle.add("-start", pokemon, "Aqua Ring")

func condition__on_residual(battle, pokemon = null):
	battle.heal(JS.div(pokemon.baseMaxhp, 16))

