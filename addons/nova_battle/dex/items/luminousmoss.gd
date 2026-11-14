extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (luminousmoss).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if (JS.getp(move, "type") == "Water"):
		target.useItem()

