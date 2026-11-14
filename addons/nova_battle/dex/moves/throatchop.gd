extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (throatchop).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, target = null):
	battle.add("-start", target, "Throat Chop", "[silent]")

func condition__on_disable_move(battle, pokemon = null):
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		if JS.truthy(JS.getp(JS.getp(battle.dex.moves.get_(JS.getp(moveSlot, "id")), "flags"), "sound")):
			pokemon.disableMove(JS.getp(moveSlot, "id"))

func condition__on_before_move(battle, pokemon = null, target = null, move = null):
	if ((not (JS.getp(move, "isZOrMaxPowered"))) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "sound")))):
		battle.add("cant", pokemon, "move: Throat Chop")
		return false

func condition__on_modify_move(battle, move = null, pokemon = null, target = null):
	if ((not (JS.getp(move, "isZOrMaxPowered"))) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "sound")))):
		battle.add("cant", pokemon, "move: Throat Chop")
		return false

func condition__on_end(battle, target = null):
	battle.add("-end", target, "Throat Chop", "[silent]")

func secondary__on_hit(battle, target = null):
	target.addVolatile("throatchop")

