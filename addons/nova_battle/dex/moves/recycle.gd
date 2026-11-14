extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (recycle).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, pokemon = null, source = null, move = null):
	if ((JS.truthy(pokemon.item)) or (not (JS.truthy(pokemon.lastItem)))):
		return false
	var item = pokemon.lastItem
	pokemon.lastItem = ""
	battle.add("-item", pokemon, battle.dex.items.get_(item), "[from] move: Recycle")
	pokemon.setItem(item, source, move)

