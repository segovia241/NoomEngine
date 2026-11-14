extends RefCounted
## Convierte los JSON exportados de Showdown (tools/battle/data/gen9) en los resources de
## res://data/dex/<tabla>/<id>.tres. Lo usan tools/battle/build_dex.gd y las pruebas.
##
## Reglas de conversión de cada campo de Showdown:
## - Si tiene propiedad propia en el resource -> se asigna (MAPPINGS / _apply_*).
## - Clave de evento con valor constante (onCriticalHit: false...) -> event_constants.
## - "onXxxPriority" / "onXxxOrder" / "onXxxSubOrder" -> event_priorities.
## - Cualquier otra -> extra (no se pierde nada; false/null = ausente en Showdown).

const SRC_DIR := "res://tools/battle/data/gen9"
const EVENTS_SCRIPT := "res://addons/nova_battle/effects/battle_events.gd"
const CUSTOM_DIR := "res://addons/nova_battle/dex"

## Campos comunes de BattleDexEntry.
const BASE_KEYS := ["id", "name", "num", "gen", "isNonstandard"]
## Campos de Showdown que no aportan nada al resource.
const DROP_KEYS := ["effectType"]

## Showdown -> propiedad (conversión directa por tipo de la propiedad).
const MAPPINGS := {
	"types": {"damage_taken": "damage_taken", "hp_ivs": "hp_ivs", "hp_dvs": "hp_dvs"},
	"natures": {"plus": "plus", "minus": "minus"},
	"abilities": {"rating": "rating", "suppressWeather": "suppress_weather"},
	"items": {
		"isBerry": "is_berry", "isGem": "is_gem", "isPokeball": "is_pokeball", "isChoice": "is_choice",
		"isPrimalOrb": "is_primal_orb", "ignoreKlutz": "ignore_klutz", "fling": "fling",
		"megaStone": "mega_stone", "itemUser": "item_user", "forcedForme": "forced_forme",
		"zMoveFrom": "z_move_from", "zMoveType": "z_move_type", "boosts": "boosts", "tags": "tags",
	},
	"conditions": {"duration": "duration", "counterMax": "counter_max", "noCopy": "no_copy", "effectType": "effect_type"},
	"moves": {
		"category": "category", "basePower": "base_power", "pp": "pp", "noPPBoosts": "no_pp_boosts",
		"priority": "priority", "target": "target", "critRatio": "crit_ratio", "boosts": "boosts",
		"status": "status", "volatileStatus": "volatile_status",
		"sideCondition": "side_condition", "slotCondition": "slot_condition", "pseudoWeather": "pseudo_weather",
		"weather": "weather", "terrain": "terrain", "drain": "drain", "recoil": "recoil", "heal": "heal",
		"forceSwitch": "force_switch", "selfdestruct": "selfdestruct",
	},
	"species": {
		"baseStats": "base_stats", "weightkg": "weight_kg", "heightm": "height_m", "color": "color",
		"gender": "gender", "genderRatio": "gender_ratio", "eggGroups": "egg_groups", "tags": "tags",
		"baseSpecies": "base_species", "forme": "forme", "baseForme": "base_forme", "otherFormes": "other_formes",
		"changesFrom": "changes_from", "isMega": "is_mega", "isPrimal": "is_primal",
		"requiredItem": "required_item", "requiredItems": "required_items", "requiredAbility": "required_ability",
		"requiredMove": "required_move", "requiredTeraType": "required_tera_type",
		"canGigantamax": "can_gigantamax", "cannotDynamax": "cannot_dynamax", "prevo": "prevo", "evos": "evos",
		"evoLevel": "evo_level", "evoType": "evo_type", "evoItem": "evo_item", "evoMove": "evo_move",
		"evoCondition": "evo_condition", "nfe": "nfe",
	},
}
const SCRIPTS := {
	"types": "res://addons/nova_battle/data/battle_type.gd",
	"natures": "res://addons/nova_battle/data/battle_nature.gd",
	"abilities": "res://addons/nova_battle/data/battle_ability.gd",
	"items": "res://addons/nova_battle/data/battle_item.gd",
	"conditions": "res://addons/nova_battle/data/battle_condition.gd",
	"moves": "res://addons/nova_battle/data/battle_move.gd",
	"species": "res://addons/nova_battle/data/battle_species.gd",
}
const SECONDARY_SCRIPT := "res://addons/nova_battle/data/battle_secondary.gd"

