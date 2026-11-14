class_name PSDexSpeciesMod
extends RefCounted
## GENERADO por ts2gd.js: código de nivel superior de pokemon-showdown/sim/dex-species.ts.

static var EMPTY_SPECIES = null

static func _static_init() -> void:
	EMPTY_SPECIES = PSUtils.deepFreeze(PSSpecies.new({"id": "", "name": "", "exists": false, "tier": "Illegal", "doublesTier": "Illegal", "natDexTier": "Illegal", "isNonstandard": "Custom"}))

