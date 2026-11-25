extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (wonderskin).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_accuracy(battle, accuracy = null, target = null, source = null, move = null):
	if (((JS.getp(move, "category") == "Status")) and ((JS.type_of(accuracy) == "number"))):
		battle.debug("Wonder Skin - setting accuracy to 50")
		return 50

