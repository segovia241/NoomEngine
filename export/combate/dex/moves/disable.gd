extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (disable).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null):
	if ((((((JS.is_null(target.lastMove)) or (JS.getp(target.lastMove, "isZOrMaxPowered")))) or (JS.getp(target.lastMove, "isMax")))) or (JS.seq(JS.getp(target.lastMove, "id"), "struggle"))):
		return false

func condition__on_start(battle, pokemon = null, source = null, effect = null):
	if ((JS.truthy(battle.queue.willMove(pokemon))) or (((((JS.seq(pokemon, battle.activePokemon)) and (JS.truthy(battle.activeMove)))) and (not (JS.getp(battle.activeMove, "isExternal")))))):
		JS.setp(battle.effectState, "duration", JS.to_num(JS.getp(battle.effectState, "duration")) - 1)
	if not (JS.truthy(pokemon.lastMove)):
		battle.debug("Pokemon hasn't moved yet")
		return false
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		if JS.seq(JS.getp(moveSlot, "id"), JS.getp(pokemon.lastMove, "id")):
			if not (JS.truthy(JS.getp(moveSlot, "pp"))):
				battle.debug("Move out of PP")
				return false
	if (JS.getp(effect, "effectType") == "Ability"):
		battle.add("-start", pokemon, "Disable", JS.getp(pokemon.lastMove, "name"), ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-start", pokemon, "Disable", JS.getp(pokemon.lastMove, "name"))
	JS.setp(battle.effectState, "move", JS.getp(pokemon.lastMove, "id"))

func condition__on_end(battle, pokemon = null):
	battle.add("-end", pokemon, "Disable")

func condition__on_before_move(battle, attacker = null, defender = null, move = null):
	if ((not (((JS.getp(move, "isZ")) and (JS.getp(move, "isZOrMaxPowered"))))) and (JS.seq(JS.getp(move, "id"), JS.getp(battle.effectState, "move")))):
		battle.add("cant", attacker, "Disable", move)
		return false

func condition__on_disable_move(battle, pokemon = null):
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		if JS.seq(JS.getp(moveSlot, "id"), JS.getp(battle.effectState, "move")):
			pokemon.disableMove(JS.getp(moveSlot, "id"))

