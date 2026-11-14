class_name PSDexMovesMod
extends RefCounted
## GENERADO por ts2gd.js: código de nivel superior de pokemon-showdown/sim/dex-moves.ts.

static var EMPTY_MOVE = null

static func _static_init() -> void:
	EMPTY_MOVE = PSUtils.deepFreeze(PSDataMove.new({"name": "", "exists": false}))

