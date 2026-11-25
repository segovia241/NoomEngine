extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (victorystar).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_any_modify_accuracy(battle, accuracy = null, target = null, source = null):
	if ((source.isAlly(JS.getp(battle.effectState, "target"))) and ((JS.type_of(accuracy) == "number"))):
		return battle.chainModify([4506, 4096])

