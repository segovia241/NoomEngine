extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (ingrain).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, pokemon = null):
	battle.add("-start", pokemon, "move: Ingrain")

func condition__on_residual(battle, pokemon = null):
	battle.heal(JS.div(pokemon.baseMaxhp, 16))

func condition__on_trap_pokemon(battle, pokemon = null):
	pokemon.tryTrap()

func condition__on_drag_out(battle, pokemon = null):
	battle.add("-activate", pokemon, "move: Ingrain")
	return JS.NULL

