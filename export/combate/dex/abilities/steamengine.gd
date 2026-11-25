extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (steamengine).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if JS.includes(["Water", "Fire"], JS.getp(move, "type")):
		battle.boost({"spe": 6})

