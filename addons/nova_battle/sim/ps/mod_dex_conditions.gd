class_name PSDexConditionsMod
extends RefCounted
## GENERADO por ts2gd.js: código de nivel superior de pokemon-showdown/sim/dex-conditions.ts.

static var EMPTY_CONDITION = null

static func _static_init() -> void:
	EMPTY_CONDITION = PSUtils.deepFreeze(PSCondition.new({"name": "", "exists": false}))

