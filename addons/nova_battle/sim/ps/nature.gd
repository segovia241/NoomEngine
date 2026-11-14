class_name PSNature
extends PSBasicEffect
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/dex-data.ts (Nature).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var plus = null
var minus = null

func _init(data = null) -> void:
	if PSObject._skip_init:
		return
	super(data)
	self.fullname = ("nature: " + self.name)
	self.effectType = "Nature"
	self.gen = 3
	self.plus = (JS.getp(data, "plus") if JS.truthy(JS.getp(data, "plus")) else null)
	self.minus = (JS.getp(data, "minus") if JS.truthy(JS.getp(data, "minus")) else null)
	PSDexDataMod.assignMissingFields(self, data)

