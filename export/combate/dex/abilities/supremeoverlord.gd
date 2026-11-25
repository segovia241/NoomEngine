extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (supremeoverlord).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	if JS.truthy(pokemon.side.totalFainted):
		battle.add("-activate", pokemon, "ability: Supreme Overlord")
		var fallen = JS.min_(pokemon.side.totalFainted, 5)
		battle.add("-start", pokemon, ("fallen" + JS.string(fallen)), "[silent]")
		JS.setp(battle.effectState, "fallen", fallen)

func on_end(battle, pokemon = null):
	if ((JS.getp(pokemon, "beingCalledBack")) or (not (JS.truthy(JS.getp(battle.effectState, "fallen"))))):
		return null
	battle.add("-end", pokemon, ("fallen" + JS.string(JS.getp(battle.effectState, "fallen"))), "[silent]")

func on_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	if JS.truthy(JS.getp(battle.effectState, "fallen")):
		var powMod = [4096, 4506, 4915, 5325, 5734, 6144]
		battle.debug(("Supreme Overlord boost: " + JS.string(JS.getp(powMod, JS.getp(battle.effectState, "fallen"))) + "/4096"))
		return battle.chainModify([JS.getp(powMod, JS.getp(battle.effectState, "fallen")), 4096])

