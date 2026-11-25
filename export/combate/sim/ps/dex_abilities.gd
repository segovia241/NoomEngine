class_name PSDexAbilities
extends PSObject
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/dex-abilities.ts (DexAbilities).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var dex = null
var abilityCache = null
var allCache = null
const _CTOR_FIELDS_PSDexAbilities = {"abilityCache": true, "allCache": true, "dex": true}

func _init(dex = null) -> void:
	if PSObject._skip_init:
		return
	self.abilityCache = JSMap.new()
	self.allCache = JS.NULL
	self.dex = dex

func get_(name_ = null):
	if name_ == null:
		name_ = ""
	if ((name_) and ((not (JS.type_of(name_) == "string")))):
		return name_
	var id = PSDexDataMod.toID(name_.strip_edges())
	return self.getByID(id)

func getByID(id = null):
	if ((JS.seq(id, "")) or (JS.seq(id, "constructor"))):
		return PSDexAbilitiesMod.EMPTY_ABILITY
	var ability = self.abilityCache.get_(id)
	if ability:
		return ability
	if JS.truthy(self.dex.getAlias(id)):
		ability = self.get_(self.dex.getAlias(id))
	elif ((JS.truthy(id)) and (JS.call_method(JS.getp(self.dex.data, "Abilities"), "hasOwnProperty", [id]))):
		var abilityData = JS.getp(JS.getp(self.dex.data, "Abilities"), id)
		ability = PSAbility.new(JS.merge([{"name": id}, abilityData]))
		if (JS.to_num(JS.getp(ability, "gen")) > JS.to_num(self.dex.gen)):
			JS.setp((ability), "isNonstandard", "Future")
		if (((self.dex.currentMod == "gen7letsgo")) and ((not JS.seq(JS.getp(ability, "id"), "noability")))):
			JS.setp((ability), "isNonstandard", "Past")
		if (((((self.dex.currentMod == "gen7letsgo")) or ((JS.to_num(self.dex.gen) <= 2)))) and (JS.seq(JS.getp(ability, "id"), "noability"))):
			JS.setp((ability), "isNonstandard", JS.NULL)
	else:
		ability = PSAbility.new({"id": id, "name": id, "exists": false})
	if JS.getp(ability, "exists"):
		self.abilityCache.set_(id, JS.call_fn(self.dex.deepFreeze, self.dex, [ability]))
	return ability

func all():
	if JS.truthy(self.allCache):
		return self.allCache
	var abilities = []
	for _k1 in JS.keys(JS.getp(self.dex.data, "Abilities")):
		var id = _k1
		abilities.append(self.getByID(id))
	self.allCache = abilities
	return self.allCache

