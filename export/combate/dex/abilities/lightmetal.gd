extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (lightmetal).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_weight(battle, weighthg = null):
	return JS.call_fn(battle.trunc, battle, [JS.div(weighthg, 2)])

