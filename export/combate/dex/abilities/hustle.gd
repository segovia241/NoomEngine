extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (hustle).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_atk(battle, atk = null):
	return battle.modify(atk, 1.5)

func on_source_modify_accuracy(battle, accuracy = null, target = null, source = null, move = null):
	if (((JS.getp(move, "category") == "Physical")) and ((JS.type_of(accuracy) == "number"))):
		return battle.chainModify([3277, 4096])

