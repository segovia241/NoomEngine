extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (speedboost).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_residual(battle, pokemon = null):
	if JS.truthy(pokemon.activeTurns):
		battle.boost({"spe": 1})

