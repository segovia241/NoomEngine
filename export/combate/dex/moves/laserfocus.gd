extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (laserfocus).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, pokemon = null, source = null, effect = null):
	if ((JS.truthy(effect)) and (JS.includes(["costar", "imposter", "psychup", "transform"], JS.getp(effect, "id")))):
		battle.add("-start", pokemon, "move: Laser Focus", "[silent]")
	else:
		battle.add("-start", pokemon, "move: Laser Focus")

func condition__on_restart(battle, pokemon = null):
	JS.setp(battle.effectState, "duration", 2)
	battle.add("-start", pokemon, "move: Laser Focus")

func condition__on_modify_crit_ratio(battle, critRatio = null):
	return 5

func condition__on_end(battle, pokemon = null):
	battle.add("-end", pokemon, "move: Laser Focus", "[silent]")

