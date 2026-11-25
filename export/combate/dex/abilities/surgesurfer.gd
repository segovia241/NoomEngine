extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (surgesurfer).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_spe(battle, spe = null):
	if battle.field.isTerrain("electricterrain"):
		return battle.chainModify(2)

