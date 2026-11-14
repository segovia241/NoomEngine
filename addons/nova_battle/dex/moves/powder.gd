extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (powder).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, target = null):
	battle.add("-singleturn", target, "Powder")

func condition__on_try_move(battle, pokemon = null, target = null, move = null):
	if (JS.getp(move, "type") == "Fire"):
		battle.add("-activate", pokemon, "move: Powder", ("[move] " + JS.getp(move, "name")))
		battle.damage(JS.call_fn(battle.clampIntRange, battle, [JS.round_(JS.div(pokemon.maxhp, 4)), 1]))
		battle.attrLastMove("[still]")
		return false

