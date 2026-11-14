extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (rockyhelmet).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if battle.checkMoveMakesContact(move, source, target):
		battle.damage(JS.div(source.baseMaxhp, 6), source, target)

