extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (slowstart).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	battle.add("-start", pokemon, "ability: Slow Start")
	JS.setp(battle.effectState, "counter", 5)

func on_residual(battle, pokemon = null):
	if ((JS.truthy(pokemon.activeTurns)) and (JS.truthy(JS.getp(battle.effectState, "counter")))):
		JS.setp(battle.effectState, "counter", JS.to_num(JS.getp(battle.effectState, "counter")) - 1)
		if not (JS.truthy(JS.getp(battle.effectState, "counter"))):
			battle.add("-end", pokemon, "Slow Start")
			JS.del(battle.effectState, "counter")

func on_modify_atk(battle, atk = null, pokemon = null):
	if JS.truthy(JS.getp(battle.effectState, "counter")):
		return battle.chainModify(0.5)

func on_modify_spe(battle, spe = null, pokemon = null):
	if JS.truthy(JS.getp(battle.effectState, "counter")):
		return battle.chainModify(0.5)

func on_end(battle, pokemon = null):
	if ((JS.getp(pokemon, "beingCalledBack")) or (not (JS.truthy(JS.getp(battle.effectState, "counter"))))):
		return null
	battle.add("-end", pokemon, "Slow Start", "[silent]")

