extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (embargo).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, pokemon = null):
	battle.add("-start", pokemon, "Embargo")
	battle.singleEvent("End", pokemon.getItem(), pokemon.itemState, pokemon)

func condition__on_end(battle, pokemon = null):
	battle.add("-end", pokemon, "Embargo")

