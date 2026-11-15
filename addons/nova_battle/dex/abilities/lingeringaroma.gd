extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (lingeringaroma).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	var sourceAbility = source.getAbility()
	if ((JS.truthy(JS.getp(JS.getp(sourceAbility, "flags"), "cantsuppress"))) or (JS.seq(JS.getp(sourceAbility, "id"), "lingeringaroma"))):
		return null
	if battle.checkMoveMakesContact(move, source, target, (not source.isAlly(target))):
		source.setAbility("lingeringaroma", target)

