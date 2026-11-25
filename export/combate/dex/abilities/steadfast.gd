extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (steadfast).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_flinch(battle, pokemon = null):
	battle.boost({"spe": 1})

