extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (roughskin).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if battle.checkMoveMakesContact(move, source, target, true):
		battle.damage(JS.div(source.baseMaxhp, 8), source, target)

