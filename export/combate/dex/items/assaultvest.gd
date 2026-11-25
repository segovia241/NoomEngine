extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (assaultvest).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_sp_d(battle, spd = null):
	return battle.chainModify(1.5)

func on_disable_move(battle, pokemon = null):
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		var move = battle.dex.moves.get_(JS.getp(moveSlot, "id"))
		if (((JS.getp(move, "category") == "Status")) and ((not JS.seq(JS.getp(move, "id"), "mefirst")))):
			pokemon.disableMove(JS.getp(moveSlot, "id"))

