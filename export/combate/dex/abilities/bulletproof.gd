extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (bulletproof).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, pokemon = null, target = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "bullet")):
		battle.add("-immune", pokemon, "[from] ability: Bulletproof")
		return JS.NULL

