class_name PSModsRegistry
extends RefCounted
## GENERADO por ts2gd.js: tablas de datos de cada mod de Showdown portado.

const MODS: Array = ["gen1", "gen2", "gen3", "gen4", "gen5", "gen6", "gen7", "gen8"]

static func table(mod: String, data_type: String) -> Variant:
	match [mod, data_type]:
		["gen1", "Conditions"]: return PSModGen1Conditions.Conditions
		["gen1", "Moves"]: return PSModGen1Moves.Moves
		["gen1", "Pokedex"]: return PSModGen1Pokedex.Pokedex
		["gen1", "FormatsData"]: return PSModGen1FormatsData.FormatsData
		["gen1", "TypeChart"]: return PSModGen1TypeChart.TypeChart
		["gen1", "Rulesets"]: return PSModGen1Rulesets.Rulesets
		["gen1", "Scripts"]: return PSModGen1Scripts.SKIP_LASTDAMAGE
		["gen2", "Conditions"]: return PSModGen2Conditions.Conditions
		["gen2", "Items"]: return PSModGen2Items.Items
		["gen2", "Moves"]: return PSModGen2Moves.Moves
		["gen2", "Pokedex"]: return PSModGen2Pokedex.Pokedex
		["gen2", "FormatsData"]: return PSModGen2FormatsData.FormatsData
		["gen2", "TypeChart"]: return PSModGen2TypeChart.TypeChart
		["gen2", "Rulesets"]: return PSModGen2Rulesets.Rulesets
		["gen2", "Scripts"]: return PSModGen2Scripts.Scripts
		["gen3", "Abilities"]: return PSModGen3Abilities.Abilities
		["gen3", "Conditions"]: return PSModGen3Conditions.Conditions
		["gen3", "Items"]: return PSModGen3Items.Items
		["gen3", "Moves"]: return PSModGen3Moves.Moves
		["gen3", "FormatsData"]: return PSModGen3FormatsData.FormatsData
		["gen3", "Rulesets"]: return PSModGen3Rulesets.Rulesets
		["gen3", "Scripts"]: return PSModGen3Scripts.Scripts
		["gen4", "Abilities"]: return PSModGen4Abilities.Abilities
		["gen4", "Conditions"]: return PSModGen4Conditions.Conditions
		["gen4", "Items"]: return PSModGen4Items.Items
		["gen4", "Moves"]: return PSModGen4Moves.Moves
		["gen4", "Pokedex"]: return PSModGen4Pokedex.Pokedex
		["gen4", "FormatsData"]: return PSModGen4FormatsData.FormatsData
		["gen4", "Rulesets"]: return PSModGen4Rulesets.Rulesets
		["gen4", "Scripts"]: return PSModGen4Scripts.Scripts
		["gen5", "Abilities"]: return PSModGen5Abilities.Abilities
		["gen5", "Conditions"]: return PSModGen5Conditions.Conditions
		["gen5", "Items"]: return PSModGen5Items.Items
		["gen5", "Moves"]: return PSModGen5Moves.Moves
		["gen5", "Pokedex"]: return PSModGen5Pokedex.Pokedex
		["gen5", "FormatsData"]: return PSModGen5FormatsData.FormatsData
		["gen5", "TypeChart"]: return PSModGen5TypeChart.TypeChart
		["gen5", "Rulesets"]: return PSModGen5Rulesets.Rulesets
		["gen5", "Scripts"]: return PSModGen5Scripts.Scripts
		["gen6", "Abilities"]: return PSModGen6Abilities.Abilities
		["gen6", "Conditions"]: return PSModGen6Conditions.Conditions
		["gen6", "Items"]: return PSModGen6Items.Items
		["gen6", "Moves"]: return PSModGen6Moves.Moves
		["gen6", "Pokedex"]: return PSModGen6Pokedex.Pokedex
		["gen6", "FormatsData"]: return PSModGen6FormatsData.FormatsData
		["gen6", "TypeChart"]: return PSModGen6TypeChart.TypeChart
		["gen6", "Scripts"]: return PSModGen6Scripts.Scripts
		["gen7", "Abilities"]: return PSModGen7Abilities.Abilities
		["gen7", "Items"]: return PSModGen7Items.Items
		["gen7", "Moves"]: return PSModGen7Moves.Moves
		["gen7", "Pokedex"]: return PSModGen7Pokedex.Pokedex
		["gen7", "FormatsData"]: return PSModGen7FormatsData.FormatsData
		["gen7", "Rulesets"]: return PSModGen7Rulesets.Rulesets
		["gen7", "Scripts"]: return PSModGen7Scripts.Scripts
		["gen8", "Abilities"]: return PSModGen8Abilities.Abilities
		["gen8", "Items"]: return PSModGen8Items.Items
		["gen8", "Moves"]: return PSModGen8Moves.Moves
		["gen8", "Pokedex"]: return PSModGen8Pokedex.Pokedex
		["gen8", "FormatsData"]: return PSModGen8FormatsData.FormatsData
		["gen8", "TypeChart"]: return PSModGen8TypeChart.TypeChart
		["gen8", "Rulesets"]: return PSModGen8Rulesets.Rulesets
		["gen8", "Scripts"]: return PSModGen8Scripts.Scripts
	return null
