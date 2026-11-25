extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (guardswap).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null):
	var targetBoosts = {}
	var sourceBoosts = {}
	var defSpd = ["def", "spd"]
	var _it1 = defSpd
	var _i2 = 0
	while _i2 < _it1.size():
		var stat = _it1[_i2]
		_i2 += 1
		JS.setp(targetBoosts, stat, JS.getp(target.boosts, stat))
		JS.setp(sourceBoosts, stat, JS.getp(source.boosts, stat))
	source.setBoost(targetBoosts)
	target.setBoost(sourceBoosts)
	battle.add("-swapboost", source, target, "def, spd", "[from] move: Guard Swap")

