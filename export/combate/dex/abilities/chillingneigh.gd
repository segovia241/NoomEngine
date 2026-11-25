extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (chillingneigh).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_source_after_faint(battle, length = null, target = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move"):
		battle.boost({"atk": length}, source)

