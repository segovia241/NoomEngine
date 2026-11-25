extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (psychicseed).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	if ((not (pokemon.ignoringItem())) and (battle.field.isTerrain("psychicterrain"))):
		pokemon.useItem()

func on_terrain_change(battle, pokemon = null):
	if battle.field.isTerrain("psychicterrain"):
		pokemon.useItem()

