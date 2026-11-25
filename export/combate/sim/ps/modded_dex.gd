class_name PSModdedDex
extends PSObject
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/dex.ts (ModdedDex).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var Data = null
var Condition = null
var Ability = null
var Item = null
var Move = null
var Species = null
var Format = null
var ModdedDex = null
var name = null
var isBase = null
var currentMod = null
var dataDir = null
var toID = null
var gen = null
var parentMod = null
var modsLoaded = null
var dataCache = null
var textCache = null
var deepClone = null
var deepFreeze = null
var Multiset = null
var formats = null
var abilities = null
var items = null
var moves = null
var species = null
var conditions = null
var text = null
var natures = null
var types = null
var stats = null
var aliases = null
var fuzzyAliases = null
const _CTOR_FIELDS_PSModdedDex = {"Ability": true, "Condition": true, "Data": true, "Format": true, "Item": true, "ModdedDex": true, "Move": true, "Multiset": true, "Species": true, "abilities": true, "aliases": true, "conditions": true, "currentMod": true, "dataCache": true, "dataDir": true, "deepClone": true, "deepFreeze": true, "formats": true, "fuzzyAliases": true, "gen": true, "isBase": true, "items": true, "modsLoaded": true, "moves": true, "name": true, "natures": true, "parentMod": true, "species": true, "stats": true, "text": true, "textCache": true, "toID": true, "types": true}
var data:
	get:
		return _js_get_data()
	set(value):
		pass
var dexes:
	get:
		return _js_get_dexes()
	set(value):
		pass

## Override de Nova: igual que el constructor transpilado, sin DexText.
func _init(mod = null) -> void:
	self.Data = PSDexDataMod
	self.Condition = PSCondition
	self.Ability = PSAbility
	self.Item = PSItem
	self.Move = PSDataMove
	self.Species = PSSpecies
	self.Format = PSFormat
	self.ModdedDex = PSModdedDex
	self.name = "[ModdedDex]"
	self.toID = PSDexDataMod.toID
	self.gen = 0
	self.parentMod = ""
	self.modsLoaded = false
	self.deepClone = PSUtils.deepClone
	self.deepFreeze = PSUtils.deepFreeze
	self.Multiset = PSMultiset
	self.aliases = JS.NULL
	self.fuzzyAliases = JS.NULL
	if mod == null:
		mod = "base"
	self.isBase = ((mod == "base"))
	self.currentMod = mod
	self.dataDir = ((PSDexMod.DATA_DIR if self.isBase else ((PSDexMod.MODS_DIR + "/") + self.currentMod)))
	self.dataCache = JS.NULL
	self.textCache = {}
	self.formats = PSDexFormats.new(self)
	self.abilities = PSDexAbilities.new(self)
	self.items = PSDexItems.new(self)
	self.moves = PSDexMoves.new(self)
	self.species = PSDexSpecies.new(self)
	self.conditions = PSDexConditions.new(self)
	self.text = JS.NULL   # Nova: los textos de interfaz (dex-text.ts) no se usan en combate
	self.natures = PSDexNatures.new(self)
	self.types = PSDexTypes.new(self)
	self.stats = PSDexStats.new(self)

func _js_get_data():
	return self.loadData()

func _js_get_dexes():
	self.includeMods()
	return PSDexMod.dexes

func mod(mod = null):
	if not (JS.getp(PSDexMod.dexes, "base").modsLoaded):
		JS.getp(PSDexMod.dexes, "base").includeMods()
	return JS.getp(PSDexMod.dexes, (mod if (mod) else "base")).includeData()

func forGen(gen = null):
	if not (JS.truthy(gen)):
		return self
	return self.mod(("gen" + JS.string(gen)))

func forFormat(format = null):
	if not (self.modsLoaded):
		self.includeMods()
	var mod = JS.getp(self.formats.get_(format), "mod")
	return JS.getp(PSDexMod.dexes, (mod if (mod) else PSDexMod.BASE_MOD)).includeData()

func modData(dataType = null, id = null, force = null):
	if self.isBase:
		return JS.getp(JS.getp(self.data, dataType), id)
	if ((not (force)) and ((not JS.seq(JS.getp(JS.getp(self.data, dataType), id), JS.getp(JS.getp(JS.getp(PSDexMod.dexes, self.parentMod).data, dataType), id))))):
		return JS.getp(JS.getp(self.data, dataType), id)
	JS.setp(JS.getp(self.data, dataType), id, PSUtils.deepClone(JS.getp(JS.getp(self.data, dataType), id)))
	return (JS.getp(JS.getp(self.data, dataType), id))

