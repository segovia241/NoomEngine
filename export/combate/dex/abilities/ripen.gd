extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (ripen).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_heal(battle, damage = null, target = null, source = null, effect = null):
	if not (JS.truthy(effect)):
		return null
	if (((JS.getp(effect, "name") == "Berry Juice")) or ((JS.getp(effect, "name") == "Leftovers"))):
		battle.add("-activate", target, "ability: Ripen")
	if JS.getp((effect), "isBerry"):
		return battle.chainModify(2)

func on_change_boost(battle, boost = null, target = null, source = null, effect = null):
	if ((JS.truthy(effect)) and (JS.getp((effect), "isBerry"))):
		var b = null
		for _k1 in JS.keys(boost):
			b = _k1
			JS.setp(boost, b, JS.to_num(JS.getp(boost, b)) * 2)

func on_source_modify_damage(battle, damage = null, source = null, target = null, move = null):
	if JS.truthy(JS.getp(target.abilityState, "berryWeaken")):
		JS.setp(target.abilityState, "berryWeaken", false)
		return battle.chainModify(0.5)

func on_try_eat_item(battle, item = null, pokemon = null):
	battle.add("-activate", pokemon, "ability: Ripen")

func on_eat_item(battle, item = null, pokemon = null):
	var weakenBerries = ["Babiri Berry", "Charti Berry", "Chilan Berry", "Chople Berry", "Coba Berry", "Colbur Berry", "Haban Berry", "Kasib Berry", "Kebia Berry", "Occa Berry", "Passho Berry", "Payapa Berry", "Rindo Berry", "Roseli Berry", "Shuca Berry", "Tanga Berry", "Wacan Berry", "Yache Berry"]
	JS.setp(pokemon.abilityState, "berryWeaken", JS.includes(weakenBerries, JS.getp(item, "name")))

