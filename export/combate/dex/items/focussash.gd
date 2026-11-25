extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (focussash).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damage(battle, damage = null, target = null, source = null, effect = null):
	if ((((JS.seq(target.hp, target.maxhp)) and ((damage >= JS.to_num(target.hp))))) and (((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move"))):
		if target.useItem():
			return (target.hp - 1)

