extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (zerotohero).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_switch_out(battle, pokemon = null):
	if (not (pokemon.baseSpecies.baseSpecies == "Palafin")):
		return null
	if (not (pokemon.species.forme == "Hero")):
		pokemon.formeChange("Palafin-Hero", battle.effect, true)
		pokemon.heroMessageDisplayed = false

func on_switch_in(battle, pokemon = null):
	if (not (pokemon.baseSpecies.baseSpecies == "Palafin")):
		return null
	if ((not (pokemon.heroMessageDisplayed)) and ((pokemon.species.forme == "Hero"))):
		battle.add("-activate", pokemon, "ability: Zero to Hero")
		pokemon.heroMessageDisplayed = true

