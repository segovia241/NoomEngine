extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (torment).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, pokemon = null, source = null, effect = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "dynamax")):
		JS.del(pokemon.volatiles, "torment")
		return false
	if JS.seq((null if JS.nullish(effect) else JS.getp(effect, "id")), "gmaxmeltdown"):
		JS.setp(battle.effectState, "duration", 3)
	battle.add("-start", pokemon, "Torment")

func condition__on_end(battle, pokemon = null):
	battle.add("-end", pokemon, "Torment")

func condition__on_disable_move(battle, pokemon = null):
	if ((JS.truthy(pokemon.lastMove)) and ((not JS.seq(JS.getp(pokemon.lastMove, "id"), "struggle")))):
		pokemon.disableMove(JS.getp(pokemon.lastMove, "id"))

