extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (quickclaw).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_fractional_priority(battle, priority = null, pokemon = null, target = null, move = null):
	if (((JS.getp(move, "category") == "Status")) and (pokemon.hasAbility("myceliummight"))):
		return null
	if (((priority <= 0)) and (battle.randomChance(1, 5))):
		battle.add("-activate", pokemon, "item: Quick Claw")
		return 0.1

