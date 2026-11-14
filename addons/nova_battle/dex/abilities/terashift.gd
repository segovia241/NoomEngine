extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (terashift).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_switch_in(battle, pokemon = null):
	if (not (pokemon.baseSpecies.baseSpecies == "Terapagos")):
		return null
	if (not (pokemon.species.forme == "Terastal")):
		battle.add("-activate", pokemon, "ability: Tera Shift")
		pokemon.formeChange("Terapagos-Terastal", battle.effect, true)

