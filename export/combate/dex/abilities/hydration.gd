extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (hydration).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_residual(battle, pokemon = null):
	if ((JS.truthy(pokemon.status)) and (JS.includes(["raindance", "primordialsea"], pokemon.effectiveWeather()))):
		battle.debug("hydration")
		battle.add("-activate", pokemon, "ability: Hydration")
		pokemon.cureStatus()

