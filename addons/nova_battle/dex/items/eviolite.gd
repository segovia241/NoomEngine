extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (eviolite).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_def(battle, def = null, pokemon = null):
	if JS.getp(pokemon.baseSpecies, "nfe"):
		return battle.chainModify(1.5)

func on_modify_sp_d(battle, spd = null, pokemon = null):
	if JS.getp(pokemon.baseSpecies, "nfe"):
		return battle.chainModify(1.5)

