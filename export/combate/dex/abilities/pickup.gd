extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (pickup).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_residual(battle, pokemon = null):
	if JS.truthy(pokemon.item):
		return null
	var _f2 = func(target = null):
		var _t1 = (target.usedItemThisTurn if JS.truthy(target.lastItem) else target.lastItem)
		return ((pokemon.isAdjacent(target) if (_t1) else _t1))
	var pickupTargets = JS.filter(battle.getAllActive(), _f2)
	if not (JS.truthy(pickupTargets.size())):
		return null
	var randomTarget = battle.sample(pickupTargets)
	var item = randomTarget.lastItem
	randomTarget.lastItem = ""
	battle.add("-item", pokemon, battle.dex.items.get_(item), "[from] ability: Pickup")
	pokemon.setItem(item)

