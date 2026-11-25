extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (hypercutter).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_boost(battle, boost = null, target = null, source = null, effect = null):
	if ((source) and (JS.seq(target, source))):
		return null
	if ((JS.truthy(JS.getp(boost, "atk"))) and ((JS.to_num(JS.getp(boost, "atk")) < 0))):
		JS.del(boost, "atk")
		if not (JS.truthy(JS.getp((effect), "secondaries"))):
			battle.add("-fail", target, "unboost", "atk", "[from] ability: Hyper Cutter", ("[of] " + JS.string(target)))

