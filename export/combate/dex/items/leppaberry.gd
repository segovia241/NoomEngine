extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (leppaberry).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_update(battle, pokemon = null):
	if not (JS.truthy(pokemon.hp)):
		return null
	var _f1 = func(move = null):
		return JS.seq(JS.getp(move, "pp"), 0)
	if JS.some(pokemon.moveSlots, _f1):
		pokemon.eatItem()

func on_eat(battle, pokemon = null):
	var _f1 = func(move = null):
		return JS.seq(JS.getp(move, "pp"), 0)
	var _t2 = JS.find(pokemon.moveSlots, _f1)
	var _f3 = func(move_2 = null):
		return (JS.to_num(JS.getp(move_2, "pp")) < JS.to_num(JS.getp(move_2, "maxpp")))
	var moveSlot = (_t2 if JS.truthy(_t2) else JS.find(pokemon.moveSlots, _f3))
	if not (JS.truthy(moveSlot)):
		return null
	var addedPP = (20 if pokemon.hasAbility("ripen") else 10)
	JS.setp(moveSlot, "pp", JS.min_((JS.getp(moveSlot, "pp") + addedPP), JS.getp(moveSlot, "maxpp")))
	battle.add("-activate", pokemon, "item: Leppa Berry", JS.getp(moveSlot, "move"), "[consumed]")

