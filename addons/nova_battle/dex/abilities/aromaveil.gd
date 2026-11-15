extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (aromaveil).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_ally_try_add_volatile(battle, status = null, target = null, source = null, effect = null):
	if JS.includes(["attract", "disable", "encore", "healblock", "taunt", "torment"], JS.getp(status, "id")):
		if (JS.getp(effect, "effectType") == "Move"):
			var effectHolder = JS.getp(battle.effectState, "target")
			battle.add("-block", target, "ability: Aroma Veil", ("[of] " + JS.string(effectHolder)))
		return JS.NULL

