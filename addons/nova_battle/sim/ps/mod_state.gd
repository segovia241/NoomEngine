class_name PSStateMod
extends RefCounted
## GENERADO por ts2gd.js: código de nivel superior de pokemon-showdown/sim/state.ts.

static var POSITIONS = null
static var BATTLE = null
static var FIELD = null
static var SIDE = null
static var POKEMON = null
static var CHOICE = null
static var ACTIVE_MOVE = null
static var State = null

static func _static_init() -> void:
	POSITIONS = "abcdefghijklmnopqrstuvwx"
	BATTLE = JSSet.new(["dex", "gen", "ruleTable", "id", "log", "inherit", "format", "teamGenerator", "HIT_SUBSTITUTE", "NOT_FAIL", "FAIL", "SILENT_FAIL", "field", "sides", "prng", "hints", "deserialized", "queue", "actions"])
	FIELD = JSSet.new(["id", "battle"])
	SIDE = JSSet.new(["battle", "team", "pokemon", "choice", "activeRequest"])
	POKEMON = JSSet.new(["side", "battle", "set", "name", "fullname", "id", "happiness", "level", "pokeball", "baseMoveSlots"])
	CHOICE = JSSet.new(["switchIns"])
	ACTIVE_MOVE = JSSet.new(["move"])
	State = PSState.new()

