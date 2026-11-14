extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (moldbreaker).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	battle.add("-ability", pokemon, "Mold Breaker")

func on_modify_move(battle, move = null):
	JS.setp(move, "ignoreAbility", true)

