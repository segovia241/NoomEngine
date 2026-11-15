extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (stall).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle):
	JS.setp(battle.effectState, "counter", 3)

func on_stall_move(battle, pokemon = null):
	var counter = (JS.getp(battle.effectState, "counter") if JS.truthy(JS.getp(battle.effectState, "counter")) else 1)
	battle.debug(("Success chance: " + JS.string(JS.round_(JS.div(100, counter))) + "%"))
	var success = battle.randomChance(1, counter)
	if not (success):
		JS.del(pokemon.volatiles, "stall")
	return success

func on_restart(battle):
	if (JS.to_num(JS.getp(battle.effectState, "counter")) < JS.to_num(JS.getp((battle.effect), "counterMax"))):
		JS.setp(battle.effectState, "counter", JS.to_num(JS.getp(battle.effectState, "counter")) * 3)
	JS.setp(battle.effectState, "duration", 2)

