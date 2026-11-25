extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (topsyturvy).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null):
	var success = false
	var i = null
	for _k1 in JS.keys(target.boosts):
		i = _k1
		if JS.seq(JS.getp(target.boosts, i), 0):
			continue
		JS.setp(target.boosts, i, (-JS.to_num(JS.getp(target.boosts, i))))
		success = true
	if not (success):
		return false
	battle.add("-invertboost", target, "[from] move: Topsy-Turvy")

