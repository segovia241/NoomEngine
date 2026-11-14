extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (judgment).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_type(battle, move = null, pokemon = null):
	if pokemon.ignoringItem():
		return null
	var item = pokemon.getItem()
	if ((((JS.truthy(item.id)) and (item.onPlate))) and (not (item.zMove))):
		JS.setp(move, "type", item.onPlate)

