extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (embodyaspectcornerstone).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	if (((((JS.getp(pokemon.baseSpecies, "name") == "Ogerpon-Cornerstone-Tera")) and (pokemon.terastallized))) and (not (JS.truthy(JS.getp(battle.effectState, "embodied"))))):
		JS.setp(battle.effectState, "embodied", true)
		battle.boost({"def": 1}, pokemon)

