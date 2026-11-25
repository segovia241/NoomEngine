extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (skilllink).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_move(battle, move = null):
	if ((((JS.truthy(JS.getp(move, "multihit"))) and ((JS.getp(move, "multihit") is Array)))) and (JS.truthy(JS.getp(move, "multihit").size()))):
		JS.setp(move, "multihit", JS.getp(JS.getp(move, "multihit"), 1))
	if JS.getp(move, "multiaccuracy"):
		JS.del(move, "multiaccuracy")

