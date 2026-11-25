extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (lunarblessing).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, pokemon = null):
	var success = (not not (JS.truthy(battle.heal(battle.modify(pokemon.maxhp, 0.25)))))
	return ((pokemon.cureStatus()) or (success))

