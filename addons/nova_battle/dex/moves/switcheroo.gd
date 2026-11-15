extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (switcheroo).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_immunity(battle, target = null):
	return (not target.hasAbility("stickyhold"))

func on_hit(battle, target = null, source = null, move = null):
	var yourItem = target.takeItem(source)
	var myItem = source.takeItem()
	if ((((JS.seq(yourItem, false)) or (JS.seq(myItem, false)))) or (((not (yourItem)) and (not (myItem))))):
		if yourItem:
			target.item = JS.getp(yourItem, "id")
		if myItem:
			source.item = JS.getp(myItem, "id")
		return false
	if ((((myItem) and (not (JS.truthy(battle.singleEvent("TakeItem", myItem, source.itemState, target, source, move, myItem)))))) or (((yourItem) and (not (JS.truthy(battle.singleEvent("TakeItem", yourItem, target.itemState, source, target, move, yourItem))))))):
		if yourItem:
			target.item = JS.getp(yourItem, "id")
		if myItem:
			source.item = JS.getp(myItem, "id")
		return false
	battle.add("-activate", source, "move: Trick", ("[of] " + JS.string(target)))
	if myItem:
		target.setItem(myItem)
		battle.add("-item", target, myItem, "[from] move: Switcheroo")
	else:
		battle.add("-enditem", target, yourItem, "[silent]", "[from] move: Switcheroo")
	if yourItem:
		source.setItem(yourItem)
		battle.add("-item", source, yourItem, "[from] move: Switcheroo")
	else:
		battle.add("-enditem", source, myItem, "[silent]", "[from] move: Switcheroo")

