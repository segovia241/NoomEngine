extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (powerofalchemy).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_ally_faint(battle, target = null):
	if not (JS.truthy(JS.getp(JS.getp(battle.effectState, "target"), "hp"))):
		return null
	var ability = target.getAbility()
	if ((JS.truthy(JS.getp(JS.getp(ability, "flags"), "noreceiver"))) or (JS.seq(JS.getp(ability, "id"), "noability"))):
		return null
	JS.call_method(JS.getp(battle.effectState, "target"), "setAbility", [ability, target])

