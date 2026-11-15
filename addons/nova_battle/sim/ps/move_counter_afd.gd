class_name PSMoveCounterAfd
extends PSMultiset
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/data/mods/afd/random-teams.ts (MoveCounter).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var damagingMoves = null
var basePowerMoves = null
const _CTOR_FIELDS_PSMoveCounterAfd = {"basePowerMoves": true, "damagingMoves": true}

func _init() -> void:
	if PSObject._skip_init:
		return
	super()
	self.damagingMoves = JSSet.new()
	self.basePowerMoves = JSSet.new()

