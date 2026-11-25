extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (noretreat).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null, target = null, move = null):
	if JS.truthy(JS.getp(source.volatiles, "noretreat")):
		return false

func condition__on_start(battle, pokemon = null):
	if not (JS.truthy(pokemon.addVolatile("trapped"))):
		return false
	battle.add("-start", pokemon, "move: No Retreat")

