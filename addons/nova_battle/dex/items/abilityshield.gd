extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (abilityshield).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_set_ability(battle, ability = null, target = null, source = null, effect = null):
	if ((((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Ability")) and ((not (JS.getp(effect, "name") == "Trace")))):
		battle.add("-ability", source, effect)
	battle.add("-block", target, "item: Ability Shield")
	return JS.NULL

