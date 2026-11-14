extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (gmaxsnooze).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null):
	if ((JS.truthy(target.status)) or (not (target.runStatusImmunity("slp")))):
		return null
	if battle.randomChance(1, 2):
		return null
	target.addVolatile("yawn")

func on_after_sub_damage(battle, damage = null, target = null):
	if ((JS.truthy(target.status)) or (not (target.runStatusImmunity("slp")))):
		return null
	if battle.randomChance(1, 2):
		return null
	target.addVolatile("yawn")

