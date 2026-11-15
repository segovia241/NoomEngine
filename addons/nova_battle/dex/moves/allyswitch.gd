extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (allyswitch).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_prepare_hit(battle, pokemon = null):
	return pokemon.addVolatile("allyswitch")

func on_hit(battle, pokemon = null):
	var success = true
	if (((not (battle.gameType == "doubles"))) and ((not (battle.gameType == "triples")))):
		success = false
	if ((JS.seq(pokemon.side.active.size(), 3)) and (JS.seq(pokemon.position, 1))):
		success = false
	var newPosition = (((pokemon.side.active.size() - 1) if JS.seq(pokemon.position, 0) else 0))
	if not (JS.getp(pokemon.side.active, newPosition)):
		success = false
	if JS.getp(pokemon.side.active, newPosition).fainted:
		success = false
	if not (success):
		battle.add("-fail", pokemon, "move: Ally Switch")
		battle.attrLastMove("[still]")
		return battle.NOT_FAIL
	battle.swapPosition(pokemon, newPosition, "[from] move: Ally Switch")

func condition__on_start(battle):
	JS.setp(battle.effectState, "counter", 3)

func condition__on_restart(battle, pokemon = null):
	var counter = (JS.getp(battle.effectState, "counter") if JS.truthy(JS.getp(battle.effectState, "counter")) else 1)
	battle.debug(("Ally Switch success chance: " + JS.string(JS.round_(JS.div(100, counter))) + "%"))
	var success = battle.randomChance(1, counter)
	if not (success):
		JS.del(pokemon.volatiles, "allyswitch")
		return false
	if (JS.to_num(JS.getp(battle.effectState, "counter")) < JS.to_num(JS.getp((battle.effect), "counterMax"))):
		JS.setp(battle.effectState, "counter", JS.to_num(JS.getp(battle.effectState, "counter")) * 3)
	JS.setp(battle.effectState, "duration", 2)

