extends RefCounted
## Convierte los datos crudos de Showdown (tools/battle/data/gen9/*.json) en los resources
## de res://data/dex/<tabla>/<id>.tres usando BattleDexSchema (la misma tabla que usa el
## simulador para el camino inverso). Lo usan tools/battle/build_dex.gd y las pruebas.

const SRC_DIR := "res://tools/battle/data/gen9"
const EVENTS_SCRIPT := "res://addons/nova_battle/effects/battle_events.gd"
const CUSTOM_DIR := "res://addons/nova_battle/dex"

var out_dir: String = "res://data/dex"
var events: Dictionary = {}      # nombre Showdown -> método GDScript
var callbacks: Dictionary = {}   # tabla -> id -> [callbacks]
var learnsets: Dictionary = {}
var pokemongo: Dictionary = {}
var formats_data: Dictionary = {}
var saved: Dictionary = {}       # tabla -> id -> resource ya guardado (para refs)
var errors: PackedStringArray = PackedStringArray()


static func load_json(name: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(SRC_DIR.path_join(name + ".json")))


## Nombre de método GDScript para un evento de Showdown.
static func to_method(showdown_name: String) -> String:
	return showdown_name.to_snake_case()


func load_sources() -> void:
	events = {}
	for e in load_json("events"):
		events[e] = to_method(e)
	callbacks = load_json("callbacks")
	learnsets = load_json("learnsets")
	pokemongo = load_json("pokemongo")
	formats_data = load_json("formats_data")


func build_all() -> void:
	load_sources()
	write_events_script()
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
		"## (Es el mismo centinela que JS.NULL.)",
		"static var NULL: PackedByteArray = JS.NULL",
		"",
		"const METHODS: Dictionary[StringName, StringName] = {",
	])
	var keys: Array = events.keys()
	keys.sort()
	for k in keys:
		lines.append("\t&\"%s\": &\"%s\"," % [k, events[k]])
	lines.append_array(PackedStringArray([
		"}",
		"",
		"static var _methods: Dictionary = {}",
		"",
		"",
		"## Método GDScript del evento (\"onBasePower\" -> &\"on_base_power\"); vacío si no existe.",
		"static func method_name(event: StringName) -> StringName:",
		"\treturn METHODS.get(event, &\"\")",
		"",
		"",
		"## true si `method` es el nombre de método de algún evento.",
		"static func is_method(method: StringName) -> bool:",
		"\tif _methods.is_empty():",
		"\t\tfor k in METHODS:",
		"\t\t\t_methods[METHODS[k]] = k",
		"\treturn _methods.has(method)",
		"",
		"",
		"## Evento de Showdown que implementa un método (&\"on_base_power\" -> &\"onBasePower\").",
		"static func event_name(method: StringName) -> StringName:",
		"\tis_method(method)",
		"\treturn _methods.get(method, &\"\")",
	]))
	var f := FileAccess.open(EVENTS_SCRIPT, FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\n")
	f.close()


## Crea el resource de una entrada a partir de sus datos crudos de Showdown.
func build_entry(table: String, id: String, raw: Dictionary) -> BattleDexEntry:
	var script_path := CUSTOM_DIR.path_join(table).path_join(id + ".gd")
	var script: Script = load(script_path) if ResourceLoader.exists(script_path) else load(BattleDexSchema.SCRIPTS[table])
	var res: BattleDexEntry = script.new()
	BattleDexSchema.to_resource(table, id, raw, res, events, _ref)
	if table == "types" and res.name.is_empty():
		res.name = id.capitalize()   # Showdown le da el nombre en DexTypes.getByID
	if table == "species":
		var fd: Dictionary = formats_data.get(id, {})
		for k in fd:
			if BattleDexSchema.FORMATS_DATA_FIELDS.has(k):
				res.set(BattleDexSchema.FORMATS_DATA_FIELDS[k], String(fd[k]))
			elif k == "isNonstandard":
				res.is_nonstandard = "" if fd[k] == null else str(fd[k])
			else:
				res.extra["formatsData." + k] = fd[k]
		var ls: Dictionary = learnsets.get(id, {})
		for k in ls:
			if k == "learnset":
				var typed: Dictionary[StringName, PackedStringArray] = {}
				for mv in ls[k]:
					typed[StringName(mv)] = PackedStringArray(ls[k][mv])
				res.learnset = typed
			else:
				res.learnset_data[k] = ls[k]
		res.pokemon_go = pokemongo.get(id, {})
		res.pokemon_go_cosmetic = {}
		for forme in raw.get("cosmeticFormes", []):
			var re := RegEx.create_from_string("[^a-z0-9]")
			var fid := re.sub(String(forme).to_lower(), "", true)
			if pokemongo.has(fid):
				res.pokemon_go_cosmetic[fid] = pokemongo[fid]
		res.orphan_learnsets = {}
		for lid in learnsets:
			if String(lid).begins_with(id) and lid != id and not species_ids().has(lid) and _orphan_owner(lid) == id:
				res.orphan_learnsets[lid] = learnsets[lid]
	if res is BattleEventEffect:
		_fill_pending(res, callbacks.get(table, {}).get(id, []))
	return res


var _species_ids: Dictionary = {}


func species_ids() -> Dictionary:
	if _species_ids.is_empty():
		for k in load_json("species"):
			_species_ids[k] = true
	return _species_ids


## Especie dueña de un learnset huérfano: la de id más largo que es prefijo del suyo.
func _orphan_owner(lid: String) -> String:
	var best := ""
	for sid in species_ids():
		if lid.begins_with(sid) and String(sid).length() > best.length():
			best = sid
	return best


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


## pending_callbacks = callbacks de Showdown que el script de la entrada aún no implementa.
## Los anidados ("condition.onStart", "secondary.onHit") son métodos "condition__on_start".
func _fill_pending(res: BattleEventEffect, names: Array) -> void:
	var pending := PackedStringArray()
	for cb in names:
		var n := String(cb)
		if not res.has_method(callback_method(n)):
			pending.append(n)
	res.pending_callbacks = pending


## "condition.onStart" -> "condition__on_start"; "secondaries.0.onHit" -> "secondaries_0__on_hit".
static func callback_method(path: String) -> String:
	var parts := path.split(".")
	var last := to_method(parts[parts.size() - 1])
	var prefix := ""
	for i in parts.size() - 1:
		var p := parts[i]
		if p.is_valid_int():
			prefix += "_" + p
		else:
			prefix += ("__" if not prefix.is_empty() else "") + p
	return (prefix + "__" if not prefix.is_empty() else "") + last


func _ref(table: String, name: Variant) -> BattleDexEntry:
	var id := BattleUtils.to_id(name)
	if saved.has(table) and saved[table].has(id):
		return saved[table][id]
	var path := out_dir.path_join(table).path_join(id + ".tres")
	if ResourceLoader.exists(path):
		return load(path)
	return null
