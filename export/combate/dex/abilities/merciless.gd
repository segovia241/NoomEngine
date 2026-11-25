extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (merciless).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_crit_ratio(battle, critRatio = null, source = null, target = null):
	if ((target) and (JS.includes(["psn", "tox"], target.status))):
		return 5

