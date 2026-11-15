extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (filter).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_source_modify_damage(battle, damage = null, source = null, target = null, move = null):
	if (JS.to_num(JS.getp(target.getMoveHitData(move), "typeMod")) > 0):
		battle.debug("Filter neutralize")
		return battle.chainModify(0.75)

