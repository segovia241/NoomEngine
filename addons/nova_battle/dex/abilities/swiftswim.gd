extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (swiftswim).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_spe(battle, spe = null, pokemon = null):
	if JS.includes(["raindance", "primordialsea"], pokemon.effectiveWeather()):
		return battle.chainModify(2)

