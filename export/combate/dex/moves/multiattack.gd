extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (multiattack).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_type(battle, move = null, pokemon = null):
	if pokemon.ignoringItem():
		return null
	JS.setp(move, "type", battle.runEvent("Memory", pokemon, JS.NULL, move, "Normal"))

