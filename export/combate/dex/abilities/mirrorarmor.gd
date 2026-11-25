extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (mirrorarmor).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_boost(battle, boost = null, target = null, source = null, effect = null):
	if ((((((not (source)) or (JS.seq(target, source)))) or (not (JS.truthy(boost))))) or ((JS.getp(effect, "name") == "Mirror Armor"))):
		return null
	var b = null
	for _k1 in JS.keys(boost):
		b = _k1
		if (JS.to_num(JS.getp(boost, b)) < 0):
			if JS.seq(JS.getp(target.boosts, b), -6):
				continue
			var negativeBoost = {}
			JS.setp(negativeBoost, b, JS.getp(boost, b))
			JS.del(boost, b)
			if JS.truthy(source.hp):
				battle.add("-ability", target, "Mirror Armor")
				battle.boost(negativeBoost, source, target, JS.NULL, true)

