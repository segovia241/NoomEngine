extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (loadeddice).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_move(battle, move = null):
	if JS.getp(move, "multiaccuracy"):
		JS.del(move, "multiaccuracy")

