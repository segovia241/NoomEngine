extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (comatose).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	battle.add("-ability", pokemon, "Comatose")

func on_set_status(battle, status = null, target = null, source = null, effect = null):
	if (null if JS.nullish((effect)) else JS.getp((effect), "status")):
		battle.add("-immune", target, "[from] ability: Comatose")
	return false

