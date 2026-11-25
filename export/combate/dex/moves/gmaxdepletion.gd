extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (gmaxdepletion).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func self__on_hit(battle, source = null):
	var _it1 = source.foes()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		var move = pokemon.lastMove
		if ((not (JS.truthy(move))) or (JS.getp(move, "isZ"))):
			continue
		if ((JS.getp(move, "isMax")) and (JS.truthy(JS.getp(move, "baseMove")))):
			move = battle.dex.moves.get_(JS.getp(move, "baseMove"))
		var ppDeducted = pokemon.deductPP(JS.getp(move, "id"), 2)
		if JS.truthy(ppDeducted):
			battle.add("-activate", pokemon, "move: G-Max Depletion", JS.getp(move, "name"), ppDeducted)

