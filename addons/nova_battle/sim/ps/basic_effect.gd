class_name PSBasicEffect
extends PSObject
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/dex-data.ts (BasicEffect).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var id = null
var name = null
var fullname = null
var effectType = null
var exists = null
var num = null
var gen = null
var isNonstandard = null
var placeholderFor = null
var duration = null
var noCopy = null
var affectsFainted = null
var tags = null
var sourceEffect = null
const _CTOR_FIELDS_PSBasicEffect = {"affectsFainted": true, "duration": true, "effectType": true, "exists": true, "fullname": true, "gen": true, "id": true, "isNonstandard": true, "name": true, "noCopy": true, "num": true, "sourceEffect": true}

func _init(data = null) -> void:
	if PSObject._skip_init:
		return
	JS.setp(self, "name", PSUtils.getString(JS.getp(data, "name")).strip_edges())
	JS.setp(self, "id", PSDexDataMod.toID(JS.getp(self, "name")))
	var _t1 = PSUtils.getString(JS.getp(data, "fullname"))
	JS.setp(self, "fullname", (_t1 if (_t1) else JS.getp(self, "name")))
	var _t2 = PSUtils.getString(JS.getp(data, "effectType"))
	JS.setp(self, "effectType", (_t2 if (_t2) else "Condition"))
	JS.setp(self, "exists", ((not not (JS.truthy(JS.getp(self, "id")))) if JS.nullish(JS.getp(data, "exists")) else JS.getp(data, "exists")))
	JS.setp(self, "num", (JS.getp(data, "num") if JS.truthy(JS.getp(data, "num")) else 0))
	JS.setp(self, "gen", (JS.getp(data, "gen") if JS.truthy(JS.getp(data, "gen")) else 0))
	JS.setp(self, "isNonstandard", (JS.getp(data, "isNonstandard") if JS.truthy(JS.getp(data, "isNonstandard")) else JS.NULL))
	JS.setp(self, "duration", JS.getp(data, "duration"))
	JS.setp(self, "noCopy", (not not (JS.truthy(JS.getp(data, "noCopy")))))
	JS.setp(self, "affectsFainted", (not not (JS.truthy(JS.getp(data, "affectsFainted")))))
	JS.setp(self, "sourceEffect", (JS.getp(data, "sourceEffect") if JS.truthy(JS.getp(data, "sourceEffect")) else ""))

func toString():
	return JS.getp(self, "name")

