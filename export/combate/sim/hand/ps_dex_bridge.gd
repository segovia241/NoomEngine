class_name PSDexBridge
extends RefCounted
## Puente entre los resources del Dex (res://combate/dex_data) y el simulador transpilado de Showdown:
## construye las tablas de datos crudos (dex.data.Moves, Pokedex, Items...) que en Showdown
## salen de data/*.ts, y enlaza los manejadores de eventos:
##   - métodos del script del resource:   on_hit           -> data.onHit
##   - anidados:                           condition__on_start -> data.condition.onStart
##                                         secondaries_0__on_hit -> data.secondaries[0].onHit
##   - componentes BattleEffect (`effects`): se encadenan con los del script.
## Todos se envuelven en JSFunction(this_first = true): reciben `battle` como primer argumento.

const TABLE_NAMES := {
	"abilities": "Abilities", "items": "Items", "moves": "Moves", "conditions": "Conditions",
	"types": "TypeChart", "natures": "Natures", "species": "Pokedex",
}

static var _base_tables: Dictionary = {}


## Tablas del mod base (gen 9). Se crean una vez y se comparten entre combates. Son perezosas
## (PSLazyTable): cada entrada se lee de su .tres la primera vez que Showdown la pide, así que un
## combate carga solo lo que usa. `load_all_base_tables()` las devuelve completas como
## Dictionary (herramientas y pruebas que recorren el Dex entero).
static func load_base_tables() -> Dictionary:
	if not _base_tables.is_empty():
		return _base_tables.duplicate()
	var t: Dictionary = {"Scripts": {"gen": 9}}
	for table in TABLE_NAMES:
		# Orden de Showdown (Object.keys de sus archivos de datos), no alfabético
		t[TABLE_NAMES[table]] = PSLazyTable.new(_entry_loader(table), PSDexIndex.ordered_ids(TABLE_NAMES[table], Array(BattleDex.get_all_ids(table))))
	var species_ids: Array = PSDexIndex.ordered_ids("FormatsData", Array(BattleDex.get_all_ids("species")))
	t["FormatsData"] = PSLazyTable.new(_derived_loader("FormatsData", _formats_data_of), null, func() -> Array: return species_ids)
	t["Learnsets"] = PSLazyTable.new(_derived_loader("Learnsets", _learnset_of), null, _derived_ids("Learnsets", _all_learnset_ids))
	t["PokemonGoData"] = PSLazyTable.new(_derived_loader("PokemonGoData", _pokemon_go_of), null, _derived_ids("PokemonGoData", _all_pokemon_go_ids))
	_base_tables = t
	return t.duplicate()


## Las mismas tablas, completas y como Dictionary (carga todo el Dex).
static func load_all_base_tables() -> Dictionary:
	var lazy := load_base_tables()
	var out: Dictionary = {}
	for k in lazy:
		if lazy[k] is PSLazyTable:
			var d: Dictionary = {}
			for id in (lazy[k] as PSLazyTable)._js_keys():
				d[id] = (lazy[k] as PSLazyTable)._js_get(id)
			out[k] = d
		else:
			out[k] = lazy[k]
	return out


static func _entry_loader(table: String) -> Callable:
	return func(id: String) -> Variant:
		var idx := PSDexIndex.get_index()
		if idx != null:
			var v: Variant = idx.get_entry(TABLE_NAMES[table], table, id)
			if v != null:
				return v
		var res := BattleDex._fetch(table, id)
		return entry_data(table, res) if res != null else null


## Cargador de una tabla derivada de las especies: primero el índice, si no la especie.
static func _derived_loader(name: String, slow: Callable) -> Callable:
	return func(id: String) -> Variant:
		var idx := PSDexIndex.get_index()
		if idx != null:
			var v: Variant = idx.get_entry(name, "species", id)
			if v != null:
				return v
		return slow.call(id)


static func _species(id: String) -> BattleSpecies:
	return BattleDex._fetch("species", id) as BattleSpecies


static func _formats_data_of(id: String) -> Variant:
	var sp := _species(id)
	if sp == null:
		return null
	var fd := BattleDexSchema.formats_data_out(sp)
	return fd if not fd.is_empty() else null


static func _learnset_of(id: String) -> Variant:
	var sp := _species(id)
	if sp != null:
		if sp.learnset.is_empty() and sp.learnset_data.is_empty():
			return null
		var ls: Dictionary = sp.learnset_data.duplicate(true)
		if not sp.learnset.is_empty():
			var plain: Dictionary = {}
			for mv in sp.learnset:
				plain[String(mv)] = Array(sp.learnset[mv])
			ls["learnset"] = plain
		return ls
	# Learnset sin especie propia: lo guarda la especie de id más largo que es prefijo del suyo.
	var owner := _prefix_owner(id)
	if owner != null and owner.orphan_learnsets.has(id):
		return owner.orphan_learnsets[id].duplicate(true)
	return null


static func _pokemon_go_of(id: String) -> Variant:
	var sp := _species(id)
	if sp != null and not sp.pokemon_go.is_empty():
		return sp.pokemon_go.duplicate(true)
	var owner := _prefix_owner(id)
	if owner != null and owner.pokemon_go_cosmetic.has(id):
		return owner.pokemon_go_cosmetic[id].duplicate(true)
	return null


static func _prefix_owner(id: String) -> BattleSpecies:
	var best := ""
	for sid in BattleDex.get_all_ids("species"):
		var s := String(sid)
		if s != id and id.begins_with(s) and s.length() > best.length():
			best = s
	return _species(best) if not best.is_empty() else null


