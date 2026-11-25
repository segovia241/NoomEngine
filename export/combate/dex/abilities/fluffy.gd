extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (fluffy).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_source_modify_damage(battle, damage = null, source = null, target = null, move = null):
	var mod = 1
	if (JS.getp(move, "type") == "Fire"):
		mod = mod * 2
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")):
		mod = JS.div(mod, 2)
	return battle.chainModify(mod)

