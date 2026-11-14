extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (triage).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_priority(battle, priority = null, pokemon = null, target = null, move = null):
	if JS.truthy((null if JS.nullish(move) else JS.getp(JS.getp(move, "flags"), "heal"))):
		return (priority + 3)

