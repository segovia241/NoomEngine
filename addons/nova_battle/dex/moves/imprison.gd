extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (imprison).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, target = null):
	battle.add("-start", target, "move: Imprison")

func condition__on_foe_disable_move(battle, pokemon = null):
	var _it1 = JS.iter(JS.getp(JS.getp(battle.effectState, "source"), "moveSlots"))
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		if JS.seq(JS.getp(moveSlot, "id"), "struggle"):
			continue
		pokemon.disableMove(JS.getp(moveSlot, "id"), true)
	pokemon.maybeDisabled = true

func condition__on_foe_before_move(battle, attacker = null, defender = null, move = null):
	if (((((not JS.seq(JS.getp(move, "id"), "struggle"))) and (JS.truthy(JS.call_method(JS.getp(battle.effectState, "source"), "hasMove", [JS.getp(move, "id")]))))) and (not (JS.getp(move, "isZOrMaxPowered")))):
		battle.add("cant", attacker, "move: Imprison", move)
		return false

