extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (weaknesspolicy).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if ((((not (JS.truthy(JS.getp(move, "damage")))) and (not (JS.truthy(JS.getp(move, "damageCallback")))))) and ((JS.to_num(JS.getp(target.getMoveHitData(move), "typeMod")) > 0))):
		target.useItem()

