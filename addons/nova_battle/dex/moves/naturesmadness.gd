extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (naturesmadness).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func damage_callback(battle, pokemon = null, target = null):
	return JS.call_fn(battle.clampIntRange, battle, [JS.floor_(JS.div(target.getUndynamaxedHP(), 2)), 1])

