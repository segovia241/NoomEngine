extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (harvest).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_residual(battle, pokemon = null):
	if ((battle.field.isWeather(["sunnyday", "desolateland"])) or (battle.randomChance(1, 2))):
		if ((((JS.truthy(pokemon.hp)) and (not (JS.truthy(pokemon.item))))) and (JS.getp(battle.dex.items.get_(pokemon.lastItem), "isBerry"))):
			pokemon.setItem(pokemon.lastItem)
			pokemon.lastItem = ""
			battle.add("-item", pokemon, pokemon.getItem(), "[from] ability: Harvest")

