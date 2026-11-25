extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (piercingdrill).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit_protect(battle, source = null, target = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")):
		JS.setp(target.getMoveHitData(move), "bypassProtect", battle.effect)
		return false

