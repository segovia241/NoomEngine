extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (lifeorb).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_damage(battle, damage = null, source = null, target = null, move = null):
	return battle.chainModify([5324, 4096])

func on_after_move_secondary_self(battle, source = null, target = null, move = null):
	if ((((((((source) and ((not JS.seq(source, target))))) and (JS.truthy(move)))) and ((not (JS.getp(move, "category") == "Status"))))) and (not (source.forceSwitchFlag))):
		battle.damage(JS.div(source.baseMaxhp, 10), source, source, battle.dex.items.get_("lifeorb"))

