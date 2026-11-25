extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (destinyknot).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_attract(battle, target = null, source = null):
	battle.debug(("attract intercepted: " + JS.string(target) + " from " + JS.string(source)))
	if ((not (source)) or (JS.seq(source, target))):
		return null
	if not (JS.truthy(JS.getp(source.volatiles, "attract"))):
		source.addVolatile("attract", target)

