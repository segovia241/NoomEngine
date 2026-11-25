extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (stuffcheeks).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_disable_move(battle, pokemon = null):
	if not (JS.getp(pokemon.getItem(), "isBerry")):
		pokemon.disableMove("stuffcheeks")

func on_try(battle, source = null):
	return JS.getp(source.getItem(), "isBerry")

func on_hit(battle, pokemon = null):
	if not (JS.truthy(battle.boost({"def": 2}))):
		return JS.NULL
	pokemon.eatItem(true)

