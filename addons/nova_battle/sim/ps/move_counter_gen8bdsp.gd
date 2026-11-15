class_name PSMoveCounterGen8bdsp
extends PSMultiset
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/data/random-battles/gen8bdsp/teams.ts (MoveCounter).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var damagingMoves = null
var setupType = null
const _CTOR_FIELDS_PSMoveCounterGen8bdsp = {"damagingMoves": true, "setupType": true}

func _init() -> void:
	if PSObject._skip_init:
		return
	super()
	self.damagingMoves = JSSet.new()
	self.setupType = ""

