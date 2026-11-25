extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (magmaarmor).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_update(battle, pokemon = null):
	if JS.seq(pokemon.status, "frz"):
		battle.add("-activate", pokemon, "ability: Magma Armor")
		pokemon.cureStatus()

func on_immunity(battle, type = null, pokemon = null):
	if (type == "frz"):
		return false