func effectToString():
	return self.name

func getName(name_ = null):
	if (((not (JS.type_of(name_) == "string"))) and ((not (JS.type_of(name_) == "number")))):
		return ""
	name_ = JS.replace((JS.string(name_)), JS.regex("[|\\s[\\],\\u202e]+", "g"), " ").strip_edges()
	if (JS.to_num(JS.getp(name_, "length")) > 18):
		name_ = JS.call_method(JS.call_method(name_, "substr", [0, 18]), "trim", [])
	name_ = JS.call_method(name_, "replace", [JS.regex("[\\u0300-\\u036f\\u0483-\\u0489\\u0610-\\u0615\\u064B-\\u065F\\u0670\\u06D6-\\u06DC\\u06DF-\\u06ED\\u0E31\\u0E34-\\u0E3A\\u0E47-\\u0E4E]{3,}", "g"), ""])
	name_ = JS.call_method(name_, "replace", [JS.regex("[\\u239b-\\u23b9]", "g"), ""])
	return name_

func getImmunity(source = null, target = null):
	var sourceType = (JS.getp(source, "type") if (not (JS.type_of(source) == "string")) else source)
	var _t1 = (null if JS.nullish(JS.getp(target, "getTypes")) else JS.call_method(target, "getTypes", []))
	var _t2 = (_t1 if JS.truthy(_t1) else JS.getp(target, "types"))
	var targetTyping = (_t2 if JS.truthy(_t2) else target)
	if (targetTyping is Array):
		var _it3 = targetTyping
		var _i4 = 0
		while _i4 < _it3.size():
			var type = _it3[_i4]
			_i4 += 1
			if not (self.getImmunity(sourceType, type)):
				return false
		return true
	var typeData = self.types.get_(targetTyping)
	if JS.seq((null if JS.nullish(typeData) else JS.getp(JS.getp(typeData, "damageTaken"), sourceType)), 3):
		return false
	return true

func getEffectiveness(source = null, target = null):
	var sourceType = (JS.getp(source, "type") if (not (JS.type_of(source) == "string")) else source)
	var _t1 = (null if JS.nullish(JS.getp(target, "getTypes")) else JS.call_method(target, "getTypes", []))
	var _t2 = (_t1 if JS.truthy(_t1) else JS.getp(target, "types"))
	var targetTyping = (_t2 if JS.truthy(_t2) else target)
	var totalTypeMod = 0
	if (targetTyping is Array):
		var _it3 = targetTyping
		var _i4 = 0
		while _i4 < _it3.size():
			var type = _it3[_i4]
			_i4 += 1
			totalTypeMod = totalTypeMod + self.getEffectiveness(sourceType, type)
		return totalTypeMod
	var typeData = self.types.get_(targetTyping)
	if not (typeData):
		return 0
	var _sw5 = JS.getp(JS.getp(typeData, "damageTaken"), sourceType)
	if JS.seq(_sw5, 1):
		return 1
	elif JS.seq(_sw5, 2):
		return -1
	else:
		return 0

func isTagged(thing = null, tagName = null):
	var tag = JS.getp(PSTags.Tags, JS.invoke(PSDexMod.toID, [tagName]))
	if not (JS.truthy(tag)):
		return null
	if (JS.getp(thing, "effectType") == "Pokemon"):
		var _t1 = ((JS.getp(tag, "speciesFilter") if JS.truthy(JS.getp(tag, "speciesFilter")) else JS.getp(tag, "genericFilter")))
		var _t3 = null
		if not JS.nullish(_t1):
			var _t2 = (JS.getp(tag, "speciesFilter") if JS.truthy(JS.getp(tag, "speciesFilter")) else JS.getp(tag, "genericFilter"))
			_t3 = JS.invoke(_t2, [thing])
		return (not not (_t3))
	if (JS.getp(thing, "effectType") == "Move"):
		var _t4 = ((JS.getp(tag, "moveFilter") if JS.truthy(JS.getp(tag, "moveFilter")) else JS.getp(tag, "genericFilter")))
		var _t6 = null
		if not JS.nullish(_t4):
			var _t5 = (JS.getp(tag, "moveFilter") if JS.truthy(JS.getp(tag, "moveFilter")) else JS.getp(tag, "genericFilter"))
			_t6 = JS.invoke(_t5, [thing])
		return (not not (_t6))
	return (not not ((null if JS.nullish(JS.getp(tag, "genericFilter")) else JS.call_method(tag, "genericFilter", [thing]))))

