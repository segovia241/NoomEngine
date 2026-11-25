extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (takeheart).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, pokemon = null):
	var success = (not not (JS.truthy(battle.boost({"spa": 1, "spd": 1}))))
	return ((pokemon.cureStatus()) or (success))

