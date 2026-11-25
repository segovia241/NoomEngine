extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (morningsun).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, pokemon = null):
	var factor = 0.5
	var _sw1 = pokemon.effectiveWeather(null, true)
	if JS.seq(_sw1, "sunnyday") or JS.seq(_sw1, "desolateland"):
		factor = 0.667
	elif JS.seq(_sw1, "raindance") or JS.seq(_sw1, "primordialsea") or JS.seq(_sw1, "sandstorm") or JS.seq(_sw1, "hail") or JS.seq(_sw1, "snowscape"):
		factor = 0.25
	var success = (not not (JS.truthy(battle.heal(battle.modify(pokemon.maxhp, factor)))))
	if not (success):
		battle.add("-fail", pokemon, "heal")
		return battle.NOT_FAIL
	return success

