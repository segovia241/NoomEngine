extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (bigpecks).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_boost(battle, boost = null, target = null, source = null, effect = null):
	if ((source) and (JS.seq(target, source))):
		return null
	if ((JS.truthy(JS.getp(boost, "def"))) and ((JS.to_num(JS.getp(boost, "def")) < 0))):
		JS.del(boost, "def")
		if ((not (JS.truthy(JS.getp((effect), "secondaries")))) and ((not JS.seq(JS.getp(effect, "id"), "octolock")))):
			battle.add("-fail", target, "unboost", "def", "[from] ability: Big Pecks", ("[of] " + JS.string(target)))

