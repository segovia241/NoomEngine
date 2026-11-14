class_name PSLearnset
extends PSObject
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/dex-species.ts (Learnset).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var effectType = null
var learnset = null
var eventOnly = null
var eventData = null
var encounters = null
var exists = null
var species = null

func _init(data = null, species = null) -> void:
	if PSObject._skip_init:
		return
	self.exists = true
	self.effectType = "Learnset"
	self.learnset = (JS.getp(data, "learnset") if JS.truthy(JS.getp(data, "learnset")) else null)
	self.eventOnly = (not not (JS.truthy(JS.getp(data, "eventOnly"))))
	self.eventData = (JS.getp(data, "eventData") if JS.truthy(JS.getp(data, "eventData")) else null)
	self.encounters = (JS.getp(data, "encounters") if JS.truthy(JS.getp(data, "encounters")) else null)
	self.species = species
	var eventData = PSUtils.deepClone(self.eventData)
	var update = false
	if JS.truthy(eventData):
		var _it1 = JS.iter(eventData)
		var _i2 = 0
		while _i2 < _it1.size():
			var eventInfo = _it1[_i2]
			_i2 += 1
			if JS.seq(JS.getp(eventInfo, "source"), "gen8legends"):
				JS.setp(eventInfo, "pokeball", "strangeball")
				update = true
	if update:
		self.eventData = PSUtils.deepFreeze(eventData)

