extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (odorsleuth).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null):
	if JS.truthy(JS.getp(target.volatiles, "miracleeye")):
		return false

