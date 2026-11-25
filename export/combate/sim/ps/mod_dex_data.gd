class_name PSDexDataMod
extends RefCounted
## GENERADO por ts2gd.js: código de nivel superior de pokemon-showdown/sim/dex-data.ts.

static var OTHER_NAME_TABLES = null
static var EMPTY_NATURE = null
static var EMPTY_TYPE_INFO = null
static var idsCache = null
static var reverseCache = null

static func _static_init() -> void:
	OTHER_NAME_TABLES = ["TypeNames", "NatureNames", "GenderNames", "EggGroupNames", "ColorNames", "StatusNames", "TargetNames", "StatNames", "StatMediumNames", "StatShortNames"]
	EMPTY_NATURE = PSUtils.deepFreeze(PSNature.new({"name": "", "exists": false}))
	EMPTY_TYPE_INFO = PSUtils.deepFreeze(PSTypeInfo.new({"name": "", "id": "", "exists": false, "effectType": "EffectType"}))
	idsCache = ["hp", "atk", "def", "spa", "spd", "spe"]
	reverseCache = {"__proto": JS.NULL, "hitpoints": "hp", "attack": "atk", "defense": "def", "specialattack": "spa", "spatk": "spa", "spattack": "spa", "specialatk": "spa", "special": "spa", "spc": "spa", "specialdefense": "spd", "spdef": "spd", "spdefense": "spd", "specialdef": "spd", "speed": "spe"}

static func toID(text = null):
	if (not (JS.type_of(text) == "string")):
		if JS.truthy(text):
			var _t1 = (JS.getp(text, "id") if JS.truthy(JS.getp(text, "id")) else JS.getp(text, "userid"))
			var _t2 = (_t1 if JS.truthy(_t1) else JS.getp(text, "roomid"))
			text = (_t2 if JS.truthy(_t2) else text)
		if (JS.type_of(text) == "number"):
			text = (JS.string(text))
		elif (not (JS.type_of(text) == "string")):
			return ""
	return JS.call_method(JS.call_method(text, "toLowerCase", []), "replace", [JS.regex("[^a-z0-9]+", "g"), ""])

static func assignMissingFields(self_ = null, data = null):
	for _k1 in JS.keys(data):
		var k = _k1
		if JS.has_key(self_, k):
			continue
		JS.setp(self_, k, JS.getp(data, k))

