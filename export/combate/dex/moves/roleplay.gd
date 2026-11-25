extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (roleplay).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, source = null):
	if JS.seq(target.ability, source.ability):
		return false
	if ((JS.truthy(JS.getp(JS.getp(target.getAbility(), "flags"), "failroleplay"))) or (JS.truthy(JS.getp(JS.getp(source.getAbility(), "flags"), "cantsuppress")))):
		return false

func on_hit(battle, target = null, source = null):
	var oldAbility = source.setAbility(target.ability, target)
	if not (JS.truthy(oldAbility)):
		return oldAbility

