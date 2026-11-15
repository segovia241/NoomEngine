extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (competitive).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_each_boost(battle, boost = null, target = null, source = null, effect = null):
	if ((not (source)) or (target.isAlly(source))):
		return null
	var statsLowered = false
	var i = null
	for _k1 in JS.keys(boost):
		i = _k1
		if (JS.to_num(JS.getp(boost, i)) < 0):
			statsLowered = true
	if statsLowered:
		battle.boost({"spa": 2}, target, target, JS.NULL, false, true)

