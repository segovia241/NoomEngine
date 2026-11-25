extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (simplebeam).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null):
	if ((((JS.truthy(JS.getp(JS.getp(target.getAbility(), "flags"), "cantsuppress"))) or (JS.seq(target.ability, "simple")))) or (JS.seq(target.ability, "truant"))):
		return false

func on_hit(battle, target = null, source = null):
	var oldAbility = target.setAbility("simple")
	if not (JS.truthy(oldAbility)):
		return oldAbility

