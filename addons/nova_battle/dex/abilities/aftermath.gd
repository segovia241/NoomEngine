extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (aftermath).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if ((not (JS.truthy(target.hp))) and (battle.checkMoveMakesContact(move, source, target, true))):
		battle.damage(JS.div(source.baseMaxhp, 4), source, target)