## Claves de una tabla derivada: las del índice si existe (sin cargar especies).
static func _derived_ids(name: String, slow: Callable) -> Callable:
	return func() -> Array:
		var idx := PSDexIndex.get_index()
		if idx != null and idx.tables.has(name):
			return (idx.tables[name] as Dictionary).keys()
		return slow.call()


## Claves de las tablas derivadas (cargan todas las especies).
static func _all_learnset_ids() -> Array:
	var out: Array = []
	for sid in BattleDex.get_all_ids("species"):
		var sp := _species(String(sid))
		if not sp.learnset.is_empty() or not sp.learnset_data.is_empty():
			out.append(String(sid))
		for lid in sp.orphan_learnsets:
			out.append(String(lid))
	return out


static func _all_pokemon_go_ids() -> Array:
	var out: Array = []
	for sid in BattleDex.get_all_ids("species"):
		var sp := _species(String(sid))
		if not sp.pokemon_go.is_empty():
			out.append(String(sid))
		for fid in sp.pokemon_go_cosmetic:
			out.append(String(fid))
	return out


## Una tabla del mod base para ModdedDex.loadDataFile (la lógica de loadData es la de
## Showdown, transpilada).
static func base_table(data_type: String) -> Variant:
	match data_type:
		"Rulesets":
			return PSRulesets.Rulesets
		"Scripts":
			return {"gen": 9}
	var t := load_base_tables()
	return t.get(data_type)


## Datos crudos de una entrada + manejadores.
static func entry_data(table: String, res: BattleDexEntry) -> Dictionary:
	var d := BattleDexSchema.to_showdown(table, res)
	if table == "types":
		d.erase("name")
	if res is BattleEventEffect:
		attach_handlers(res, d)
	return d


static func attach_handlers(res: BattleEventEffect, d: Dictionary) -> void:
	_attach_object(res, d)
	# Componentes reutilizables
	for comp in res.effects:
		if comp == null:
			continue
		_attach_object(comp, d)
		for k in comp.event_priorities:
			if not d.has(String(k)):
				d[String(k)] = comp.event_priorities[k]
	# Condición embebida con script propio
	if "condition" in res and res.get("condition") is BattleCondition and d.has("condition"):
		attach_handlers(res.get("condition"), d["condition"])
	# Secundarios con script propio (on_hit)
	if res is BattleMove:
		var key := "secondary" if res.single_secondary else "secondaries"
		for i in res.secondaries.size():
			var sec: BattleSecondary = res.secondaries[i]
			if sec != null and sec.has_method(&"on_hit"):
				var target: Variant = d.get(key)
				if target is Array:
					target = target[i]
				if target is Dictionary:
					_set_handler(target, "onHit", JSFunction.new(Callable(sec, &"on_hit")))


static func _attach_object(obj: Object, d: Dictionary) -> void:
	var script: Script = obj.get_script()
	if script == null:
		return
	for m in script.get_script_method_list():
		var mname: String = m["name"]
		var path := _handler_path(mname)
		if path.is_empty():
			continue
		var target: Variant = d
		var ok := true
		for i in path.size() - 1:
			target = _child(target, path[i])
			if target == null:
				ok = false
				break
		if ok:
			_set_handler(target, path[path.size() - 1], JSFunction.new(Callable(obj, mname)))


## "condition__on_start" -> ["condition", "onStart"]; "secondaries_0__on_hit" -> ["secondaries", 0, "onHit"]
static func _handler_path(method: String) -> Array:
	var parts := method.split("__")
	var last := parts[parts.size() - 1]
	var ev := String(BattleEvents.event_name(StringName(last)))
	if ev.is_empty():
		if parts.size() == 1:
			return []
		ev = last.to_camel_case()   # p. ej. fling.effect
	var out: Array = []
	for i in parts.size() - 1:
		var p := parts[i]
		var m := RegEx.create_from_string("^(.*)_(\\d+)$").search(p)
		if m != null:
			out.append(m.get_string(1))
			out.append(int(m.get_string(2)))
		else:
			out.append(p)
	out.append(ev)
	return out


static func _child(target: Variant, key: Variant) -> Variant:
	if target is Array:
		return target[key] if key is int and key < target.size() else null
	if target is Dictionary:
		if not target.has(key):
			# El script define un manejador de un bloque que el dato no tiene: se crea.
			if key is String and key in ["condition", "self", "secondary", "fling"]:
				target[key] = {}
			else:
				return null
		return target[key]
	return null


## Si ya hay un manejador para el evento (script + componente), se encadenan.
static func _set_handler(target: Dictionary, event: String, f: JSFunction) -> void:
	if target.has(event) and target[event] is JSFunction:
		var first: JSFunction = target[event]
		target[event] = JSFunction.new(Callable(_Chain.new(first, f), &"run"), true)
	else:
		target[event] = f


## Cadena de manejadores: el valor devuelto por uno sustituye al primer argumento del
## siguiente (como el relayVar de Showdown); el resultado es el último no-undefined.
class _Chain:
	extends RefCounted
	var a: JSFunction
	var b: JSFunction

	func _init(first: JSFunction, second: JSFunction) -> void:
		a = first
		b = second

	func run(this_arg: Variant, ...args: Array) -> Variant:
		var r: Variant = a.invoke(this_arg, args)
		if r != null and not args.is_empty():
			args = args.duplicate()
			args[0] = r
		var r2: Variant = b.invoke(this_arg, args)
		return r2 if r2 != null else r
