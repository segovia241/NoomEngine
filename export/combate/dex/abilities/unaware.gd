extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (unaware).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_any_modify_boost(battle, boosts = null, pokemon = null):
	var unawareUser = JS.getp(battle.effectState, "target")
	if JS.seq(unawareUser, pokemon):
		return null
	if ((JS.seq(unawareUser, battle.activePokemon)) and (JS.seq(pokemon, battle.activeTarget))):
		JS.setp(boosts, "def", 0)
		JS.setp(boosts, "spd", 0)
		JS.setp(boosts, "evasion", 0)
	if ((JS.seq(pokemon, battle.activePokemon)) and (JS.seq(unawareUser, battle.activeTarget))):
		JS.setp(boosts, "atk", 0)
		JS.setp(boosts, "def", 0)
		JS.setp(boosts, "spa", 0)
		JS.setp(boosts, "accuracy", 0)

