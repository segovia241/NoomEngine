extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (starfberry).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_update(battle, pokemon = null):
	if (((JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 4))) or ((((((JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 2))) and (pokemon.hasAbility("gluttony")))) and (JS.truthy(JS.getp(pokemon.abilityState, "gluttony")))))):
		pokemon.eatItem()

func on_eat(battle, pokemon = null):
	var stats = []
	var stat = null
	for _k1 in JS.keys(pokemon.boosts):
		stat = _k1
		if (((((not (stat == "accuracy"))) and ((not (stat == "evasion"))))) and ((JS.to_num(JS.getp(pokemon.boosts, stat)) < 6))):
			stats.append(stat)
	if JS.truthy(stats.size()):
		var randomStat = battle.sample(stats)
		var boost = {}
		JS.setp(boost, randomStat, 2)
		battle.boost(boost)

