extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (arceus).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_type(battle, types = null, pokemon = null):
	if ((pokemon.transformed) or ((((not JS.seq(pokemon.ability, "multitype"))) and ((JS.to_num(battle.gen) >= 8))))):
		return types
	var type = "Normal"
	if JS.seq(pokemon.ability, "multitype"):
		type = JS.getp(pokemon.getItem(), "onPlate")
		if not (type):
			type = "Normal"
	return [type]

