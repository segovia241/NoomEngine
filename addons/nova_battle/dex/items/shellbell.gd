extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (shellbell).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_move_secondary_self(battle, pokemon = null, target = null, move = null):
	if ((JS.truthy(JS.getp(move, "totalDamage"))) and (not (pokemon.forceSwitchFlag))):
		battle.heal(JS.div(JS.getp(move, "totalDamage"), 8), pokemon)

