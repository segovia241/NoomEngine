extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (shielddust).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_secondaries(battle, secondaries = null):
	battle.debug("Shield Dust prevent secondary")
	var _f1 = func(effect = null):
		return (not not (JS.truthy(JS.getp(effect, "self"))))
	return JS.filter(secondaries, _f1)

