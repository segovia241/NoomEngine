extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (nightmare).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, pokemon = null):
	if (((not JS.seq(pokemon.status, "slp"))) and (not (pokemon.hasAbility("comatose")))):
		return false
	battle.add("-start", pokemon, "Nightmare")

func condition__on_residual(battle, pokemon = null):
	battle.damage(JS.div(pokemon.baseMaxhp, 4))

