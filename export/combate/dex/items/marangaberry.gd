extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (marangaberry).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_move_secondary(battle, target = null, source = null, move = null):
	if (JS.getp(move, "category") == "Special"):
		target.eatItem()

func on_eat(battle, pokemon = null):
	battle.boost({"spd": 1})

