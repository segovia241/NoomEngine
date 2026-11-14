extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (stickybarb).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_residual(battle, pokemon = null):
	battle.damage(JS.div(pokemon.baseMaxhp, 8))

func on_hit(battle, target = null, source = null, move = null):
	if ((((((((source) and ((not JS.seq(source, target))))) and (not (JS.truthy(source.item))))) and (JS.truthy(move)))) and (battle.checkMoveMakesContact(move, source, target))):
		var barb = target.takeItem()
		if not (barb):
			return null
		source.setItem(barb)

