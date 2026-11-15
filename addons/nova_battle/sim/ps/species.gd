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
const _CTOR_FIELDS_PSSpecies = {"abilities": true, "addedType": true, "baseForme": true, "baseSpecies": true, "baseStats": true, "battleOnly": true, "bst": true, "canGigantamax": true, "canHatch": true, "cannotDynamax": true, "changesFrom": true, "color": true, "cosmeticFormes": true, "doublesTier": true, "effectType": true, "eggGroups": true, "evoLevel": true, "evoMove": true, "evoType": true, "evos": true, "forme": true, "formeOrder": true, "fullname": true, "gender": true, "genderRatio": true, "gmaxUnreleased": true, "heightm": true, "isCosmeticForme": true, "isMega": true, "isPrimal": true, "maleOnlyHidden": true, "maxHP": true, "natDexTier": true, "nfe": true, "otherFormes": true, "pokemonGoData": true, "prevo": true, "requiredItem": true, "requiredItems": true, "spriteid": true, "tags": true, "tier": true, "types": true, "unreleasedHidden": true, "weighthg": true, "weightkg": true}

func _init(data = null) -> void:
	if PSObject._skip_init:
		return
	super(data)
	JS.setp(self, "fullname", ("pokemon: " + JS.string(JS.getp(data, "name"))))
	JS.setp(self, "effectType", "Pokemon")
	JS.setp(self, "baseSpecies", (JS.getp(data, "baseSpecies") if JS.truthy(JS.getp(data, "baseSpecies")) else JS.getp(self, "name")))
	JS.setp(self, "forme", (JS.getp(data, "forme") if JS.truthy(JS.getp(data, "forme")) else ""))
	JS.setp(self, "baseForme", (JS.getp(data, "baseForme") if JS.truthy(JS.getp(data, "baseForme")) else ""))
	JS.setp(self, "cosmeticFormes", (JS.getp(data, "cosmeticFormes") if JS.truthy(JS.getp(data, "cosmeticFormes")) else null))
	JS.setp(self, "otherFormes", (JS.getp(data, "otherFormes") if JS.truthy(JS.getp(data, "otherFormes")) else null))
	JS.setp(self, "formeOrder", (JS.getp(data, "formeOrder") if JS.truthy(JS.getp(data, "formeOrder")) else null))
	JS.setp(self, "spriteid", (JS.getp(data, "spriteid") if JS.truthy(JS.getp(data, "spriteid")) else ((JS.string(PSDexDataMod.toID(JS.getp(self, "baseSpecies"))) + ((("-" + JS.string(PSDexDataMod.toID(JS.getp(self, "forme")))) if (not JS.seq(JS.getp(self, "baseSpecies"), JS.getp(self, "name"))) else ""))))))
	JS.setp(self, "abilities", (JS.getp(data, "abilities") if JS.truthy(JS.getp(data, "abilities")) else {"0": ""}))
	JS.setp(self, "types", (JS.getp(data, "types") if JS.truthy(JS.getp(data, "types")) else ["???"]))
	JS.setp(self, "addedType", (JS.getp(data, "addedType") if JS.truthy(JS.getp(data, "addedType")) else null))
	JS.setp(self, "prevo", (JS.getp(data, "prevo") if JS.truthy(JS.getp(data, "prevo")) else ""))
	JS.setp(self, "tier", (JS.getp(data, "tier") if JS.truthy(JS.getp(data, "tier")) else ""))
	JS.setp(self, "doublesTier", (JS.getp(data, "doublesTier") if JS.truthy(JS.getp(data, "doublesTier")) else ""))
	JS.setp(self, "natDexTier", (JS.getp(data, "natDexTier") if JS.truthy(JS.getp(data, "natDexTier")) else ""))
	JS.setp(self, "evos", (JS.getp(data, "evos") if JS.truthy(JS.getp(data, "evos")) else []))
	JS.setp(self, "evoType", (JS.getp(data, "evoType") if JS.truthy(JS.getp(data, "evoType")) else null))
	JS.setp(self, "evoMove", (JS.getp(data, "evoMove") if JS.truthy(JS.getp(data, "evoMove")) else null))
	JS.setp(self, "evoLevel", (JS.getp(data, "evoLevel") if JS.truthy(JS.getp(data, "evoLevel")) else null))
	JS.setp(self, "nfe", (JS.getp(data, "nfe") if JS.truthy(JS.getp(data, "nfe")) else false))
	JS.setp(self, "eggGroups", (JS.getp(data, "eggGroups") if JS.truthy(JS.getp(data, "eggGroups")) else []))
	JS.setp(self, "canHatch", (JS.getp(data, "canHatch") if JS.truthy(JS.getp(data, "canHatch")) else false))
	JS.setp(self, "gender", (JS.getp(data, "gender") if JS.truthy(JS.getp(data, "gender")) else ""))
	JS.setp(self, "genderRatio", (JS.getp(data, "genderRatio") if JS.truthy(JS.getp(data, "genderRatio")) else (({"M": 1, "F": 0} if (JS.getp(self, "gender") == "M") else ({"M": 0, "F": 1} if (JS.getp(self, "gender") == "F") else ({"M": 0, "F": 0} if (JS.getp(self, "gender") == "N") else {"M": 0.5, "F": 0.5}))))))
	JS.setp(self, "requiredItem", (JS.getp(data, "requiredItem") if JS.truthy(JS.getp(data, "requiredItem")) else null))
	JS.setp(self, "requiredItems", (JS.getp(data, "requiredItems") if JS.truthy(JS.getp(data, "requiredItems")) else (([JS.getp(self, "requiredItem")] if JS.getp(self, "requiredItem") else null))))
	JS.setp(self, "baseStats", (JS.getp(data, "baseStats") if JS.truthy(JS.getp(data, "baseStats")) else {"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0}))
	JS.setp(self, "bst", (((((JS.getp(JS.getp(self, "baseStats"), "hp") + JS.getp(JS.getp(self, "baseStats"), "atk")) + JS.getp(JS.getp(self, "baseStats"), "def")) + JS.getp(JS.getp(self, "baseStats"), "spa")) + JS.getp(JS.getp(self, "baseStats"), "spd")) + JS.getp(JS.getp(self, "baseStats"), "spe")))
	JS.setp(self, "weightkg", (JS.getp(data, "weightkg") if JS.truthy(JS.getp(data, "weightkg")) else 0))
	JS.setp(self, "weighthg", (JS.getp(self, "weightkg") * 10))
	JS.setp(self, "heightm", (JS.getp(data, "heightm") if JS.truthy(JS.getp(data, "heightm")) else 0))
	JS.setp(self, "color", (JS.getp(data, "color") if JS.truthy(JS.getp(data, "color")) else ""))
	JS.setp(self, "isCosmeticForme", (JS.getp(data, "isCosmeticForme") if JS.truthy(JS.getp(data, "isCosmeticForme")) else null))
	JS.setp(self, "tags", (JS.getp(data, "tags") if JS.truthy(JS.getp(data, "tags")) else []))
	JS.setp(self, "unreleasedHidden", (JS.getp(data, "unreleasedHidden") if JS.truthy(JS.getp(data, "unreleasedHidden")) else false))
	JS.setp(self, "maleOnlyHidden", (not not (JS.truthy(JS.getp(data, "maleOnlyHidden")))))
	JS.setp(self, "maxHP", (JS.getp(data, "maxHP") if JS.truthy(JS.getp(data, "maxHP")) else null))
	var _t1 = JS.getp(self, "forme").contains("Mega")
	JS.setp(self, "isMega", (_t1 if (_t1) else null))
	var _t2 = (JS.getp(self, "forme") == "Primal")
	JS.setp(self, "isPrimal", (_t2 if (_t2) else null))
	JS.setp(self, "canGigantamax", (JS.getp(data, "canGigantamax") if JS.truthy(JS.getp(data, "canGigantamax")) else null))
	JS.setp(self, "gmaxUnreleased", (not not (JS.truthy(JS.getp(data, "gmaxUnreleased")))))
	JS.setp(self, "cannotDynamax", (not not (JS.truthy(JS.getp(data, "cannotDynamax")))))
	JS.setp(self, "battleOnly", (JS.getp(data, "battleOnly") if JS.truthy(JS.getp(data, "battleOnly")) else ((JS.getp(self, "baseSpecies") if ((JS.getp(self, "isMega")) or (JS.getp(self, "isPrimal"))) else null))))
	JS.setp(self, "changesFrom", (JS.getp(data, "changesFrom") if JS.truthy(JS.getp(data, "changesFrom")) else ((JS.getp(self, "battleOnly") if (not JS.seq(JS.getp(self, "battleOnly"), JS.getp(self, "baseSpecies"))) else JS.getp(self, "baseSpecies")))))
	if (JS.getp(self, "changesFrom") is Array):
		JS.setp(self, "changesFrom", JS.getp(JS.getp(self, "changesFrom"), 0))
	JS.setp(self, "pokemonGoData", (JS.getp(data, "pokemonGoData") if JS.truthy(JS.getp(data, "pokemonGoData")) else null))
	if ((not (JS.truthy(JS.getp(self, "gen")))) and ((JS.to_num(JS.getp(self, "num")) >= 1))):
		if (((JS.to_num(JS.getp(self, "num")) >= 906)) or (JS.getp(self, "forme").contains("Paldea"))):
			JS.setp(self, "gen", 9)
		elif (((JS.to_num(JS.getp(self, "num")) >= 810)) or (JS.includes(["Gmax", "Galar", "Galar-Zen", "Hisui"], JS.getp(self, "forme")))):
			JS.setp(self, "gen", 8)
		elif (((((JS.to_num(JS.getp(self, "num")) >= 722)) or (JS.getp(self, "forme").begins_with("Alola")))) or ((JS.getp(self, "forme") == "Starter"))):
			JS.setp(self, "gen", 7)
		elif (((((JS.to_num(JS.getp(self, "num")) >= 650)) or (JS.getp(self, "isMega")))) or (JS.getp(self, "isPrimal"))):
			JS.setp(self, "gen", 6)
		elif (JS.to_num(JS.getp(self, "num")) >= 494):
			JS.setp(self, "gen", 5)
		elif (JS.to_num(JS.getp(self, "num")) >= 387):
			JS.setp(self, "gen", 4)
		elif (JS.to_num(JS.getp(self, "num")) >= 252):
			JS.setp(self, "gen", 3)
		elif (JS.to_num(JS.getp(self, "num")) >= 152):
			JS.setp(self, "gen", 2)
		else:
			JS.setp(self, "gen", 1)
	PSDexDataMod.assignMissingFields(self, data)

