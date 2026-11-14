extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (fightinggem).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_source_try_primary_hit(battle, target = null, source = null, move = null):
	if ((JS.seq(target, source)) or ((JS.getp(move, "category") == "Status"))):
		return null
	if (((JS.getp(move, "type") == "Fighting")) and (source.useItem())):
		source.addVolatile("gem")

