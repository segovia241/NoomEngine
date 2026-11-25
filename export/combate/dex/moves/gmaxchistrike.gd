extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (gmaxchistrike).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func self__on_hit(battle, source = null):
	var _it1 = source.alliesAndSelf()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		pokemon.addVolatile("gmaxchistrike")

func condition__on_start(battle, target = null, source = null, effect = null):
	JS.setp(battle.effectState, "layers", 1)
	if not (JS.includes(["costar", "imposter", "psychup", "transform"], (null if JS.nullish(effect) else JS.getp(effect, "id")))):
		battle.add("-start", target, "move: G-Max Chi Strike")

func condition__on_restart(battle, target = null, source = null, effect = null):
	if (JS.to_num(JS.getp(battle.effectState, "layers")) >= 3):
		return false
	JS.setp(battle.effectState, "layers", JS.to_num(JS.getp(battle.effectState, "layers")) + 1)
	if not (JS.includes(["costar", "imposter", "psychup", "transform"], (null if JS.nullish(effect) else JS.getp(effect, "id")))):
		battle.add("-start", target, "move: G-Max Chi Strike")

func condition__on_modify_crit_ratio(battle, critRatio = null):
	return JS.add(critRatio, JS.getp(battle.effectState, "layers"))