func getActiveMove(move = null):
	if ((JS.truthy(move)) and ((JS.type_of(JS.getp((move), "hit")) == "number"))):
		return move
	move = self.moves.get_(move)
	var moveCopy = JS.call_fn(self.deepClone, self, [move])
	JS.setp(moveCopy, "hit", 0)
	return moveCopy

func getHiddenPower(ivs = null):
	var hpTypes = ["Fighting", "Flying", "Poison", "Ground", "Rock", "Bug", "Ghost", "Steel", "Fire", "Water", "Grass", "Electric", "Psychic", "Ice", "Dragon", "Dark"]
	var tr_ = Callable(self, "trunc")
	var stats = {"hp": 31, "atk": 31, "def": 31, "spe": 31, "spa": 31, "spd": 31}
	if (JS.to_num(self.gen) <= 2):
		var atkDV = JS.invoke(tr_, [JS.div(JS.getp(ivs, "atk"), 2)])
		var defDV = JS.invoke(tr_, [JS.div(JS.getp(ivs, "def"), 2)])
		var speDV = JS.invoke(tr_, [JS.div(JS.getp(ivs, "spe"), 2)])
		var spcDV = JS.invoke(tr_, [JS.div(JS.getp(ivs, "spa"), 2)])
		return {"type": JS.getp(hpTypes, ((4 * (JS.mod(atkDV, 4))) + (JS.mod(defDV, 4)))), "power": JS.invoke(tr_, [(JS.div((((5 * (((((JS.rshift(spcDV, 3)) + ((2 * (JS.rshift(speDV, 3))))) + ((4 * (JS.rshift(defDV, 3))))) + ((8 * (JS.rshift(atkDV, 3))))))) + (JS.mod(spcDV, 4)))), 2) + 31)])}
	else:
		var hpTypeX = 0
		var hpPowerX = 0
		var i = 1
		for _k1 in JS.keys(stats):
			var s = _k1
			hpTypeX = hpTypeX + (i * (JS.mod(JS.getp(ivs, s), 2)))
			hpPowerX = hpPowerX + (i * (JS.mod(JS.invoke(tr_, [JS.div(JS.getp(ivs, s), 2)]), 2)))
			i = i * 2
		return {"type": JS.getp(hpTypes, JS.invoke(tr_, [JS.div((hpTypeX * 15), 63)])), "power": ((JS.invoke(tr_, [JS.div((hpPowerX * 40), 63)]) + 30) if ((JS.truthy(self.gen)) and ((JS.to_num(self.gen) < 6))) else 60)}

func trunc(num = null, bits = null):
	if bits == null:
		bits = 0
	if JS.truthy(bits):
		return JS.mod((JS.urshift(num, 0)), (JS.num(pow(2, bits))))
	return JS.urshift(num, 0)

