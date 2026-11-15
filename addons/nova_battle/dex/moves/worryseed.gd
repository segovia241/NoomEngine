extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (worryseed).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_immunity(battle, target = null):
	if ((JS.seq(target.ability, "truant")) or (JS.seq(target.ability, "insomnia"))):
		return false

func on_try_hit(battle, target = null):
	if JS.truthy(JS.getp(JS.getp(target.getAbility(), "flags"), "cantsuppress")):
		return false

func on_hit(battle, target = null, source = null):
	var oldAbility = target.setAbility("insomnia")
	if not (JS.truthy(oldAbility)):
		return oldAbility
	if JS.seq(target.status, "slp"):
		target.cureStatus()

