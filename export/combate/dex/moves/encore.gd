extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (encore).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, target = null):
	var move = target.lastMove
	if ((not (JS.truthy(move))) or (JS.truthy(JS.getp(target.volatiles, "dynamax")))):
		return false
	if ((JS.getp(move, "isMax")) and (JS.truthy(JS.getp(move, "baseMove")))):
		move = battle.dex.moves.get_(JS.getp(move, "baseMove"))
	var moveSlot = target.getMoveData(JS.getp(move, "id"))
	if ((((((((JS.getp(move, "isZ")) or (JS.getp(move, "isMax")))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "failencore"))))) or (not (JS.truthy(moveSlot))))) or ((JS.to_num(JS.getp(moveSlot, "pp")) <= 0))):
		return false
	JS.setp(battle.effectState, "move", JS.getp(move, "id"))
	battle.add("-start", target, "Encore")
	if not (JS.truthy(battle.queue.willMove(target))):
		JS.setp(battle.effectState, "duration", JS.to_num(JS.getp(battle.effectState, "duration")) + 1)

func condition__on_override_action(battle, pokemon = null, target = null, move = null):
	if (not JS.seq(JS.getp(move, "id"), JS.getp(battle.effectState, "move"))):
		return JS.getp(battle.effectState, "move")

func condition__on_residual(battle, target = null):
	var moveSlot = target.getMoveData(JS.getp(battle.effectState, "move"))
	if ((not (JS.truthy(moveSlot))) or ((JS.to_num(JS.getp(moveSlot, "pp")) <= 0))):
		target.removeVolatile("encore")

func condition__on_end(battle, target = null):
	battle.add("-end", target, "Encore")

func condition__on_disable_move(battle, pokemon = null):
	if ((not (JS.truthy(JS.getp(battle.effectState, "move")))) or (not (pokemon.hasMove(JS.getp(battle.effectState, "move"))))):
		return null
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		if (not JS.seq(JS.getp(moveSlot, "id"), JS.getp(battle.effectState, "move"))):
			pokemon.disableMove(JS.getp(moveSlot, "id"))

