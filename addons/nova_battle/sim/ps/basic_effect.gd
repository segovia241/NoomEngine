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

func _init(data = null) -> void:
	if PSObject._skip_init:
		return
	self.name = PSUtils.getString(JS.getp(data, "name")).strip_edges()
	self.id = PSDexDataMod.toID(self.name)
	var _t1 = PSUtils.getString(JS.getp(data, "fullname"))
	self.fullname = (_t1 if (_t1) else self.name)
	var _t2 = PSUtils.getString(JS.getp(data, "effectType"))
	self.effectType = (_t2 if (_t2) else "Condition")
	self.exists = ((not not (JS.truthy(self.id))) if JS.nullish(JS.getp(data, "exists")) else JS.getp(data, "exists"))
	self.num = (JS.getp(data, "num") if JS.truthy(JS.getp(data, "num")) else 0)
	self.gen = (JS.getp(data, "gen") if JS.truthy(JS.getp(data, "gen")) else 0)
	self.isNonstandard = (JS.getp(data, "isNonstandard") if JS.truthy(JS.getp(data, "isNonstandard")) else JS.NULL)
	self.duration = JS.getp(data, "duration")
	self.noCopy = (not not (JS.truthy(JS.getp(data, "noCopy"))))
	self.affectsFainted = (not not (JS.truthy(JS.getp(data, "affectsFainted"))))
	self.sourceEffect = (JS.getp(data, "sourceEffect") if JS.truthy(JS.getp(data, "sourceEffect")) else "")

func toString():
	return self.name

