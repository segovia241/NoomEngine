class_name PSDexItems
extends PSObject
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/dex-items.ts (DexItems).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var dex = null
var itemCache = null
var allCache = null
const _CTOR_FIELDS_PSDexItems = {"allCache": true, "dex": true, "itemCache": true}

func _init(dex = null) -> void:
	if PSObject._skip_init:
		return
	self.itemCache = JSMap.new()
	self.allCache = JS.NULL
	self.dex = dex

func get_(name_ = null):
	if ((name_) and ((not (JS.type_of(name_) == "string")))):
		return name_
	var id = (PSDexDataMod.toID(name_.strip_edges()) if name_ else "")
	return self.getByID(id)

func getByID(id = null):
	if ((JS.seq(id, "")) or (JS.seq(id, "constructor"))):
		return PSDexItemsMod.EMPTY_ITEM
	var item = self.itemCache.get_(id)
	if item:
		return item
	if JS.truthy(self.dex.getAlias(id)):
		item = self.get_(self.dex.getAlias(id))
		if JS.getp(item, "exists"):
			self.itemCache.set_(id, item)
		return item
	if ((((JS.truthy(id)) and (not (JS.truthy(JS.getp(JS.getp(self.dex.data, "Items"), id)))))) and (JS.truthy(JS.getp(JS.getp(self.dex.data, "Items"), (JS.string(id) + "berry"))))):
		item = self.getByID((JS.string(id) + "berry"))
		self.itemCache.set_(id, item)
		return item
	if ((JS.truthy(id)) and (JS.call_method(JS.getp(self.dex.data, "Items"), "hasOwnProperty", [id]))):
		var itemData = JS.getp(JS.getp(self.dex.data, "Items"), id)
		item = PSItem.new(JS.merge([{"name": id}, itemData]))
		if (JS.to_num(JS.getp(item, "gen")) > JS.to_num(self.dex.gen)):
			JS.setp((item), "isNonstandard", "Future")
		if self.dex.parentMod:
			var parent = self.dex.mod(self.dex.parentMod)
			if JS.seq(itemData, JS.getp(JS.getp(parent.data, "Items"), id)):
				var parentItem = parent.items.getByID(id)
				if JS.seq(JS.getp(item, "isNonstandard"), JS.getp(parentItem, "isNonstandard")):
					item = parentItem
	else:
		item = PSItem.new({"name": id, "exists": false})
	if JS.getp(item, "exists"):
		self.itemCache.set_(id, JS.call_fn(self.dex.deepFreeze, self.dex, [item]))
	return item

func all():
	if JS.truthy(self.allCache):
		return self.allCache
	var items = []
	for _k1 in JS.keys(JS.getp(self.dex.data, "Items")):
		var id = _k1
		items.append(self.getByID(id))
	self.allCache = items
	return self.allCache

