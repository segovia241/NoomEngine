extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (soundproof).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "sound")))):
		battle.add("-immune", target, "[from] ability: Soundproof")
		return JS.NULL

func on_ally_try_hit_side(battle, target = null, source = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "sound")):
		battle.add("-immune", JS.getp(battle.effectState, "target"), "[from] ability: Soundproof")

