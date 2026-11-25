extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (superluck).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_crit_ratio(battle, critRatio = null):
	return (critRatio + 1)

