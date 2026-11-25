extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (sandrush).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_spe(battle, spe = null, pokemon = null):
	if battle.field.isWeather("sandstorm"):
		return battle.chainModify(2)

func on_immunity(battle, type = null, pokemon = null):
	if (type == "sandstorm"):
		return false

