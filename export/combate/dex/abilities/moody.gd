extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (moody).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_residual(battle, pokemon = null):
	var stats = []
	var boost = {}
	var statPlus = null
	for _k1 in JS.keys(pokemon.boosts):
		statPlus = _k1
		if (((statPlus == "accuracy")) or ((statPlus == "evasion"))):
			continue
		if (JS.to_num(JS.getp(pokemon.boosts, statPlus)) < 6):
			stats.append(statPlus)
	var randomStat = (battle.sample(stats) if JS.truthy(stats.size()) else null)
	if randomStat:
		JS.setp(boost, randomStat, 2)
	stats = []
	var statMinus = null
	for _k2 in JS.keys(pokemon.boosts):
		statMinus = _k2
		if (((statMinus == "accuracy")) or ((statMinus == "evasion"))):
			continue
		if (((JS.to_num(JS.getp(pokemon.boosts, statMinus)) > -6)) and ((not JS.seq(statMinus, randomStat)))):
			stats.append(statMinus)
	randomStat = (battle.sample(stats) if JS.truthy(stats.size()) else null)
	if randomStat:
		JS.setp(boost, randomStat, -1)
	battle.boost(boost, pokemon, pokemon)

