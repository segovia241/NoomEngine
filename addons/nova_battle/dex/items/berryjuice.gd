extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (berryjuice).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_update(battle, pokemon = null):
	if (JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 2)):
		if ((JS.truthy(battle.runEvent("TryHeal", pokemon, JS.NULL, battle.effect, 20))) and (pokemon.useItem())):
			battle.heal(20)

