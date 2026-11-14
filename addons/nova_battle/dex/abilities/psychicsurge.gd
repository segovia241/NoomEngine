extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (psychicsurge).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, source = null):
	battle.field.setTerrain("psychicterrain")

