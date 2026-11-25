class_name PSDexStats
extends PSObject
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/dex-data.ts (DexStats).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var shortNames = null
var mediumNames = null
var names = null

func _init(dex = null) -> void:
	if PSObject._skip_init:
		return
	if (not JS.seq(dex.gen, 1)):
		self.shortNames = {"__proto__": JS.NULL, "hp": "HP", "atk": "Atk", "def": "Def", "spa": "SpA", "spd": "SpD", "spe": "Spe"}
		self.mediumNames = {"__proto__": JS.NULL, "hp": "HP", "atk": "Attack", "def": "Defense", "spa": "Sp. Atk", "spd": "Sp. Def", "spe": "Speed"}
		self.names = {"__proto__": JS.NULL, "hp": "HP", "atk": "Attack", "def": "Defense", "spa": "Special Attack", "spd": "Special Defense", "spe": "Speed"}
	else:
		self.shortNames = {"__proto__": JS.NULL, "hp": "HP", "atk": "Atk", "def": "Def", "spa": "Spc", "spd": "[SpD]", "spe": "Spe"}
		self.mediumNames = {"__proto__": JS.NULL, "hp": "HP", "atk": "Attack", "def": "Defense", "spa": "Special", "spd": "[Sp. Def]", "spe": "Speed"}
		self.names = {"__proto__": JS.NULL, "hp": "HP", "atk": "Attack", "def": "Defense", "spa": "Special", "spd": "[Special Defense]", "spe": "Speed"}

func getID(name_ = null):
	if (name_ == "Spd"):
		return "spe"
	var id = PSDexDataMod.toID(name_)
	if JS.getp(PSDexDataMod.reverseCache, id):
		return JS.getp(PSDexDataMod.reverseCache, id)
	if JS.includes(PSDexDataMod.idsCache, id):
		return id
	return JS.NULL

func ids():
	return PSDexDataMod.idsCache

