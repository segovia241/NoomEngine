class_name PSDexAbilitiesMod
extends RefCounted
## GENERADO por ts2gd.js: código de nivel superior de pokemon-showdown/sim/dex-abilities.ts.

static var EMPTY_ABILITY = null

static func _static_init() -> void:
	EMPTY_ABILITY = PSUtils.deepFreeze(PSAbility.new({"id": "", "name": "", "exists": false}))

