extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (chilanberry).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_source_modify_damage(battle, damage = null, source = null, target = null, move = null):
	if (((JS.getp(move, "type") == "Normal")) and (((((not (JS.truthy(JS.getp(target.volatiles, "substitute")))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub"))))) or (((JS.getp(move, "infiltrates")) and ((JS.to_num(battle.gen) >= 6))))))):
		if target.eatItem():
			battle.debug("-50% reduction")
			battle.add("-enditem", target, battle.effect, "[weaken]")
			return battle.chainModify(0.5)

func on_eat(battle):
	pass

