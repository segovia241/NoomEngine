extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (mail).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_take_item(battle, item = null, source = null):
	if not (JS.truthy(battle.activeMove)):
		return false
	if (((((not JS.seq(JS.getp(battle.activeMove, "id"), "knockoff"))) and ((not JS.seq(JS.getp(battle.activeMove, "id"), "thief"))))) and ((not JS.seq(JS.getp(battle.activeMove, "id"), "covet")))):
		return false

