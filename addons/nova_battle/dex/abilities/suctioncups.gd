extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (suctioncups).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_drag_out(battle, pokemon = null):
	battle.add("-activate", pokemon, "ability: Suction Cups")
	return JS.NULL

