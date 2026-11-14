extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (revivalblessing).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, source = null):
	var _f1 = func(ally = null):
		return ally.fainted
	if not (JS.truthy(JS.filter(source.side.pokemon, _f1).size())):
		return false

