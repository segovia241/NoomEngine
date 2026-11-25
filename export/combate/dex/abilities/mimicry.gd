extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (mimicry).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	battle.singleEvent("TerrainChange", battle.effect, battle.effectState, pokemon)

func on_terrain_change(battle, pokemon = null):
	var types = null
	var _sw1 = battle.field.terrain
	if JS.seq(_sw1, "electricterrain"):
		types = ["Electric"]
	elif JS.seq(_sw1, "grassyterrain"):
		types = ["Grass"]
	elif JS.seq(_sw1, "mistyterrain"):
		types = ["Fairy"]
	elif JS.seq(_sw1, "psychicterrain"):
		types = ["Psychic"]
	else:
		types = JS.getp(pokemon.baseSpecies, "types")
	var oldTypes = pokemon.getTypes()
	if ((JS.seq(JS.join(oldTypes), JS.join(types))) or (not (pokemon.setType(types)))):
		return null
	if ((JS.truthy(battle.field.terrain)) or (pokemon.transformed)):
		battle.add("-start", pokemon, "typechange", JS.join(types, "/"), "[from] ability: Mimicry")
		if not (JS.truthy(battle.field.terrain)):
			battle.hint("Transform Mimicry changes you to your original un-transformed types.")
	else:
		battle.add("-activate", pokemon, "ability: Mimicry")
		battle.add("-end", pokemon, "typechange", "[silent]")

