extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (silvally).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_type(battle, types = null, pokemon = null):
	if ((pokemon.transformed) or ((((not JS.seq(pokemon.ability, "rkssystem"))) and ((battle.gen >= 8))))):
		return types
	var type = "Normal"
	if JS.seq(pokemon.ability, "rkssystem"):
		type = pokemon.getItem().onMemory
		if not (type):
			type = "Normal"
	return [type]

