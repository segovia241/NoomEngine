extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (mysteryberry).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_update(battle, pokemon = null):
	if not (JS.truthy(pokemon.hp)):
		return null
	var moveSlot = (pokemon.getMoveData(JS.getp(pokemon.lastMove, "id")) if JS.truthy(pokemon.lastMove) else pokemon.lastMove)
	if JS.seq((null if JS.nullish(moveSlot) else JS.getp(moveSlot, "pp")), 0):
		pokemon.addVolatile("leppaberry")
		JS.setp(JS.getp(pokemon.volatiles, "leppaberry"), "moveSlot", moveSlot)
		pokemon.eatItem()

func on_eat(battle, pokemon = null):
	var moveSlot = null
	if JS.truthy(JS.getp(pokemon.volatiles, "leppaberry")):
		moveSlot = JS.getp(JS.getp(pokemon.volatiles, "leppaberry"), "moveSlot")
		pokemon.removeVolatile("leppaberry")
	else:
		var pp = 99
		var _it1 = pokemon.moveSlots
		var _i2 = 0
		while _i2 < _it1.size():
			var possibleMoveSlot = _it1[_i2]
			_i2 += 1
			if (JS.to_num(JS.getp(possibleMoveSlot, "pp")) < pp):
				moveSlot = possibleMoveSlot
				pp = JS.getp(moveSlot, "pp")
	JS.setp(moveSlot, "pp", JS.add(JS.getp(moveSlot, "pp"), 5))
	if (JS.to_num(JS.getp(moveSlot, "pp")) > JS.to_num(JS.getp(moveSlot, "maxpp"))):
		JS.setp(moveSlot, "pp", JS.getp(moveSlot, "maxpp"))
	battle.add("-activate", pokemon, "item: Mystery Berry", JS.getp(moveSlot, "move"))

