extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (throatspray).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_move_secondary_self(battle, target = null, source = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "sound")):
		target.useItem()

