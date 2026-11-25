extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (heartswap).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null):
	var targetBoosts = {}
	var sourceBoosts = {}
	var i = null
	for _k1 in JS.keys(target.boosts):
		i = _k1
		JS.setp(targetBoosts, i, JS.getp(target.boosts, i))
		JS.setp(sourceBoosts, i, JS.getp(source.boosts, i))
	target.setBoost(sourceBoosts)
	source.setBoost(targetBoosts)
	battle.add("-swapboost", source, target, "[from] move: Heart Swap")

