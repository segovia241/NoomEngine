extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (thief).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_hit(battle, target = null, source = null, move = null):
	if ((JS.truthy(source.item)) or (JS.truthy(JS.getp(source.volatiles, "gem")))):
		return null
	var yourItem = target.takeItem(source)
	if not (yourItem):
		return null
	if ((not (JS.truthy(battle.singleEvent("TakeItem", yourItem, target.itemState, source, target, move, yourItem)))) or (not (source.setItem(yourItem)))):
		target.item = JS.getp(yourItem, "id")
		return null
	battle.add("-enditem", target, yourItem, "[silent]", "[from] move: Thief", ("[of] " + JS.string(source)))
	battle.add("-item", source, yourItem, "[from] move: Thief", ("[of] " + JS.string(target)))

