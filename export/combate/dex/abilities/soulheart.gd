extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (soulheart).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_any_faint(battle):
	battle.boost({"spa": 1}, JS.getp(battle.effectState, "target"))

