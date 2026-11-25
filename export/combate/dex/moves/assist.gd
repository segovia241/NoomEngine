extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (assist).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null):
	var moves = []
	var _it1 = target.side.pokemon
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if JS.seq(pokemon, target):
			continue
		var _it3 = pokemon.moveSlots
		var _i4 = 0
		while _i4 < _it3.size():
			var moveSlot = _it3[_i4]
			_i4 += 1
			var moveid = JS.getp(moveSlot, "id")
			var move = battle.dex.moves.get_(moveid)
			if ((((JS.truthy(JS.getp(JS.getp(move, "flags"), "noassist"))) or (JS.getp(move, "isZ")))) or (JS.getp(move, "isMax"))):
				continue
			moves.append(moveid)
	var randomMove = ""
	if JS.truthy(moves.size()):
		randomMove = battle.sample(moves)
	if not (randomMove):
		return false
	battle.actions.useMove(randomMove, target)

