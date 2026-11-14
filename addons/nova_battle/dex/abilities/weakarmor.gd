extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (weakarmor).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if (JS.getp(move, "category") == "Physical"):
		battle.boost({"def": -1, "spe": 2}, target, target)

