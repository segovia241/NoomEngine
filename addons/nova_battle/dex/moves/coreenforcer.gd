extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (coreenforcer).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null):
	if JS.truthy(JS.getp(JS.getp(target.getAbility(), "flags"), "cantsuppress")):
		return null
	if ((target.newlySwitched) or (JS.truthy(battle.queue.willMove(target)))):
		return null
	target.addVolatile("gastroacid")

func on_after_sub_damage(battle, damage = null, target = null):
	if JS.truthy(JS.getp(JS.getp(target.getAbility(), "flags"), "cantsuppress")):
		return null
	if ((target.newlySwitched) or (JS.truthy(battle.queue.willMove(target)))):
		return null
	target.addVolatile("gastroacid")

