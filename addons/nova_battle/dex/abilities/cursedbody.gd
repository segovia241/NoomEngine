extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (cursedbody).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if JS.truthy(JS.getp(source.volatiles, "disable")):
		return null
	if ((((not (JS.getp(move, "isMax"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "futuremove")))))) and ((not JS.seq(JS.getp(move, "id"), "struggle")))):
		if battle.randomChance(3, 10):
			source.addVolatile("disable", JS.getp(battle.effectState, "target"))

