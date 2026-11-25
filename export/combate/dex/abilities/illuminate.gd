extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (illuminate).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_boost(battle, boost = null, target = null, source = null, effect = null):
	if ((source) and (JS.seq(target, source))):
		return null
	if ((JS.truthy(JS.getp(boost, "accuracy"))) and ((JS.to_num(JS.getp(boost, "accuracy")) < 0))):
		JS.del(boost, "accuracy")
		if not (JS.truthy(JS.getp((effect), "secondaries"))):
			battle.add("-fail", target, "unboost", "accuracy", "[from] ability: Illuminate", ("[of] " + JS.string(target)))

func on_modify_move(battle, move = null):
	JS.setp(move, "ignoreEvasion", true)

