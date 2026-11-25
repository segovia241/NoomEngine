extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (stealthrock).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_side_start(battle, side = null):
	battle.add("-sidestart", side, "move: Stealth Rock")

func condition__on_switch_in(battle, pokemon = null):
	if pokemon.hasItem("heavydutyboots"):
		return null
	var typeMod = JS.call_fn(battle.clampIntRange, battle, [pokemon.runEffectiveness(battle.dex.getActiveMove("stealthrock")), -6, 6])
	battle.damage(JS.div((pokemon.maxhp * (JS.num(pow(2, typeMod)))), 8))

