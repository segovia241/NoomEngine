extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (pastelveil).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	var _it1 = pokemon.alliesAndSelf()
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		if JS.includes(["psn", "tox"], ally.status):
			battle.add("-activate", pokemon, "ability: Pastel Veil")
			ally.cureStatus()

func on_update(battle, pokemon = null):
	if JS.includes(["psn", "tox"], pokemon.status):
		battle.add("-activate", pokemon, "ability: Pastel Veil")
		pokemon.cureStatus()

func on_any_switch_in(battle):
	JS.call_fn((JS.getp((battle.effect), "onStart")), battle, [JS.getp(battle.effectState, "target")])

func on_set_status(battle, status = null, target = null, source = null, effect = null):
	if not (JS.includes(["psn", "tox"], JS.getp(status, "id"))):
		return null
	if (null if JS.nullish((effect)) else JS.getp((effect), "status")):
		battle.add("-immune", target, "[from] ability: Pastel Veil")
	return false

func on_ally_set_status(battle, status = null, target = null, source = null, effect = null):
	if not (JS.includes(["psn", "tox"], JS.getp(status, "id"))):
		return null
	if (null if JS.nullish((effect)) else JS.getp((effect), "status")):
		var effectHolder = JS.getp(battle.effectState, "target")
		battle.add("-block", target, "ability: Pastel Veil", ("[of] " + JS.string(effectHolder)))
	return false

