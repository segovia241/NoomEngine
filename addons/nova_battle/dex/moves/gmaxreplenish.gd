extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (gmaxreplenish).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func self__on_hit(battle, source = null):
	if battle.randomChance(1, 2):
		return null
	var _it1 = source.alliesAndSelf()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if JS.truthy(pokemon.item):
			continue
		if ((JS.truthy(pokemon.lastItem)) and (JS.getp(battle.dex.items.get_(pokemon.lastItem), "isBerry"))):
			var item = pokemon.lastItem
			pokemon.lastItem = ""
			battle.add("-item", pokemon, battle.dex.items.get_(item), "[from] move: G-Max Replenish")
			pokemon.setItem(item)

