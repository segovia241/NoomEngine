extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (sleeptalk).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null):
	return ((JS.seq(source.status, "slp")) or (source.hasAbility("comatose")))

func on_hit(battle, pokemon = null):
	var moves = []
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		var moveid = JS.getp(moveSlot, "id")
		if not (JS.truthy(moveid)):
			continue
		var move = battle.dex.moves.get_(moveid)
		if ((((((JS.truthy(JS.getp(JS.getp(move, "flags"), "nosleeptalk"))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "charge"))))) or (((JS.getp(move, "isZ")) and ((not JS.seq(JS.getp(move, "basePower"), 1))))))) or (JS.getp(move, "isMax"))):
			continue
		moves.append(moveid)
	var randomMove = ""
	if JS.truthy(moves.size()):
		randomMove = battle.sample(moves)
	if not (randomMove):
		return false
	battle.actions.useMove(randomMove, pokemon)

