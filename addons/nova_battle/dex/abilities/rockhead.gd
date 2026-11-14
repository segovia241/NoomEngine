extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (rockhead).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damage(battle, damage = null, target = null, source = null, effect = null):
	if JS.seq(JS.getp(effect, "id"), "recoil"):
		if not (JS.truthy(battle.activeMove)):
			JS.throw_error(JS.string("Battle.activeMove is null"))
			return null
		if (not JS.seq(JS.getp(battle.activeMove, "id"), "struggle")):
			return JS.NULL

