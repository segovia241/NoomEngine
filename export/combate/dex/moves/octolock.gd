extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (octolock).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_immunity(battle, target = null):
	return battle.dex.getImmunity("trapped", target)

func condition__on_start(battle, pokemon = null, source = null):
	battle.add("-start", pokemon, "move: Octolock", ("[of] " + JS.string(source)))

func condition__on_residual(battle, pokemon = null):
	var source = JS.getp(battle.effectState, "source")
	if ((JS.truthy(source)) and (((((not (JS.truthy(JS.getp(source, "isActive")))) or ((JS.to_num(JS.getp(source, "hp")) <= 0)))) or (not (JS.truthy(JS.getp(source, "activeTurns"))))))):
		JS.del(pokemon.volatiles, "octolock")
		battle.add("-end", pokemon, "Octolock", "[partiallytrapped]", "[silent]")
		return null
	battle.boost({"def": -1, "spd": -1}, pokemon, source, battle.dex.getActiveMove("octolock"))

func condition__on_trap_pokemon(battle, pokemon = null):
	if JS.truthy((null if JS.nullish(JS.getp(battle.effectState, "source")) else JS.getp(JS.getp(battle.effectState, "source"), "isActive"))):
		pokemon.tryTrap()

