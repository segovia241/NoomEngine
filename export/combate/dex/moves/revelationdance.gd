extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (revelationdance).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_type(battle, move = null, pokemon = null):
	var types = pokemon.getTypes()
	var type = JS.getp(types, 0)
	if (type == "Bird"):
		type = "???"
	if (((type == "???")) and (JS.getp(types, 1))):
		type = JS.getp(types, 1)
	JS.setp(move, "type", type)

