extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (neuroforce).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_damage(battle, damage = null, source = null, target = null, move = null):
	if ((JS.truthy(move)) and ((JS.to_num(JS.getp(target.getMoveHitData(move), "typeMod")) > 0))):
		return battle.chainModify([5120, 4096])

