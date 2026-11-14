extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (icescales).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_source_modify_damage(battle, damage = null, source = null, target = null, move = null):
	if (JS.getp(move, "category") == "Special"):
		return battle.chainModify(0.5)

