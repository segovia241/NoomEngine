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
const _CTOR_FIELDS_PSLearnset = {"effectType": true, "encounters": true, "eventData": true, "eventOnly": true, "exists": true, "learnset": true, "species": true}

func _init(data = null, species = null) -> void:
	if PSObject._skip_init:
		return
	JS.setp(self, "exists", true)
	JS.setp(self, "effectType", "Learnset")
	JS.setp(self, "learnset", (JS.getp(data, "learnset") if JS.truthy(JS.getp(data, "learnset")) else null))
	JS.setp(self, "eventOnly", (not not (JS.truthy(JS.getp(data, "eventOnly")))))
	JS.setp(self, "eventData", (JS.getp(data, "eventData") if JS.truthy(JS.getp(data, "eventData")) else null))
	JS.setp(self, "encounters", (JS.getp(data, "encounters") if JS.truthy(JS.getp(data, "encounters")) else null))
	JS.setp(self, "species", species)
	var eventData = PSUtils.deepClone(JS.getp(self, "eventData"))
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
		JS.setp(self, "eventData", PSUtils.deepFreeze(eventData))

