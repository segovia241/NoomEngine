extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (stickyweb).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_side_start(battle, side = null):
	battle.add("-sidestart", side, "move: Sticky Web")

func condition__on_switch_in(battle, pokemon = null):
	if ((not (pokemon.isGrounded())) or (pokemon.hasItem("heavydutyboots"))):
		return null
	battle.add("-activate", pokemon, "move: Sticky Web")
	battle.boost({"spe": -1}, pokemon, JS.getp(pokemon.side.foe.active, 0), battle.dex.getActiveMove("stickyweb"))

