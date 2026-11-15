extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (acupressure).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null):
	var stats = []
	var stat = null
	for _k1 in JS.keys(target.boosts):
		stat = _k1
		if (JS.to_num(JS.getp(target.boosts, stat)) < 6):
			stats.append(stat)
	if JS.truthy(stats.size()):
		var randomStat = battle.sample(stats)
		var boost = {}
		JS.setp(boost, randomStat, 2)
		battle.boost(boost)
	else:
		return false

