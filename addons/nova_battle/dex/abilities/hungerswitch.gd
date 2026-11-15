extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (hungerswitch).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_residual(battle, pokemon = null):
	if (((not (JS.getp(pokemon.species, "baseSpecies") == "Morpeko"))) or (pokemon.terastallized)):
		return null
	var targetForme = ("Morpeko-Hangry" if (JS.getp(pokemon.species, "name") == "Morpeko") else "Morpeko")
	pokemon.formeChange(targetForme)

