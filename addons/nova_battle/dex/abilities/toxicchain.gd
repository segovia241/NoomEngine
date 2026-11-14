extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (toxicchain).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_source_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if ((target.hasAbility("shielddust")) or (target.hasItem("covertcloak"))):
		return null
	if battle.randomChance(3, 10):
		target.trySetStatus("tox", source)

