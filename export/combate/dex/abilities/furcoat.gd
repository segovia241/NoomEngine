extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (furcoat).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_def(battle, def = null):
	return battle.chainModify(2)

