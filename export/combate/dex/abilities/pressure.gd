extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (pressure).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	battle.add("-ability", pokemon, "Pressure")

func on_deduct_pp(battle, target = null, source = null):
	if target.isAlly(source):
		return null
	return 1

