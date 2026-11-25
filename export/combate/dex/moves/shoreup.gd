extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (shoreup).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, pokemon = null):
	var factor = 0.5
	if battle.field.isWeather("sandstorm"):
		factor = 0.667
	var success = (not not (JS.truthy(battle.heal(battle.modify(pokemon.maxhp, factor)))))
	if not (success):
		battle.add("-fail", pokemon, "heal")
		return battle.NOT_FAIL
	return success

