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
