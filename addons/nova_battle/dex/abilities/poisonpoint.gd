extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (poisonpoint).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if battle.checkMoveMakesContact(move, source, target):
		if battle.randomChance(3, 10):
			source.trySetStatus("psn", target)

