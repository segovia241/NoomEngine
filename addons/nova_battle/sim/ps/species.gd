class_name PSSpecies
extends PSBasicEffect
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/dex-species.ts (Species).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var baseSpecies = null
var forme = null
var baseForme = null
var cosmeticFormes = null
var otherFormes = null
var formeOrder = null
var spriteid = null
var abilities = null
var types = null
var addedType = null
var prevo = null
var evos = null
var evoType = null
var evoCondition = null
var evoItem = null
var evoMove = null
var evoRegion = null
var evoLevel = null
var nfe = null
var eggGroups = null
var canHatch = null
var isCosmeticForme = null
var gender = null
var genderRatio = null
var baseStats = null
var maxHP = null
var bst = null
var weightkg = null
var weighthg = null
var heightm = null
var color = null
var unreleasedHidden = null
var maleOnlyHidden = null
var mother = null
var isMega = null
var isPrimal = null
var canGigantamax = null
var gmaxUnreleased = null
var cannotDynamax = null
var requiredTeraType = null
var battleOnly = null
var requiredItem = null
var requiredMove = null
var requiredAbility = null
var requiredItems = null
var changesFrom = null
var pokemonGoData = null
var tier = null
var doublesTier = null
var natDexTier = null

func _init(data = null) -> void:
	if PSObject._skip_init:
		return
	super(data)
	self.fullname = ("pokemon: " + JS.string(JS.getp(data, "name")))
	self.effectType = "Pokemon"
	self.baseSpecies = (JS.getp(data, "baseSpecies") if JS.truthy(JS.getp(data, "baseSpecies")) else self.name)
	self.forme = (JS.getp(data, "forme") if JS.truthy(JS.getp(data, "forme")) else "")
	self.baseForme = (JS.getp(data, "baseForme") if JS.truthy(JS.getp(data, "baseForme")) else "")
	self.cosmeticFormes = (JS.getp(data, "cosmeticFormes") if JS.truthy(JS.getp(data, "cosmeticFormes")) else null)
	self.otherFormes = (JS.getp(data, "otherFormes") if JS.truthy(JS.getp(data, "otherFormes")) else null)
	self.formeOrder = (JS.getp(data, "formeOrder") if JS.truthy(JS.getp(data, "formeOrder")) else null)
	self.spriteid = (JS.getp(data, "spriteid") if JS.truthy(JS.getp(data, "spriteid")) else ((JS.string(PSDexDataMod.toID(self.baseSpecies)) + ((("-" + JS.string(PSDexDataMod.toID(self.forme))) if (not JS.seq(self.baseSpecies, self.name)) else "")))))
	self.abilities = (JS.getp(data, "abilities") if JS.truthy(JS.getp(data, "abilities")) else {"0": ""})
	self.types = (JS.getp(data, "types") if JS.truthy(JS.getp(data, "types")) else ["???"])
	self.addedType = (JS.getp(data, "addedType") if JS.truthy(JS.getp(data, "addedType")) else null)
	self.prevo = (JS.getp(data, "prevo") if JS.truthy(JS.getp(data, "prevo")) else "")
	self.tier = (JS.getp(data, "tier") if JS.truthy(JS.getp(data, "tier")) else "")
	self.doublesTier = (JS.getp(data, "doublesTier") if JS.truthy(JS.getp(data, "doublesTier")) else "")
	self.natDexTier = (JS.getp(data, "natDexTier") if JS.truthy(JS.getp(data, "natDexTier")) else "")
	self.evos = (JS.getp(data, "evos") if JS.truthy(JS.getp(data, "evos")) else [])
	self.evoType = (JS.getp(data, "evoType") if JS.truthy(JS.getp(data, "evoType")) else null)
	self.evoMove = (JS.getp(data, "evoMove") if JS.truthy(JS.getp(data, "evoMove")) else null)
	self.evoLevel = (JS.getp(data, "evoLevel") if JS.truthy(JS.getp(data, "evoLevel")) else null)
	self.nfe = (JS.getp(data, "nfe") if JS.truthy(JS.getp(data, "nfe")) else false)
	self.eggGroups = (JS.getp(data, "eggGroups") if JS.truthy(JS.getp(data, "eggGroups")) else [])
	self.canHatch = (JS.getp(data, "canHatch") if JS.truthy(JS.getp(data, "canHatch")) else false)
	self.gender = (JS.getp(data, "gender") if JS.truthy(JS.getp(data, "gender")) else "")
	self.genderRatio = (JS.getp(data, "genderRatio") if JS.truthy(JS.getp(data, "genderRatio")) else (({"M": 1, "F": 0} if (self.gender == "M") else ({"M": 0, "F": 1} if (self.gender == "F") else ({"M": 0, "F": 0} if (self.gender == "N") else {"M": 0.5, "F": 0.5})))))
	self.requiredItem = (JS.getp(data, "requiredItem") if JS.truthy(JS.getp(data, "requiredItem")) else null)
	self.requiredItems = (JS.getp(data, "requiredItems") if JS.truthy(JS.getp(data, "requiredItems")) else (([self.requiredItem] if self.requiredItem else null)))
	self.baseStats = (JS.getp(data, "baseStats") if JS.truthy(JS.getp(data, "baseStats")) else {"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0})
	self.bst = (((((JS.getp(self.baseStats, "hp") + JS.getp(self.baseStats, "atk")) + JS.getp(self.baseStats, "def")) + JS.getp(self.baseStats, "spa")) + JS.getp(self.baseStats, "spd")) + JS.getp(self.baseStats, "spe"))
	self.weightkg = (JS.getp(data, "weightkg") if JS.truthy(JS.getp(data, "weightkg")) else 0)
	self.weighthg = (self.weightkg * 10)
	self.heightm = (JS.getp(data, "heightm") if JS.truthy(JS.getp(data, "heightm")) else 0)
	self.color = (JS.getp(data, "color") if JS.truthy(JS.getp(data, "color")) else "")
	self.isCosmeticForme = (JS.getp(data, "isCosmeticForme") if JS.truthy(JS.getp(data, "isCosmeticForme")) else null)
	self.tags = (JS.getp(data, "tags") if JS.truthy(JS.getp(data, "tags")) else [])
	self.unreleasedHidden = (JS.getp(data, "unreleasedHidden") if JS.truthy(JS.getp(data, "unreleasedHidden")) else false)
	self.maleOnlyHidden = (not not (JS.truthy(JS.getp(data, "maleOnlyHidden"))))
	self.maxHP = (JS.getp(data, "maxHP") if JS.truthy(JS.getp(data, "maxHP")) else null)
	var _t1 = self.forme.contains("Mega")
	self.isMega = (_t1 if (_t1) else null)
	var _t2 = (self.forme == "Primal")
	self.isPrimal = (_t2 if (_t2) else null)
	self.canGigantamax = (JS.getp(data, "canGigantamax") if JS.truthy(JS.getp(data, "canGigantamax")) else null)
	self.gmaxUnreleased = (not not (JS.truthy(JS.getp(data, "gmaxUnreleased"))))
	self.cannotDynamax = (not not (JS.truthy(JS.getp(data, "cannotDynamax"))))
	self.battleOnly = (JS.getp(data, "battleOnly") if JS.truthy(JS.getp(data, "battleOnly")) else ((self.baseSpecies if ((self.isMega) or (self.isPrimal)) else null)))
	self.changesFrom = (JS.getp(data, "changesFrom") if JS.truthy(JS.getp(data, "changesFrom")) else ((self.battleOnly if (not JS.seq(self.battleOnly, self.baseSpecies)) else self.baseSpecies)))
	if (self.changesFrom is Array):
		self.changesFrom = JS.getp(self.changesFrom, 0)
	self.pokemonGoData = (JS.getp(data, "pokemonGoData") if JS.truthy(JS.getp(data, "pokemonGoData")) else null)
	if ((not (JS.truthy(self.gen))) and ((self.num >= 1))):
		if (((self.num >= 906)) or (self.forme.contains("Paldea"))):
			self.gen = 9
		elif (((self.num >= 810)) or (JS.includes(["Gmax", "Galar", "Galar-Zen", "Hisui"], self.forme))):
			self.gen = 8
		elif (((((self.num >= 722)) or (self.forme.begins_with("Alola")))) or ((self.forme == "Starter"))):
			self.gen = 7
		elif (((((self.num >= 650)) or (self.isMega))) or (self.isPrimal)):
			self.gen = 6
		elif (self.num >= 494):
			self.gen = 5
		elif (self.num >= 387):
			self.gen = 4
		elif (self.num >= 252):
			self.gen = 3
		elif (self.num >= 152):
			self.gen = 2
		else:
			self.gen = 1
	PSDexDataMod.assignMissingFields(self, data)

