class_name BattleMove
extends RefCounted
## Datos estáticos de un movimiento (data/moves.ts). La lógica (callbacks) vive
## en BattleMoveCallbacks / BattleEffects y se enlaza por `id`.

var id: String = ""
var name: String = ""
var num: int = 0
var type: String = "Normal"
var category: String = "Status" # Physical | Special | Status
var base_power: int = 0
## 0 = nunca falla ("true" en Showdown), si no el porcentaje.
var accuracy: int = 100
var always_hits: bool = false
var pp: int = 5
var priority: int = 0
var target: String = "normal"
var flags: Dictionary = {}
var crit_ratio: int = 1
var secondary: Dictionary = {}
var secondaries: Array = []
var drain: Array = []
var recoil: Array = []
var heal: Array = []
var status: String = ""
var volatile_status: String = ""
var boosts: Dictionary = {}
var self_boost: Dictionary = {}
var multihit: Variant = null
## Movimiento Z / Max. En Showdown `isZ` es el id del cristal Z y `isMax` el
## nombre del Pokémon Gigamax (o true para los Max genéricos).
var is_z: bool = false
var z_crystal: String = ""
var is_max: bool = false
var max_pokemon: String = ""
var is_nonstandard: String = ""
var raw: Dictionary = {}


static func from_dict(key: String, d: Dictionary) -> BattleMove:
	var m := BattleMove.new()
	m.raw = d
	m.id = key
	m.name = d.get("name", key)
	m.num = int(d.get("num", 0))
	m.type = d.get("type", "Normal")
	m.category = d.get("category", "Status")
	m.base_power = int(d.get("basePower", 0))
	# accuracy: true (nunca falla) | número
	var acc: Variant = d.get("accuracy", 100)
	m.always_hits = acc is bool and acc
	m.accuracy = 0 if m.always_hits else int(acc)
	m.pp = int(d.get("pp", 5))
	m.priority = int(d.get("priority", 0))
	m.target = d.get("target", "normal")
	m.flags = d.get("flags", {})
	m.crit_ratio = int(d.get("critRatio", 1))
	m.secondary = d.get("secondary", {}) if d.get("secondary") is Dictionary else {}
	m.secondaries = d.get("secondaries", []) if d.get("secondaries") is Array else []
	m.drain = d.get("drain", [])
	m.recoil = d.get("recoil", [])
	m.heal = d.get("heal", [])
	m.status = d.get("status", "")
	m.volatile_status = d.get("volatileStatus", "")
	m.boosts = d.get("boosts", {})
	m.self_boost = d.get("self", {}).get("boosts", {}) if d.get("self") is Dictionary else {}
	m.multihit = d.get("multihit", null)
	var z: Variant = d.get("isZ", false)
	m.is_z = z is String or (z is bool and z)
	m.z_crystal = z if z is String else ""
	var mx: Variant = d.get("isMax", false)
	m.is_max = mx is String or (mx is bool and mx)
	m.max_pokemon = mx if mx is String else ""
	m.is_nonstandard = str(d.get("isNonstandard", "")) if d.get("isNonstandard") != null else ""
	return m


func has_flag(flag: String) -> bool:
	return flags.has(flag)


func is_status() -> bool:
	return category == "Status"


## PP máximos con 3 PP Ups (como Pokemon.baseMoveSlots).
func get_max_pp(pp_ups: int = 3) -> int:
	if raw.get("noPPBoosts", false):
		return pp
	return int(pp * (5 + pp_ups) / 5.0)
