extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (powerherb).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_charge_move(battle, pokemon = null, target = null, move = null):
	if pokemon.useItem():
		battle.debug(("power herb - remove charge turn for " + JS.string(JS.getp(move, "id"))))
		battle.attrLastMove("[still]")
		battle.addMove("-anim", pokemon, JS.getp(move, "name"), target)
		return false

