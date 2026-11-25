extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (rage).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, pokemon = null):
	battle.add("-singlemove", pokemon, "Rage")

func condition__on_hit(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and ((not (JS.getp(move, "category") == "Status")))):
		battle.boost({"atk": 1})

func condition__on_before_move(battle, pokemon = null):
	battle.debug("removing Rage before attack")
	pokemon.removeVolatile("rage")

