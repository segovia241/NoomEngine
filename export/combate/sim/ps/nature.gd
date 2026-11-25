class_name PSNature
extends PSBasicEffect
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/dex-data.ts (Nature).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var plus = null
var minus = null
const _CTOR_FIELDS_PSNature = {"effectType": true, "fullname": true, "gen": true, "minus": true, "plus": true}

func _init(data = null) -> void:
	if PSObject._skip_init:
		return
	super(data)
	JS.setp(self, "fullname", ("nature: " + JS.getp(self, "name")))
	JS.setp(self, "effectType", "Nature")
	JS.setp(self, "gen", 3)
	JS.setp(self, "plus", (JS.getp(data, "plus") if JS.truthy(JS.getp(data, "plus")) else null))
	JS.setp(self, "minus", (JS.getp(data, "minus") if JS.truthy(JS.getp(data, "minus")) else null))
	PSDexDataMod.assignMissingFields(self, data)

