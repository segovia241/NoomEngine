class_name PSDexItemsMod
extends RefCounted
## GENERADO por ts2gd.js: código de nivel superior de pokemon-showdown/sim/dex-items.ts.

static var EMPTY_ITEM = null

static func _static_init() -> void:
	EMPTY_ITEM = PSUtils.deepFreeze(PSItem.new({"name": "", "exists": false}))

