extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (shedskin).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_residual(battle, pokemon = null):
	if ((((JS.truthy(pokemon.hp)) and (JS.truthy(pokemon.status)))) and (battle.randomChance(33, 100))):
		battle.debug("shed skin")
		battle.add("-activate", pokemon, "ability: Shed Skin")
		pokemon.cureStatus()

