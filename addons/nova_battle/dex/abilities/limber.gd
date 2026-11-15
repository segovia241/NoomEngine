extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (limber).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_update(battle, pokemon = null):
	if JS.seq(pokemon.status, "par"):
		battle.add("-activate", pokemon, "ability: Limber")
		pokemon.cureStatus()

func on_set_status(battle, status = null, target = null, source = null, effect = null):
	if (not JS.seq(JS.getp(status, "id"), "par")):
		return null
	if (null if JS.nullish((effect)) else JS.getp((effect), "status")):
		battle.add("-immune", target, "[from] ability: Limber")
	return false

