extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (partiallytrapped).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func duration_callback(battle, target = null, source = null):
	if (null if JS.nullish(source) else source.hasItem("gripclaw")):
		return 8
	return battle.random(5, 7)

func on_start(battle, pokemon = null, source = null):
	battle.add("-activate", pokemon, ("move: " + JS.string(JS.getp(battle.effectState, "sourceEffect"))), ("[of] " + JS.string(source)))
	JS.setp(battle.effectState, "boundDivisor", (6 if source.hasItem("bindingband") else 8))

func on_residual(battle, pokemon = null):
	var source = JS.getp(battle.effectState, "source")
	var gmaxEffect = JS.includes(["gmaxcentiferno", "gmaxsandblast"], JS.getp(JS.getp(battle.effectState, "sourceEffect"), "id"))
	if ((((JS.truthy(source)) and (((((not (JS.truthy(JS.getp(source, "isActive")))) or ((JS.to_num(JS.getp(source, "hp")) <= 0)))) or (not (JS.truthy(JS.getp(source, "activeTurns")))))))) and (not (gmaxEffect))):
		JS.del(pokemon.volatiles, "partiallytrapped")
		battle.add("-end", pokemon, JS.getp(battle.effectState, "sourceEffect"), "[partiallytrapped]", "[silent]")
		return null
	battle.damage(JS.div(pokemon.baseMaxhp, JS.getp(battle.effectState, "boundDivisor")))

func on_end(battle, pokemon = null):
	battle.add("-end", pokemon, JS.getp(battle.effectState, "sourceEffect"), "[partiallytrapped]")

func on_trap_pokemon(battle, pokemon = null):
	var gmaxEffect = JS.includes(["gmaxcentiferno", "gmaxsandblast"], JS.getp(JS.getp(battle.effectState, "sourceEffect"), "id"))
	if ((JS.truthy((null if JS.nullish(JS.getp(battle.effectState, "source")) else JS.getp(JS.getp(battle.effectState, "source"), "isActive")))) or (gmaxEffect)):
		pokemon.tryTrap()

