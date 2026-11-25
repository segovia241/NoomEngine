extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (grasspelt).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_def(battle, pokemon = null):
	if battle.field.isTerrain("grassyterrain"):
		return battle.chainModify(1.5)

