extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (bestow).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null, move = null):
	if JS.truthy(target.item):
		return false
	var myItem = source.takeItem()
	if not (myItem):
		return false
	if ((not (JS.truthy(battle.singleEvent("TakeItem", myItem, source.itemState, target, source, move, myItem)))) or (not (target.setItem(myItem)))):
		source.item = JS.getp(myItem, "id")
		return false
	battle.add("-item", target, JS.getp(myItem, "name"), "[from] move: Bestow", ("[of] " + JS.string(source)))

