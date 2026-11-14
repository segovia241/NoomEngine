extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (hugepower).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_atk(battle, atk = null):
	return battle.chainModify(2)

