extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (incinerate).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, pokemon = null, source = null):
	var item = pokemon.getItem()
	if ((((JS.getp(item, "isBerry")) or (JS.getp(item, "isGem")))) and (pokemon.takeItem(source))):
		battle.add("-enditem", pokemon, JS.getp(item, "name"), "[from] move: Incinerate")

