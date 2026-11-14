class_name PSAbility
extends PSBasicEffect
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/dex-abilities.ts (Ability).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var rating = null
var suppressWeather = null
var flags = null
var condition = null

func _init(data = null) -> void:
	if PSObject._skip_init:
		return
	super(data)
	self.fullname = ("ability: " + self.name)
	self.effectType = "Ability"
	self.suppressWeather = (not not (JS.truthy(JS.getp(data, "suppressWeather"))))
	self.flags = (JS.getp(data, "flags") if JS.truthy(JS.getp(data, "flags")) else {})
	self.rating = (JS.getp(data, "rating") if JS.truthy(JS.getp(data, "rating")) else 0)
	if not (JS.truthy(self.gen)):
		if (self.num >= 268):
			self.gen = 9
		elif (self.num >= 234):
			self.gen = 8
		elif (self.num >= 192):
			self.gen = 7
		elif (self.num >= 165):
			self.gen = 6
		elif (self.num >= 124):
			self.gen = 5
		elif (self.num >= 77):
			self.gen = 4
		elif (self.num >= 1):
			self.gen = 3
	PSDexDataMod.assignMissingFields(self, data)

