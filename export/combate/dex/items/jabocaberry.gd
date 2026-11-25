extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (jabocaberry).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if (((((((JS.getp(move, "category") == "Physical")) and (JS.truthy(source.hp)))) and (source.isActive))) and (not (source.hasAbility("magicguard")))):
		if target.eatItem():
			battle.damage(JS.div(source.baseMaxhp, ((4 if target.hasAbility("ripen") else 8))), source, target)

func on_eat(battle):
	pass

