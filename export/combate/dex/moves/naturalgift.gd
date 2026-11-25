extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (naturalgift).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_type(battle, move = null, pokemon = null):
	if pokemon.ignoringItem():
		return null
	var item = pokemon.getItem()
	if not (JS.truthy(JS.getp(item, "naturalGift"))):
		return null
	JS.setp(move, "type", JS.getp(JS.getp(item, "naturalGift"), "type"))

func on_prepare_hit(battle, target = null, pokemon = null, move = null):
	if pokemon.ignoringItem():
		return false
	var item = pokemon.getItem()
	if not (JS.truthy(JS.getp(item, "naturalGift"))):
		return false
	JS.setp(move, "basePower", JS.getp(JS.getp(item, "naturalGift"), "basePower"))
	battle.debug(("BP: " + JS.string(JS.getp(move, "basePower"))))
	pokemon.setItem("")
	pokemon.lastItem = JS.getp(item, "id")
	pokemon.usedItemThisTurn = true
	battle.runEvent("AfterUseItem", pokemon, JS.NULL, JS.NULL, item)

