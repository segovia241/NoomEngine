class_name PSTypeInfo
extends PSObject
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/dex-data.ts (TypeInfo).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var id = null
var name = null
var effectType = null
var exists = null
var gen = null
var isNonstandard = null
var damageTaken = null
var HPivs = null
var HPdvs = null
const _CTOR_FIELDS_PSTypeInfo = {"HPdvs": true, "HPivs": true, "damageTaken": true, "effectType": true, "exists": true, "gen": true, "id": true, "isNonstandard": true, "name": true}

func _init(data = null) -> void:
	if PSObject._skip_init:
		return
	JS.setp(self, "name", JS.getp(data, "name"))
	JS.setp(self, "id", JS.getp(data, "id"))
	var _t1 = PSUtils.getString(JS.getp(data, "effectType"))
	JS.setp(self, "effectType", (_t1 if (_t1) else "Type"))
	JS.setp(self, "exists", ((not not (JS.truthy(JS.getp(self, "id")))) if JS.nullish(JS.getp(data, "exists")) else JS.getp(data, "exists")))
	JS.setp(self, "gen", (JS.getp(data, "gen") if JS.truthy(JS.getp(data, "gen")) else 0))
	JS.setp(self, "isNonstandard", (JS.getp(data, "isNonstandard") if JS.truthy(JS.getp(data, "isNonstandard")) else JS.NULL))
	JS.setp(self, "damageTaken", (JS.getp(data, "damageTaken") if JS.truthy(JS.getp(data, "damageTaken")) else {}))
	JS.setp(self, "HPivs", (JS.getp(data, "HPivs") if JS.truthy(JS.getp(data, "HPivs")) else {}))
	JS.setp(self, "HPdvs", (JS.getp(data, "HPdvs") if JS.truthy(JS.getp(data, "HPdvs")) else {}))
	PSDexDataMod.assignMissingFields(self, data)

func toString():
	return JS.getp(self, "name")