func dataSearch(target = null, searchIn = null, isInexact = null):
	if not (target):
		return JS.NULL
	searchIn = (searchIn if JS.truthy(searchIn) else ["Pokedex", "Moves", "Abilities", "Items", "Natures"])
	var searchObjects = {"Pokedex": "species", "Moves": "moves", "Abilities": "abilities", "Items": "items", "Natures": "natures", "TypeChart": "types"}
	var searchTypes = {"Pokedex": "pokemon", "Moves": "move", "Abilities": "ability", "Items": "item", "Natures": "nature", "TypeChart": "type"}
	var searchResults = []
	var _it1 = searchIn
	var _i2 = 0
	while _i2 < _it1.size():
		var table = _it1[_i2]
		_i2 += 1
		var res = JS.call_method(JS.getp(self, JS.getp(searchObjects, table)), "get", [target])
		if ((JS.getp(res, "exists")) and ((JS.to_num(JS.getp(res, "gen")) <= JS.to_num(self.gen)))):
			searchResults.append({"isInexact": isInexact, "searchType": JS.getp(searchTypes, table), "name": JS.getp(res, "name")})
	if JS.truthy(searchResults.size()):
		return searchResults
	if isInexact:
		return JS.NULL
	self.loadAliases()
	var fuzzyAliases = PSDexMod.Dex.fuzzyAliases.get_(JS.invoke(PSDexMod.toID, [target]))
	if JS.truthy(fuzzyAliases):
		var _it3 = searchIn
		var _i4 = 0
		while _i4 < _it3.size():
			var table_2 = _it3[_i4]
			_i4 += 1
			var _it5 = fuzzyAliases
			var _i6 = 0
			while _i6 < _it5.size():
				var alias = _it5[_i6]
				_i6 += 1
				var res_2 = JS.call_method(JS.getp(self, JS.getp(searchObjects, table_2)), "get", [alias])
				if ((JS.getp(res_2, "exists")) and ((JS.to_num(JS.getp(res_2, "gen")) <= JS.to_num(self.gen)))):
					searchResults.append({"isInexact": true, "searchType": JS.getp(searchTypes, table_2), "name": JS.getp(res_2, "name")})
	if JS.truthy(searchResults.size()):
		return searchResults
	var cmpTarget = JS.invoke(PSDexMod.toID, [target])
	var maxLd = 3
	if (JS.getp(cmpTarget, "length") <= 1):
		return JS.NULL
	elif (JS.getp(cmpTarget, "length") <= 4):
		maxLd = 1
	elif (JS.getp(cmpTarget, "length") <= 6):
		maxLd = 2
	searchResults = JS.NULL
	var _it7 = searchIn
	var _i8 = 0
	while _i8 < _it7.size():
		var table_3 = _it7[_i8]
		_i8 += 1
		var searchObj = JS.getp(self.data, table_3)
		if not (JS.truthy(searchObj)):
			continue
		for _k9 in JS.keys(searchObj):
			var j = _k9
			var ld = PSUtils.levenshtein(cmpTarget, j, maxLd)
			if (ld <= maxLd):
				var word = (JS.getp(JS.getp(searchObj, j), "name") if JS.truthy(JS.getp(JS.getp(searchObj, j), "name")) else j)
				var results = self.dataSearch(word, searchIn, word)
				if JS.truthy(results):
					searchResults = results
					maxLd = ld
	return searchResults

## Override de Nova: en Showdown lee data/<archivo>.ts o data/mods/<mod>/<archivo>.ts.
## Aquí el mod base sale de los resources del Dex (PSDexBridge) y los mods de los módulos
## transpilados (PSModsRegistry). El resto de loadData (herencia, init) es el de Showdown.
func loadDataFile(basePath = null, dataType = null):
	if self.isBase:
		return PSDexBridge.base_table(dataType)
	return PSModsRegistry.table(self.currentMod, dataType)

## Override de Nova: los mods de Showdown (data/mods/*) se registran por nombre; sus datos
## se cargan en loadData (PSDexBridge).
## Solo los mods portados (PSModsRegistry.MODS); el resto de formatos no se cargan.

func includeMods():
	if not self.isBase:
		JS.throw_error("This must be called on the base Dex")
		return null
	if self.modsLoaded:
		return self
	for mod in PSModsRegistry.MODS:
		if not PSDexMod.dexes.has(mod):
			PSDexMod.dexes[mod] = PSModdedDex.new(mod)
	self.modsLoaded = true
	return self

func includeModData():
	for _k1 in JS.keys(self.dexes):
		var mod = _k1
		JS.getp(PSDexMod.dexes, mod).includeData()
	return self

func includeData():
	self.loadData()
	return self

