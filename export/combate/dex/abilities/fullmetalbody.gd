extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (fullmetalbody).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_boost(battle, boost = null, target = null, source = null, effect = null):
	if ((source) and (JS.seq(target, source))):
		return null
	var showMsg = false
	var i = null
	for _k1 in JS.keys(boost):
		i = _k1
		if (JS.to_num(JS.getp(boost, i)) < 0):
			JS.del(boost, i)
			showMsg = true
	if ((((showMsg) and (not (JS.truthy(JS.getp((effect), "secondaries")))))) and ((not JS.seq(JS.getp(effect, "id"), "octolock")))):
		battle.add("-fail", target, "unboost", "[from] ability: Full Metal Body", ("[of] " + JS.string(target)))

