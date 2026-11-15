extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (lightball).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_atk(battle, atk = null, pokemon = null):
	if (JS.getp(pokemon.baseSpecies, "baseSpecies") == "Pikachu"):
		return battle.chainModify(2)

func on_modify_sp_a(battle, spa = null, pokemon = null):
	if (JS.getp(pokemon.baseSpecies, "baseSpecies") == "Pikachu"):
		return battle.chainModify(2)

