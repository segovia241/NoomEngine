extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (foresight).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null):
	if JS.truthy(JS.getp(target.volatiles, "miracleeye")):
		return false

func condition__on_start(battle, pokemon = null):
	battle.add("-start", pokemon, "Foresight")

func condition__on_negate_immunity(battle, pokemon = null, type = null):
	if ((pokemon.hasType("Ghost")) and (JS.includes(["Normal", "Fighting"], type))):
		return false

func condition__on_modify_boost(battle, boosts = null):
	if ((JS.truthy(JS.getp(boosts, "evasion"))) and ((JS.to_num(JS.getp(boosts, "evasion")) > 0))):
		JS.setp(boosts, "evasion", 0)