func resolvePokedexTable(englishTable = null, localizedTable = null):
	var FIELDS = ["name", "baseSpecies", "forme", "grammar"]
	var _f3 = func(english = null, localized = null):
		var entry = {}
		var _it1 = FIELDS
		var _i2 = 0
		while _i2 < _it1.size():
			var field = _it1[_i2]
			_i2 += 1
			var value = ((null if JS.nullish(english) else JS.getp(english, field)) if JS.nullish((null if JS.nullish(localized) else JS.getp(localized, field))) else (null if JS.nullish(localized) else JS.getp(localized, field)))
			if value:
				JS.setp(entry, field, value)
		return entry
	var merge = _f3
	var mergedTable = {}
	for _k4 in JS.keys(englishTable):
		var id = _k4
		JS.setp(mergedTable, id, JS.invoke(merge, [JS.getp(englishTable, id), JS.getp(localizedTable, id)]))
	for _k5 in JS.keys(localizedTable):
		var id_2 = _k5
		if not (JS.has_key(englishTable, id_2)):
			JS.setp(mergedTable, id_2, JS.invoke(merge, [null, JS.getp(localizedTable, id_2)]))
	var table = {}
	for _k6 in JS.keys(mergedTable):
		var id_3 = _k6
		var entry_2 = JS.getp(mergedTable, id_3)
		var species = self.species.get_(id_3)
		var baseEntry = JS.getp(mergedTable, JS.invoke(PSDexMod.toID, [JS.getp(species, "baseSpecies")]))
		var _t8 = (JS.getp(entry_2, "name") if (JS.getp(entry_2, "name")) else JS.getp(species, "name"))
		var _t7 = ((null if JS.nullish(baseEntry) else JS.getp(baseEntry, "name")) if JS.nullish((null if JS.nullish(baseEntry) else JS.getp(baseEntry, "baseSpecies"))) else (null if JS.nullish(baseEntry) else JS.getp(baseEntry, "baseSpecies")))
		JS.setp(table, id_3, JS.merge([entry_2, {"name": _t8, "baseSpecies": (JS.getp(species, "baseSpecies") if JS.nullish(_t7) else _t7)}]))
	return table

func resolveTextTable(englishTable = null, localizedTable = null):
	var table = {}
	for _k1 in JS.keys(englishTable):
		var id = _k1
		var englishEntry = JS.getp(englishTable, id)
		var localizedEntry = JS.getp(localizedTable, id)
		var desc = self.resolveTextField(localizedEntry, englishEntry, "desc")
		var shortDesc = self.resolveTextField(localizedEntry, englishEntry, "shortDesc")
		JS.setp(table, id, JS.merge([((localizedEntry if JS.truthy(localizedEntry) else englishEntry)), {"name": (JS.getp(englishEntry, "name") if JS.nullish((null if JS.nullish(localizedEntry) else JS.getp(localizedEntry, "name"))) else (null if JS.nullish(localizedEntry) else JS.getp(localizedEntry, "name"))), "desc": (desc if (desc) else shortDesc), "shortDesc": (shortDesc if (shortDesc) else desc)}]))
	return table

func resolveTextField(localizedEntry = null, englishEntry = null, field = null):
	var englishMod = JS.getp(englishEntry, self.currentMod)
	if (null if JS.nullish(englishMod) else JS.getp(englishMod, field)):
		var localizedMod = (null if JS.nullish(localizedEntry) else JS.getp(localizedEntry, self.currentMod))
		return ((null if JS.nullish(localizedMod) else JS.getp(localizedMod, field)) if ((null if JS.nullish(localizedMod) else JS.getp(localizedMod, field))) else (null if JS.nullish(englishMod) else JS.getp(englishMod, field)))
	var gen = self.gen
	while (gen < JS.to_num(PSDexMod.Dex.gen)):
		var englishGen = JS.getp(englishEntry, ("gen" + JS.string(gen)))
		if not ((null if JS.nullish(englishGen) else JS.getp(englishGen, field))):
			gen = gen + 1
			continue
		var localizedGen = (null if JS.nullish(localizedEntry) else JS.getp(localizedEntry, ("gen" + JS.string(gen))))
		var desc = ((null if JS.nullish(localizedGen) else JS.getp(localizedGen, field)) if ((null if JS.nullish(localizedGen) else JS.getp(localizedGen, field))) else (null if JS.nullish(englishGen) else JS.getp(englishGen, field)))
		if desc:
			return desc
		gen = gen + 1
	var _t1 = ((null if JS.nullish(localizedEntry) else JS.getp(localizedEntry, field)) if ((null if JS.nullish(localizedEntry) else JS.getp(localizedEntry, field))) else JS.getp(englishEntry, field))
	return (_t1 if (_t1) else "")

func getAlias(id = null):
	return self.loadAliases().get_(id)

## Override de Nova: los alias salen de PSAliases (data/aliases.ts transpilado).
func loadAliases():
	if not self.isBase:
		return PSDexMod.Dex.loadAliases()
	if JS.truthy(self.aliases):
		return self.aliases
	var aliases_map = JSMap.new()
	for alias in PSAliases.Aliases:
		aliases_map.set_(alias, PSDexDataMod.toID(PSAliases.Aliases[alias]))
	self.aliases = aliases_map
	self.fuzzyAliases = JSMap.new()
	return self.aliases

