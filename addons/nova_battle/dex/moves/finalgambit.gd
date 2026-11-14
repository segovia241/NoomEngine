extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (finalgambit).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func damage_callback(battle, pokemon = null):
	var damage = pokemon.hp
	pokemon.faint()
	return damage

