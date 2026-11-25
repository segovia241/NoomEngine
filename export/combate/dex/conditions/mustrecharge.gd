extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (mustrecharge).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_before_move(battle, pokemon = null):
	battle.add("cant", pokemon, "recharge")
	pokemon.removeVolatile("mustrecharge")
	pokemon.removeVolatile("truant")
	return JS.NULL

func on_start(battle, pokemon = null):
	battle.add("-mustrecharge", pokemon)

