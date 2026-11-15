class_name PSDexConditions
extends PSObject
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/dex-conditions.ts (DexConditions).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var dex = null
var conditionCache = null

func _init(dex = null) -> void:
	if PSObject._skip_init:
		return
	self.conditionCache = JSMap.new()
	self.dex = dex

func get_(name_ = null):
	if not (JS.truthy(name_)):
		return PSDexConditionsMod.EMPTY_CONDITION
	if (not (JS.type_of(name_) == "string")):
		return name_
	return self.getByID((name_ if ((name_.begins_with("item:")) or (name_.begins_with("ability:"))) else PSDexDataMod.toID(name_)))

func getByID(id = null):
	if ((JS.seq(id, "")) or (JS.seq(id, "constructor"))):
		return PSDexConditionsMod.EMPTY_CONDITION
	var condition = self.conditionCache.get_(id)
	if condition:
		return condition
	var found = null
	if JS.call_method(id, "startsWith", ["item:"]):
		var item = self.dex.items.getByID(JS.call_method(id, "slice", [5]))
		condition = JS.merge([item, {"id": ("item:" + JS.string(JS.getp(item, "id")))}])
	elif JS.call_method(id, "startsWith", ["ability:"]):
		var ability = self.dex.abilities.getByID(JS.call_method(id, "slice", [8]))
		condition = JS.merge([ability, {"id": ("ability:" + JS.string(JS.getp(ability, "id")))}])
	elif JS.call_method(JS.getp(self.dex.data, "Rulesets"), "hasOwnProperty", [id]):
		condition = self.dex.formats.get_(id)
		self.conditionCache.set_(id, condition)
		return condition
	elif JS.call_method(JS.getp(self.dex.data, "Conditions"), "hasOwnProperty", [id]):
		condition = PSCondition.new(JS.merge([{"name": id}, JS.getp(JS.getp(self.dex.data, "Conditions"), id)]))
	else:
		var _t6 = (JS.call_method(JS.getp(self.dex.data, "Moves"), "hasOwnProperty", [id]))
		if _t6:
			found = JS.getp(JS.getp(self.dex.data, "Moves"), id)
			_t6 = JS.truthy(JS.getp((found), "condition"))
		var _t8 = (_t6)
		if not _t8:
			var _t7 = (JS.call_method(JS.getp(self.dex.data, "Abilities"), "hasOwnProperty", [id]))
			if _t7:
				found = JS.getp(JS.getp(self.dex.data, "Abilities"), id)
				_t7 = JS.truthy(JS.getp((found), "condition"))
			_t8 = _t7
		var _t10 = (_t8)
		if not _t10:
			var _t9 = (JS.call_method(JS.getp(self.dex.data, "Items"), "hasOwnProperty", [id]))
			if _t9:
				found = JS.getp(JS.getp(self.dex.data, "Items"), id)
				_t9 = JS.truthy(JS.getp((found), "condition"))
			_t10 = _t9
		if _t10:
			condition = PSCondition.new(JS.merge([{"name": (JS.getp(found, "name") if (JS.getp(found, "name")) else id)}, JS.getp(found, "condition")]))
		elif JS.seq(id, "recoil"):
			condition = PSCondition.new({"name": "Recoil", "effectType": "Recoil"})
		elif JS.seq(id, "drain"):
			condition = PSCondition.new({"name": "Drain", "effectType": "Drain"})
		else:
			condition = PSCondition.new({"name": id, "exists": false})
	self.conditionCache.set_(id, JS.call_fn(self.dex.deepFreeze, self.dex, [condition]))
	return condition

