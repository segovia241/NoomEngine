extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (taunt).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, target = null):
	if ((JS.truthy(target.activeTurns)) and (not (JS.truthy(battle.queue.willMove(target))))):
		JS.setp(battle.effectState, "duration", JS.to_num(JS.getp(battle.effectState, "duration")) + 1)
	battle.add("-start", target, "move: Taunt")

func condition__on_end(battle, target = null):
	battle.add("-end", target, "move: Taunt")

func condition__on_disable_move(battle, pokemon = null):
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		var move = battle.dex.moves.get_(JS.getp(moveSlot, "id"))
		if (((JS.getp(move, "category") == "Status")) and ((not JS.seq(JS.getp(move, "id"), "mefirst")))):
			pokemon.disableMove(JS.getp(moveSlot, "id"))

func condition__on_before_move(battle, attacker = null, defender = null, move = null):
	if ((((not (((JS.getp(move, "isZ")) and (JS.getp(move, "isZOrMaxPowered"))))) and ((JS.getp(move, "category") == "Status")))) and ((not JS.seq(JS.getp(move, "id"), "mefirst")))):
		battle.add("cant", attacker, "move: Taunt", move)
		return false