var out_dir: String = "res://data/dex"
var events: Dictionary = {}      # nombre Showdown -> método GDScript
var callbacks: Dictionary = {}   # tabla -> id -> [callbacks]
var learnsets: Dictionary = {}
var saved: Dictionary = {}       # tabla -> id -> resource ya guardado (para refs)
var errors: PackedStringArray = PackedStringArray()


static func load_json(name: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(SRC_DIR.path_join(name + ".json")))


## Nombre de método GDScript para un evento de Showdown.
static func to_method(showdown_name: String) -> String:
	return showdown_name.to_snake_case()


func build_all() -> void:
	events = {}
	for e in load_json("events"):
		events[e] = to_method(e)
	write_events_script()
	callbacks = load_json("callbacks")
	learnsets = load_json("learnsets")
	for table in BattleDex.TABLES:
		var data: Dictionary = load_json(table)
		for id in data:
			var res := build_entry(table, id, data[id])
			if res != null:
				save_entry(table, id, res)
		print("%-11s %d" % [table, data.size()])


## Genera addons/nova_battle/effects/battle_events.gd con la lista de eventos válidos.
func write_events_script() -> void:
	var lines := PackedStringArray([
		"class_name BattleEvents",
		"extends RefCounted",
		"## Eventos de Showdown (EventMethods, ConditionData y MoveEventMethods) y el nombre",
		"## del método GDScript que los implementa. Archivo GENERADO por tools/battle/dex_builder.gd.",
		"",
		"## Equivale al `return null` de Showdown, que NO es lo mismo que no devolver nada:",
		"## en onTryHit, onSetStatus, onTryMove... bloquea la acción sin mostrar mensaje.",
		"## En GDScript, devolver `null` significa \"undefined\" (el evento sigue igual).",
		"const NULL: StringName = &\"__showdown_null__\"",
		"",
		"const METHODS: Dictionary[StringName, StringName] = {",
	])
	var keys: Array = events.keys()
	keys.sort()
	for k in keys:
		lines.append("\t&\"%s\": &\"%s\"," % [k, events[k]])
	lines.append("}")
	lines.append("")
	lines.append("static var _methods: Dictionary = {}")
	lines.append("")
	lines.append("")
	lines.append("## Método GDScript del evento (\"onBasePower\" -> &\"on_base_power\"); vacío si no existe.")
	lines.append("static func method_name(event: StringName) -> StringName:")
	lines.append("\treturn METHODS.get(event, &\"\")")
	lines.append("")
	lines.append("")
	lines.append("## true si `method` es el nombre de método de algún evento.")
	lines.append("static func is_method(method: StringName) -> bool:")
	lines.append("\tif _methods.is_empty():")
	lines.append("\t\tfor k in METHODS:")
	lines.append("\t\t\t_methods[METHODS[k]] = k")
	lines.append("\treturn _methods.has(method)")
	lines.append("")
	lines.append("")
	lines.append("## Evento de Showdown que implementa un método (&\"on_base_power\" -> &\"onBasePower\").")
	lines.append("static func event_name(method: StringName) -> StringName:")
	lines.append("\tis_method(method)")
	lines.append("\treturn _methods.get(method, &\"\")")
	var f := FileAccess.open(EVENTS_SCRIPT, FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\n")
	f.close()


## Crea el resource de una entrada a partir de su JSON de Showdown.
func build_entry(table: String, id: String, d: Dictionary) -> BattleDexEntry:
	var res: BattleDexEntry = _instantiate(table, CUSTOM_DIR.path_join(table).path_join(id + ".gd"))
	_apply_base(res, id, d)
	var mapping: Dictionary = MAPPINGS[table]
	for key in d:
		if key in BASE_KEYS or key in DROP_KEYS and not mapping.has(key):
			continue
		if mapping.has(key):
			_set_prop(res, mapping[key], d[key], "%s/%s.%s" % [table, id, key])
		elif not _apply_special(table, res, key, d[key], d):
			_apply_generic(res, key, d[key])
	if table == "species" and learnsets.has(id):
		_set_prop(res, "learnset", learnsets[id], "species/%s.learnset" % id)
	if res is BattleEventEffect:
		_fill_pending(res, callbacks.get(table, {}).get(id, []), "")
	return res


func save_entry(table: String, id: String, res: Resource) -> void:
	var dir := out_dir.path_join(table)
	DirAccess.make_dir_recursive_absolute(dir)
	var path := dir.path_join(id + ".tres")
	# Conserva el UID si el archivo ya existía (diffs estables al regenerar).
	var uid: int = ResourceLoader.get_resource_uid(path) if FileAccess.file_exists(path) else ResourceUID.INVALID_ID
	var err := ResourceSaver.save(res, path)
	if err != OK:
		errors.append("No se pudo guardar %s (%d)" % [path, err])
		return
	res.take_over_path(path)   # las refs posteriores (movimiento -> tipo) se guardan como ext_resource
	if uid != ResourceUID.INVALID_ID and ResourceLoader.get_resource_uid(path) != uid:
		ResourceSaver.set_uid(path, uid)
	if not saved.has(table):
		saved[table] = {}
	saved[table][id] = res


# --- conversión ---------------------------------------------------------------

func _instantiate(table: String, custom_path: String) -> Resource:
	var script: Script = load(custom_path) if ResourceLoader.exists(custom_path) else load(SCRIPTS[table])
	return script.new()


func _apply_base(res: BattleDexEntry, id: String, d: Dictionary) -> void:
	res.id = StringName(id)
	res.name = String(d.get("name", id))
	res.num = int(d.get("num", 0))
	res.gen = int(d.get("gen", 0))
	var ns: Variant = d.get("isNonstandard", null)
	res.is_nonstandard = "" if ns == null else str(ns)


## Campos que necesitan una conversión propia. Devuelve true si la aplicó.
func _apply_special(table: String, res: Resource, key: String, v: Variant, d: Dictionary) -> bool:
	match table:
		"abilities":
			match key:
				"flags": res.flags = PackedStringArray((v as Dictionary).keys()); return true
				"condition": res.condition = _embedded_condition(table, String(d["id"]), v); return true
		"items":
			match key:
				"naturalGift":
					res.natural_gift_power = int(v.get("basePower", 0))
					res.natural_gift_type = String(v.get("type", ""))
					return true
				"zMove":
					res.is_z_crystal = v is String or (v is bool and v)
					res.z_move = v if v is String else ""
					return true
				"condition": res.condition = _embedded_condition(table, String(d["id"]), v); return true
		"moves":
			match key:
				"type": res.type = _ref("types", v); return true
				"accuracy":
					res.always_hits = v is bool and v
					res.accuracy = 0 if res.always_hits else int(v)
					return true
				"flags": res.flags = PackedStringArray((v as Dictionary).keys()); return true
				"secondaries":
					var arr: Array[BattleSecondary] = []
					for s in v:
						arr.append(_secondary(s))
					res.secondaries = arr
					return true
				"secondary": return true   # = secondaries[0] en Showdown; se guarda solo `secondaries`.
				"self": res.self_effect = _secondary(v); return true
				"multihit":
					res.multihit = PackedInt32Array(v) if v is Array else PackedInt32Array([int(v), int(v)])
					return true
				"selfSwitch": res.self_switch = "true" if v is bool and v else ("" if v is bool else str(v)); return true
				"ohko": res.ohko = "true" if v is bool and v else ("" if v is bool else str(v)); return true
				"condition": res.condition = _embedded_condition(table, String(d["id"]), v); return true
				"isZ":
					res.is_z = v is String or (v is bool and v)
					res.z_crystal = v if v is String else ""
					return true
				"isMax":
					res.is_max = v is String or (v is bool and v)
					res.max_pokemon = v if v is String else ""
					return true
				"zMove":
					res.z_move_power = int(v.get("basePower", 0))
					res.z_move_effect = String(v.get("effect", ""))
					if v.has("boost"):
						_set_prop(res, "z_move_boosts", v["boost"], "moves/%s.zMove.boost" % d["id"])
					return true
				"selfBoost":   # {boosts: {...}}: se aplica una vez tras todos los golpes
					_set_prop(res, "self_boost", v.get("boosts", {}), "moves/%s.selfBoost" % d["id"])
					for k2 in v:
						if k2 != "boosts":
							res.extra["selfBoost." + k2] = v[k2]
					return true
				"maxMove": res.max_move_power = int(v.get("basePower", 0)); return true
		"species":
			match key:
				"types":
					var arr: Array[BattleType] = []
					for t in v:
						arr.append(_ref("types", t))
					res.types = arr
					return true
				"abilities":
					var ab: Dictionary[String, BattleAbility] = {}
					for slot in v:
						var a := _ref("abilities", v[slot]) as BattleAbility
						if a != null:
							ab[slot] = a
						else:
							res.extra["ability_" + slot] = v[slot]   # habilidad fuera del Dex
					res.abilities = ab
					return true
				"battleOnly": res.battle_only = PackedStringArray(v if v is Array else [v]); return true
	return false


func _apply_generic(res: Resource, key: String, v: Variant) -> void:
	if events.has(key):
		if res is BattleEventEffect:
			res.event_constants[StringName(key)] = v
			return
	elif key.begins_with("on") and (key.ends_with("Priority") or key.ends_with("Order")):
		if res is BattleEventEffect:
			res.event_priorities[StringName(key)] = int(v)
			return
	# false/null son el valor por defecto de Showdown (campo ausente): no se guardan.
	if v == null or (v is bool and not v):
		return
	res.extra[key] = v


func _set_prop(res: Object, prop: String, v: Variant, where: String) -> void:
	var current: Variant = res.get(prop)
	if current is Dictionary:
		var typed: Dictionary = current
		typed.clear()
		for k in v:
			typed[k] = v[k]
	elif current is PackedStringArray:
		res.set(prop, PackedStringArray(v))
	elif current is PackedInt32Array:
		res.set(prop, PackedInt32Array(v))
	elif current is int:
		res.set(prop, int(v))
	elif current is float:
		res.set(prop, float(v))
	elif current is bool:
		res.set(prop, bool(v))
	elif current is String:
		res.set(prop, str(v))
	else:
		res.set(prop, v)
	if typeof(res.get(prop)) != typeof(current):
		errors.append("Tipo inesperado en %s" % where)


func _secondary(s: Dictionary) -> BattleSecondary:
	var sec: BattleSecondary = load(SECONDARY_SCRIPT).new()
	for key in s:
		match key:
			"chance": sec.chance = int(s[key])
			"status": sec.status = str(s[key])
			"volatileStatus": sec.volatile_status = str(s[key])
			"boosts": _set_prop(sec, "boosts", s[key], "secondary.boosts")
			"sideCondition": sec.side_condition = str(s[key])
			"pseudoWeather": sec.pseudo_weather = str(s[key])
			"self":
				var inner: Dictionary = s[key]
				if inner.has("boosts"):
					_set_prop(sec, "self_boosts", inner["boosts"], "secondary.self.boosts")
				for k2 in inner:
					if k2 != "boosts":
						sec.extra["self." + k2] = inner[k2]
			_: sec.extra[key] = s[key]
	return sec


func _embedded_condition(owner_table: String, owner_id: String, c: Dictionary) -> BattleCondition:
	var cond: BattleCondition = _instantiate("conditions", CUSTOM_DIR.path_join(owner_table).path_join(owner_id + "_condition.gd"))
	var mapping: Dictionary = MAPPINGS["conditions"]
	for key in c:
		if mapping.has(key):
			_set_prop(cond, mapping[key], c[key], "%s/%s.condition.%s" % [owner_table, owner_id, key])
		elif key not in BASE_KEYS:
			_apply_generic(cond, key, c[key])
	var pending: PackedStringArray = PackedStringArray()
	for cb in callbacks.get(owner_table, {}).get(owner_id, []):
		if String(cb).begins_with("condition."):
			pending.append(String(cb).trim_prefix("condition."))
	_fill_pending(cond, pending, "")
	return cond


## pending_callbacks = callbacks de Showdown que el script del resource aún no implementa.
func _fill_pending(res: BattleEventEffect, names: Array, _prefix: String) -> void:
	var pending := PackedStringArray()
	for cb in names:
		var n := String(cb)
		if n.begins_with("condition."):
			continue   # van a la condición embebida
		if not n.contains(".") and res.has_method(to_method(n)):
			continue
		pending.append(n)
	res.pending_callbacks = pending


func _ref(table: String, name: Variant) -> BattleDexEntry:
	var id := BattleUtils.to_id(name)
	if saved.has(table) and saved[table].has(id):
		return saved[table][id]
	var path := out_dir.path_join(table).path_join(id + ".tres")
	if ResourceLoader.exists(path):
		return load(path)
	return null
