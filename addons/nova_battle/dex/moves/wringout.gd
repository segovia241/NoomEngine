extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (wringout).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null, move = null):
	var hp = target.hp
	var maxHP = target.maxhp
	var _t1 = JS.floor_(JS.div(JS.floor_(JS.div(((((120 * ((100 * JS.floor_(JS.div((hp * 4096), maxHP))))) + 2048) - 1)), 4096)), 100))
	var bp = (_t1 if JS.truthy(_t1) else 1)
	battle.debug(("BP for " + JS.string(hp) + "/" + JS.string(maxHP) + " HP: " + JS.string(bp)))
	return bp

