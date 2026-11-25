extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (tanglinghair).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if battle.checkMoveMakesContact(move, source, target, true):
		battle.add("-ability", target, "Tangling Hair")
		battle.boost({"spe": -1}, source, target, JS.NULL, true)

