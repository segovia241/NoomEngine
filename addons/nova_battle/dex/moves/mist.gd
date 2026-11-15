extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (mist).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_try_boost(battle, boost = null, target = null, source = null, effect = null):
	if (((((JS.getp(effect, "effectType") == "Move")) and (JS.getp(effect, "infiltrates")))) and (not (target.isAlly(source)))):
		return null
	if ((source) and ((not JS.seq(target, source)))):
		var showMsg = false
		var i = null
		for _k1 in JS.keys(boost):
			i = _k1
			if (JS.to_num(JS.getp(boost, i)) < 0):
				JS.del(boost, i)
				showMsg = true
		if ((showMsg) and (not (JS.truthy(JS.getp((effect), "secondaries"))))):
			battle.add("-activate", target, "move: Mist")

func condition__on_side_start(battle, side = null):
	battle.add("-sidestart", side, "Mist")

func condition__on_side_end(battle, side = null):
	battle.add("-sideend", side, "Mist")

