class_name PSDexBridge
extends RefCounted
## Puente entre los resources del Dex (res://data/dex) y el simulador transpilado de Showdown:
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


## Tablas del mod base (gen 9). Se construyen una vez y se comparten entre combates.
static func load_base_tables() -> Dictionary:
	if not _base_tables.is_empty():
		return _base_tables.duplicate()
	var t: Dictionary = {
		"Abilities": {}, "Items": {}, "Moves": {}, "Conditions": {}, "TypeChart": {}, "Natures": {},
		"Pokedex": {}, "FormatsData": {}, "Learnsets": {}, "Scripts": {"gen": 9}, "PokemonGoData": {},
	}
	for table in TABLE_NAMES:
		var out: Dictionary = t[TABLE_NAMES[table]]
		for id in BattleDex.get_all_ids(table):
			var res := BattleDex._fetch(table, id)
			if res == null:
				continue
			out[String(res.get_id())] = entry_data(table, res)
			if table == "species":
				var fd := BattleDexSchema.formats_data_out(res)
				if not fd.is_empty():
					t["FormatsData"][String(res.get_id())] = fd
				var sp := res as BattleSpecies
				if not sp.learnset.is_empty() or not sp.learnset_data.is_empty():
					var ls: Dictionary = sp.learnset_data.duplicate(true)
					if not sp.learnset.is_empty():
						var plain: Dictionary = {}
						for mv in sp.learnset:
							plain[String(mv)] = Array(sp.learnset[mv])
						ls["learnset"] = plain
					t["Learnsets"][String(res.get_id())] = ls
				if not sp.pokemon_go.is_empty():
					t["PokemonGoData"][String(res.get_id())] = sp.pokemon_go.duplicate(true)
				for lid in sp.orphan_learnsets:
					t["Learnsets"][String(lid)] = sp.orphan_learnsets[lid].duplicate(true)
				for fid in sp.pokemon_go_cosmetic:
					t["PokemonGoData"][String(fid)] = sp.pokemon_go_cosmetic[fid].duplicate(true)
	_base_tables = t
	return t.duplicate()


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
