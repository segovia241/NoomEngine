extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (mountaineer).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damage(battle, damage = null, target = null, source = null, effect = null):
	if JS.seq((null if JS.nullish(effect) else JS.getp(effect, "id")), "stealthrock"):
		return false

func on_try_hit(battle, target = null, source = null, move = null):
	if (((JS.getp(move, "type") == "Rock")) and (not (JS.truthy(target.activeTurns)))):
		battle.add("-immune", target, "[from] ability: Mountaineer")
		return JS.NULL

