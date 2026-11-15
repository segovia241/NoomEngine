class_name PSDexNatures
extends PSObject
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/dex-data.ts (DexNatures).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var dex = null
var natureCache = null
var allCache = null
const _CTOR_FIELDS_PSDexNatures = {"allCache": true, "dex": true, "natureCache": true}

func _init(dex = null) -> void:
	if PSObject._skip_init:
		return
	self.natureCache = JSMap.new()
	self.allCache = JS.NULL
	self.dex = dex

func get_(name_ = null):
	if ((name_) and ((not (JS.type_of(name_) == "string")))):
		return name_
	return self.getByID(PSDexDataMod.toID(name_))

func getByID(id = null):
	if ((JS.seq(id, "")) or (JS.seq(id, "constructor"))):
		return PSDexDataMod.EMPTY_NATURE
	var nature = self.natureCache.get_(id)
	if nature:
		return nature
	var alias = self.dex.getAlias(id)
	if JS.truthy(alias):
		nature = self.get_(alias)
		if JS.getp(nature, "exists"):
			self.natureCache.set_(id, nature)
		return nature
	if ((JS.truthy(id)) and (JS.call_method(JS.getp(self.dex.data, "Natures"), "hasOwnProperty", [id]))):
		var natureData = JS.getp(JS.getp(self.dex.data, "Natures"), id)
		nature = PSNature.new(natureData)
		if (JS.to_num(JS.getp(nature, "gen")) > JS.to_num(self.dex.gen)):
			JS.setp(nature, "isNonstandard", "Future")
	else:
		nature = PSNature.new({"name": id, "exists": false})
	if JS.getp(nature, "exists"):
		self.natureCache.set_(id, JS.call_fn(self.dex.deepFreeze, self.dex, [nature]))
	return nature

func all():
	if JS.truthy(self.allCache):
		return self.allCache
	var natures = []
	for _k1 in JS.keys(JS.getp(self.dex.data, "Natures")):
		var id = _k1
		natures.append(self.getByID(id))
	self.allCache = natures
	return self.allCache

