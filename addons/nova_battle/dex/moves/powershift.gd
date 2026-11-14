extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (powershift).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, pokemon = null):
	battle.add("-start", pokemon, "Power Shift")
	var newatk = JS.getp(pokemon.storedStats, "def")
	var newdef = JS.getp(pokemon.storedStats, "atk")
	JS.setp(pokemon.storedStats, "atk", newatk)
	JS.setp(pokemon.storedStats, "def", newdef)

func condition__on_copy(battle, pokemon = null):
	var newatk = JS.getp(pokemon.storedStats, "def")
	var newdef = JS.getp(pokemon.storedStats, "atk")
	JS.setp(pokemon.storedStats, "atk", newatk)
	JS.setp(pokemon.storedStats, "def", newdef)

func condition__on_end(battle, pokemon = null):
	battle.add("-end", pokemon, "Power Shift")
	var newatk = JS.getp(pokemon.storedStats, "def")
	var newdef = JS.getp(pokemon.storedStats, "atk")
	JS.setp(pokemon.storedStats, "atk", newatk)
	JS.setp(pokemon.storedStats, "def", newdef)

func condition__on_restart(battle, pokemon = null):
	pokemon.removeVolatile("Power Shift")

