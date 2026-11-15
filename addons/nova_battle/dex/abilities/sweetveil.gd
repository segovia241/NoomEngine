extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (sweetveil).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_ally_set_status(battle, status = null, target = null, source = null, effect = null):
	if JS.seq(JS.getp(status, "id"), "slp"):
		battle.debug("Sweet Veil interrupts sleep")
		var effectHolder = JS.getp(battle.effectState, "target")
		battle.add("-block", target, "ability: Sweet Veil", ("[of] " + JS.string(effectHolder)))
		return JS.NULL

func on_ally_try_add_volatile(battle, status = null, target = null):
	if JS.seq(JS.getp(status, "id"), "yawn"):
		battle.debug("Sweet Veil blocking yawn")
		var effectHolder = JS.getp(battle.effectState, "target")
		battle.add("-block", target, "ability: Sweet Veil", ("[of] " + JS.string(effectHolder)))
		return JS.NULL

