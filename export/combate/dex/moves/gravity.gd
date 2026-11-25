extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (gravity).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__duration_callback(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-activate", source, "ability: Persistent", "[move] Gravity")
		return 7
	return 5

func condition__on_field_start(battle, target = null, source = null):
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-fieldstart", "move: Gravity", "[persistent]")
	else:
		battle.add("-fieldstart", "move: Gravity")
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		var applies = false
		if ((pokemon.removeVolatile("bounce")) or (pokemon.removeVolatile("fly"))):
			applies = true
			battle.queue.cancelMove(pokemon)
			pokemon.removeVolatile("twoturnmove")
		if JS.truthy(JS.getp(pokemon.volatiles, "skydrop")):
			applies = true
			battle.queue.cancelMove(pokemon)
			if JS.truthy(JS.getp(JS.getp(pokemon.volatiles, "skydrop"), "source")):
				battle.add("-end", JS.getp(JS.getp(pokemon.volatiles, "twoturnmove"), "source"), "Sky Drop", "[interrupt]")
			pokemon.removeVolatile("skydrop")
			pokemon.removeVolatile("twoturnmove")
		if JS.truthy(JS.getp(pokemon.volatiles, "magnetrise")):
			applies = true
			JS.del(pokemon.volatiles, "magnetrise")
		if JS.truthy(JS.getp(pokemon.volatiles, "telekinesis")):
			applies = true
			JS.del(pokemon.volatiles, "telekinesis")
		if applies:
			battle.add("-activate", pokemon, "move: Gravity")

func condition__on_modify_accuracy(battle, accuracy = null):
	if (not (JS.type_of(accuracy) == "number")):
		return null
	return battle.chainModify([6840, 4096])

func condition__on_disable_move(battle, pokemon = null):
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		if JS.truthy(JS.getp(JS.getp(battle.dex.moves.get_(JS.getp(moveSlot, "id")), "flags"), "gravity")):
			pokemon.disableMove(JS.getp(moveSlot, "id"))

func condition__on_before_move(battle, pokemon = null, target = null, move = null):
	if ((JS.truthy(JS.getp(JS.getp(move, "flags"), "gravity"))) and (not (JS.getp(move, "isZ")))):
		battle.add("cant", pokemon, "move: Gravity", move)
		return false

func condition__on_modify_move(battle, move = null, pokemon = null, target = null):
	if ((JS.truthy(JS.getp(JS.getp(move, "flags"), "gravity"))) and (not (JS.getp(move, "isZ")))):
		battle.add("cant", pokemon, "move: Gravity", move)
		return false

func condition__on_field_end(battle):
	battle.add("-fieldend", "move: Gravity")