func loadData():
	if JS.truthy(self.dataCache):
		return self.dataCache
	JS.getp(PSDexMod.dexes, "base").includeMods()
	var dataCache = {}
	var basePath = (self.dataDir + "/")
	var _t1 = self.loadDataFile(basePath, "Scripts")
	var Scripts = (_t1 if JS.truthy(_t1) else {})
	var init = JS.getp(Scripts, "init")
	self.parentMod = ("" if self.isBase else ((JS.getp(Scripts, "inherit") if JS.truthy(JS.getp(Scripts, "inherit")) else "base")))
	var parentDex = null
	if self.parentMod:
		parentDex = JS.getp(PSDexMod.dexes, self.parentMod)
		if ((not (parentDex)) or (JS.seq(parentDex, self))):
			JS.throw_error(JS.error(("Unable to load " + self.currentMod + ". 'inherit' in scripts.ts should specify a parent mod from which to inherit data, or must be not specified."), "Error"))
			return null
	if not (parentDex):
		self.includeFormats()
	var _it2 = PSDexMod.DATA_TYPES
	var _i3 = 0
	while _i3 < _it2.size():
		var dataType = _it2[_i3]
		_i3 += 1
		JS.setp(dataCache, dataType, self.loadDataFile(basePath, dataType))
		if (((dataType == "Rulesets")) and (not (parentDex))):
			var _it4 = self.formats.all()
			var _i5 = 0
			while _i5 < _it4.size():
				var format = _it4[_i5]
				_i5 += 1
				JS.setp(JS.getp(dataCache, "Rulesets"), JS.getp(format, "id"), JS.merge([format, {"ruleTable": JS.NULL}]))
	if parentDex:
		var _it6 = PSDexMod.DATA_TYPES
		var _i7 = 0
		while _i7 < _it6.size():
			var dataType_2 = _it6[_i7]
			_i7 += 1
			var parentTypedData = JS.getp(parentDex.data, dataType_2)
			if ((not (JS.truthy(JS.getp(dataCache, dataType_2)))) and (not (JS.truthy(init)))):
				JS.setp(dataCache, dataType_2, parentTypedData)
				continue
			var _t8 = JS.getp(dataCache, dataType_2)
			if not JS.truthy(_t8):
				JS.setp(dataCache, dataType_2, {})
				_t8 = (JS.getp(dataCache, dataType_2))
			var childTypedData = _t8
			for _k9 in JS.keys(parentTypedData):
				var entryId = _k9
				if JS.is_null(JS.getp(childTypedData, entryId)):
					JS.del(childTypedData, entryId)
				elif not (JS.has_key(childTypedData, entryId)):
					JS.setp(childTypedData, entryId, JS.getp(parentTypedData, entryId))
				elif JS.truthy((null if JS.nullish(JS.getp(childTypedData, entryId)) else JS.getp(JS.getp(childTypedData, entryId), "inherit"))):
					JS.del(JS.getp(childTypedData, entryId), "inherit")
					if JS.truthy((null if JS.nullish(JS.getp(JS.getp(childTypedData, entryId), "condition")) else JS.getp(JS.getp(JS.getp(childTypedData, entryId), "condition"), "inherit"))):
						JS.del(JS.getp(JS.getp(childTypedData, entryId), "condition"), "inherit")
						JS.setp(JS.getp(childTypedData, entryId), "condition", JS.merge([JS.getp(JS.getp(parentTypedData, entryId), "condition"), JS.getp(JS.getp(childTypedData, entryId), "condition")]))
					JS.setp(childTypedData, entryId, JS.merge([JS.getp(parentTypedData, entryId), JS.getp(childTypedData, entryId)]))
	self.gen = JS.getp(JS.getp(dataCache, "Scripts"), "gen")
	if not (JS.truthy(self.gen)):
		JS.throw_error(JS.error(("Mod " + self.currentMod + " needs a generation number in scripts.js"), "Error"))
		return null
	self.dataCache = dataCache
	if JS.truthy(init):
		JS.call_fn(init, self, [])
	return self.dataCache

func includeFormats():
	self.formats.load()
	return self

