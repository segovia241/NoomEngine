extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (psywave).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func damage_callback(battle, pokemon = null):
	return JS.div(((battle.random(50, 151) * pokemon.level)), 100)

