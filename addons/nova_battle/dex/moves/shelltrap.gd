extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (shelltrap).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func priority_charge_callback(battle, pokemon = null):
	pokemon.addVolatile("shelltrap")

func on_try_move(battle, pokemon = null):
	if not (JS.truthy((null if JS.nullish(JS.getp(pokemon.volatiles, "shelltrap")) else JS.getp(JS.getp(pokemon.volatiles, "shelltrap"), "gotHit")))):
		battle.attrLastMove("[still]")
		battle.add("cant", pokemon, "Shell Trap", "Shell Trap")
		return JS.NULL

func condition__on_start(battle, pokemon = null):
	battle.add("-singleturn", pokemon, "move: Shell Trap")

func condition__on_hit(battle, pokemon = null, source = null, move = null):
	if ((not (pokemon.isAlly(source))) and ((JS.getp(move, "category") == "Physical"))):
		JS.setp(battle.effectState, "gotHit", true)
		var action = battle.queue.willMove(pokemon)
		if JS.truthy(action):
			battle.queue.prioritizeAction(action)

