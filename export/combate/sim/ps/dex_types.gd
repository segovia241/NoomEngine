class_name PSDexTypes
extends PSObject
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/dex-data.ts (DexTypes).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var dex = null
var typeCache = null
var allCache = null
var namesCache = null
const _CTOR_FIELDS_PSDexTypes = {"allCache": true, "dex": true, "namesCache": true, "typeCache": true}

func _init(dex = null) -> void:
	if PSObject._skip_init:
		return
	self.typeCache = JSMap.new()
	self.allCache = JS.NULL
	self.namesCache = JS.NULL
	self.dex = dex

func get_(name_ = null):
	if ((name_) and ((not (JS.type_of(name_) == "string")))):
		return name_
	return self.getByID(PSDexDataMod.toID(name_))

func getByID(id = null):
	if ((JS.seq(id, "")) or (JS.seq(id, "constructor"))):
		return PSDexDataMod.EMPTY_TYPE_INFO
	var type = self.typeCache.get_(id)
	if type:
		return type
	var typeName = (JS.call_method(id, "charAt", [0]).to_upper() + JS.call_method(id, "substr", [1]))
	if ((typeName) and (JS.call_method(JS.getp(self.dex.data, "TypeChart"), "hasOwnProperty", [id]))):
		type = PSTypeInfo.new(JS.merge([{"name": typeName, "id": id}, JS.getp(JS.getp(self.dex.data, "TypeChart"), id)]))
	else:
		type = PSTypeInfo.new({"name": typeName, "id": id, "exists": false, "effectType": "EffectType"})
	if JS.getp(type, "exists"):
		self.typeCache.set_(id, JS.call_fn(self.dex.deepFreeze, self.dex, [type]))
	return type

func names():
	if JS.truthy(self.namesCache):
		return self.namesCache
	var _f1 = func(type = null):
		return (not JS.getp(type, "isNonstandard"))
	var _f2 = func(type_2 = null):
		return JS.getp(type_2, "name")
	self.namesCache = JS.map(JS.filter(self.all(), _f1), _f2)
	return self.namesCache

func isName(name_ = null):
	if not (name_):
		return false
	var id = name_.to_lower()
	var typeName = (JS.char_at(id, 0).to_upper() + JS.substr(id, 1))
	return ((JS.seq(name_, typeName)) and (JS.call_method(JS.getp(self.dex.data, "TypeChart"), "hasOwnProperty", [id])))

func all():
	if JS.truthy(self.allCache):
		return self.allCache
	var types = []
	for _k1 in JS.keys(JS.getp(self.dex.data, "TypeChart")):
		var id = _k1
		types.append(self.getByID(id))
	self.allCache = types
	return self.allCache

