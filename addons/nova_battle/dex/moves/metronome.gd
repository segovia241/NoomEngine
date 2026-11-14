extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (metronome).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, pokemon = null):
	var _f2 = func(move = null):
		var _t1 = (((not (JS.getp(move, "isNonstandard"))) or ((JS.getp(move, "isNonstandard") == "Unobtainable"))))
		return ((JS.getp(JS.getp(move, "flags"), "metronome") if (_t1) else _t1))
	var moves = JS.filter(battle.dex.moves.all(), _f2)
	var randomMove = ""
	if JS.truthy(moves.size()):
		var _f3 = func(a = null, b = null):
			return (JS.getp(a, "num") - JS.getp(b, "num"))
		JS.sort(moves, _f3)
		randomMove = JS.getp(battle.sample(moves), "id")
	if not (randomMove):
		return false
	battle.actions.useMove(randomMove, pokemon)

