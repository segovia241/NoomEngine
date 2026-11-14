extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (gorillatactics).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	JS.setp(pokemon.abilityState, "choiceLock", "")

func on_before_move(battle, pokemon = null, target = null, move = null):
	if ((JS.getp(move, "isZOrMaxPowered")) or (JS.seq(JS.getp(move, "id"), "struggle"))):
		return null
	if ((JS.truthy(JS.getp(pokemon.abilityState, "choiceLock"))) and ((not JS.seq(JS.getp(pokemon.abilityState, "choiceLock"), JS.getp(move, "id"))))):
		battle.addMove("move", pokemon, JS.getp(move, "name"))
		battle.attrLastMove("[still]")
		battle.debug("Disabled by Gorilla Tactics")
		battle.add("-fail", pokemon)
		return false

func on_modify_move(battle, move = null, pokemon = null):
	if ((((JS.truthy(JS.getp(pokemon.abilityState, "choiceLock"))) or (JS.getp(move, "isZOrMaxPowered")))) or (JS.seq(JS.getp(move, "id"), "struggle"))):
		return null
	JS.setp(pokemon.abilityState, "choiceLock", JS.getp(move, "id"))

func on_modify_atk(battle, atk = null, pokemon = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "dynamax")):
		return null
	battle.debug("Gorilla Tactics Atk Boost")
	return battle.chainModify(1.5)

func on_disable_move(battle, pokemon = null):
	if not (JS.truthy(JS.getp(pokemon.abilityState, "choiceLock"))):
		return null
	if JS.truthy(JS.getp(pokemon.volatiles, "dynamax")):
		return null
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		if (not JS.seq(JS.getp(moveSlot, "id"), JS.getp(pokemon.abilityState, "choiceLock"))):
			pokemon.disableMove(JS.getp(moveSlot, "id"), false, JS.getp(battle.effectState, "sourceEffect"))

func on_end(battle, pokemon = null):
	JS.setp(JS.getp(pokemon, "abilityState"), "choiceLock", "")

