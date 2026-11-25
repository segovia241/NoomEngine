extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (quickdraw).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_fractional_priority(battle, priority = null, pokemon = null, target = null, move = null):
	if (((not (JS.getp(move, "category") == "Status"))) and (battle.randomChance(3, 10))):
		battle.add("-activate", pokemon, "ability: Quick Draw")
		return 0.1

