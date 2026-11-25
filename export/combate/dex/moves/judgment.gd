extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (judgment).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_type(battle, move = null, pokemon = null):
	if pokemon.ignoringItem():
		return null
	var item = pokemon.getItem()
	if ((((JS.truthy(JS.getp(item, "id"))) and (JS.getp(item, "onPlate")))) and (not (JS.getp(item, "zMove")))):
		JS.setp(move, "type", JS.getp(item, "onPlate"))

