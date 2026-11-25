extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (entrainment).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, source = null):
	if ((JS.seq(target, source)) or (JS.truthy(JS.getp(target.volatiles, "dynamax")))):
		return false
	if ((((((JS.seq(target.ability, source.ability)) or (JS.truthy(JS.getp(JS.getp(target.getAbility(), "flags"), "cantsuppress"))))) or (JS.seq(target.ability, "truant")))) or (JS.truthy(JS.getp(JS.getp(source.getAbility(), "flags"), "noentrain")))):
		return false

func on_hit(battle, target = null, source = null):
	var oldAbility = target.setAbility(source.ability, source)
	if not (JS.truthy(oldAbility)):
		return oldAbility
	if not (target.isAlly(source)):
		target.volatileStaleness = "external"

