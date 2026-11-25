class_name PSDexMod
extends RefCounted
## GENERADO por ts2gd.js: código de nivel superior de pokemon-showdown/sim/dex.ts.

static var BASE_MOD = null
static var DATA_DIR = null
static var MODS_DIR = null
static var dexes = null
static var DATA_TYPES = null
static var DATA_FILES = null
static var toID = null
static var Dex = null

static func _static_init() -> void:
	BASE_MOD = "gen9"
	DATA_DIR = "res://combate/dex_data"
	MODS_DIR = "res://combate/dex_mods"
	dexes = {}
	DATA_TYPES = ["Abilities", "Rulesets", "FormatsData", "Items", "Learnsets", "Moves", "Natures", "Pokedex", "Scripts", "Conditions", "TypeChart", "PokemonGoData"]
	DATA_FILES = {"Abilities": "abilities", "Rulesets": "rulesets", "FormatsData": "formats-data", "Items": "items", "Learnsets": "learnsets", "Moves": "moves", "Natures": "natures", "Pokedex": "pokedex", "PokemonGoData": "pokemongo", "Scripts": "scripts", "Conditions": "conditions", "TypeChart": "typechart"}
	toID = PSDexDataMod.toID
	JS.setp(PSDexMod.dexes, "base", PSModdedDex.new())
	JS.setp(PSDexMod.dexes, PSDexMod.BASE_MOD, JS.getp(PSDexMod.dexes, "base"))
	Dex = JS.getp(PSDexMod.dexes, "base")

