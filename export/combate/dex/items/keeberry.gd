extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (keeberry).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_move_secondary(battle, target = null, source = null, move = null):
	if (JS.getp(move, "category") == "Physical"):
		if ((JS.seq(JS.getp(move, "id"), "present")) and (JS.truthy(JS.getp(move, "heal")))):
			return null
		target.eatItem()

func on_eat(battle, pokemon = null):
	battle.boost({"def": 1})

