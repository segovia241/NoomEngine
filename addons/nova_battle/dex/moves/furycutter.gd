extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (furycutter).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null, move = null):
	if ((not (JS.truthy(JS.getp(pokemon.volatiles, "furycutter")))) or (JS.seq(JS.getp(move, "hit"), 1))):
		pokemon.addVolatile("furycutter")
	var bp = JS.call_fn(battle.clampIntRange, battle, [(JS.getp(move, "basePower") * JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "furycutter"), "multiplier"))), 1, 160])
	battle.debug(("BP: " + JS.string(bp)))
	return bp

func condition__on_start(battle):
	JS.setp(battle.effectState, "multiplier", 1)

func condition__on_restart(battle):
	if (JS.to_num(JS.getp(battle.effectState, "multiplier")) < 4):
		JS.setp(battle.effectState, "multiplier", JS.lshift(JS.getp(battle.effectState, "multiplier"), 1))
	JS.setp(battle.effectState, "duration", 2)

