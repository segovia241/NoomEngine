class_name PSCondition
extends PSBasicEffect
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/dex-conditions.ts (Condition).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var counterMax = null
var effectOrder = null
var durationCallback = null
var onCopy = null
var onEnd = null
var onRestart = null
var onStart = null
var onBattleStart = null
const _CTOR_FIELDS_PSCondition = {"effectType": true}

func _init(data = null) -> void:
	if PSObject._skip_init:
		return
	super(data)
	JS.setp(self, "effectType", ((JS.getp(data, "effectType") if JS.includes(["Weather", "Status", "Terrain"], JS.getp(data, "effectType")) else "Condition")))
	PSDexDataMod.assignMissingFields(self, data)

