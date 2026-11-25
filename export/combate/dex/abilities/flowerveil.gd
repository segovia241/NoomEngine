extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (flowerveil).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_ally_try_boost(battle, boost = null, target = null, source = null, effect = null):
	if ((((source) and (JS.seq(target, source)))) or (not (target.hasType("Grass")))):
		return null
	var showMsg = false
	var i = null
	for _k1 in JS.keys(boost):
		i = _k1
		if (JS.to_num(JS.getp(boost, i)) < 0):
			JS.del(boost, i)
			showMsg = true
	if ((showMsg) and (not (JS.truthy(JS.getp((effect), "secondaries"))))):
		var effectHolder = JS.getp(battle.effectState, "target")
		battle.add("-block", target, "ability: Flower Veil", ("[of] " + JS.string(effectHolder)))

func on_ally_set_status(battle, status = null, target = null, source = null, effect = null):
	if ((((((((target.hasType("Grass")) and (source))) and ((not JS.seq(target, source))))) and (JS.truthy(effect)))) and ((not JS.seq(JS.getp(effect, "id"), "yawn")))):
		battle.debug("interrupting setStatus with Flower Veil")
		if (((JS.getp(effect, "name") == "Synchronize")) or ((((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(effect, "secondaries"))))))):
			var effectHolder = JS.getp(battle.effectState, "target")
			battle.add("-block", target, "ability: Flower Veil", ("[of] " + JS.string(effectHolder)))
		return JS.NULL

func on_ally_try_add_volatile(battle, status = null, target = null):
	if ((target.hasType("Grass")) and (JS.seq(JS.getp(status, "id"), "yawn"))):
		battle.debug("Flower Veil blocking yawn")
		var effectHolder = JS.getp(battle.effectState, "target")
		battle.add("-block", target, "ability: Flower Veil", ("[of] " + JS.string(effectHolder)))
		return JS.NULL

