extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (leafguard).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_set_status(battle, status = null, target = null, source = null, effect = null):
	if JS.includes(["sunnyday", "desolateland"], target.effectiveWeather()):
		if (null if JS.nullish((effect)) else JS.getp((effect), "status")):
			battle.add("-immune", target, "[from] ability: Leaf Guard")
		return false

func on_try_add_volatile(battle, status = null, target = null):
	if ((JS.seq(JS.getp(status, "id"), "yawn")) and (JS.includes(["sunnyday", "desolateland"], target.effectiveWeather()))):
		battle.add("-immune", target, "[from] ability: Leaf Guard")
		return JS.NULL

