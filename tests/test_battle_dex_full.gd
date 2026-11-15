extends Node
## Dex COMPLETO contra Showdown: cada entrada de especies, movimientos, habilidades, objetos,
## condiciones, naturalezas, tipos, learnsets y formatsData, con TODOS sus campos y la
## presencia de cada callback; más alias, formas (otherFormes/cosmeticFormes/formeOrder),
## megapiedras y cristales Z. Para el mod base y todos los mods.
## Fixtures: node tools/battle/dex_full.js   (misma forma canónica que este archivo)
##   godot --headless --path . res://tests/test_battle_dex_full.tscn
## Con DEX_DUMP=archivo.json escribe el hash de cada entrada para localizar diferencias.

const TABLES: Array[String] = ["species", "moves", "abilities", "items", "conditions", "natures", "types", "learnsets", "formatsdata"]
const JS_NAMES: Dictionary = {"self_": "self", "class_": "class", "func_": "func", "var_": "var", "const_": "const", "signal_": "signal"}
var failures: int = 0


static func _num(n: float) -> String:
	if is_inf(n):
		return "Infinity" if n > 0 else "-Infinity"
	if is_nan(n):
		return "NaN"
	if n == floorf(n) and absf(n) < 1e15:
		return str(int(n))
	var r := roundf(n * 1e6) / 1e6
	if r == floorf(r):
		return str(int(r))
	return str(r)


static func _str(s: String) -> String:
	return "\"" + s.replace("\\", "\\\\").replace("\"", "\\\"") + "\""


## null = undefined (se omite)
static func canon(v: Variant, depth: int = 0) -> Variant:
	if depth > 12:
		return "<deep>"
	if v == null:
		return null
	match typeof(v):
		TYPE_PACKED_BYTE_ARRAY:
			return "null"   # JS.NULL
		TYPE_BOOL:
			return "true" if v else "false"
		TYPE_INT:
			return str(v)
		TYPE_FLOAT:
			return _num(v)
		TYPE_STRING, TYPE_STRING_NAME:
			return _str(String(v))
		TYPE_CALLABLE:
			return "<fn>"
		TYPE_ARRAY:
			var parts: PackedStringArray = []
			for x in v:
				var c: Variant = canon(x, depth + 1)
				parts.append("null" if c == null else c)
			return "[" + ",".join(parts) + "]"
		TYPE_DICTIONARY:
			return _canon_obj(v, (v as Dictionary).keys(), depth)
		TYPE_OBJECT:
			if v is JSFunction:
				return "<fn>"
			if v is JSSet:
				var vals: Array = (v as JSSet).values()
				vals.sort()
				return "Set" + String(canon(vals, depth + 1))
			if v is JSMap:
				var d := {}
				for k in v.keys():
					d[k] = v.get_(k)
				return "Map" + String(canon(d, depth + 1))
			if v is Script:
				return "<fn>"
			return _canon_obj(v, JS.keys(v), depth)
	return _str(str(v))


static func _canon_obj(o: Variant, keys: Array, depth: int) -> String:
	# Nombres de JS: los miembros renombrados por ser palabras reservadas (self_ -> self).
	var ks: Array = keys.map(func(k: Variant) -> String: return JS_NAMES.get(String(k), String(k)))
	ks.sort()
	var parts: PackedStringArray = []
	for k in ks:
		var c: Variant = canon(JS.getp(o, k), depth + 1)
		if c != null:
			parts.append(_str(k) + ":" + String(c))
	return "{" + ",".join(parts) + "}"


static func entries(dex: Variant, table: String) -> Array:
	var d: Variant = dex.data
	var out: Array = []
	var src: Dictionary = {"species": "Pokedex", "moves": "Moves", "abilities": "Abilities", "items": "Items",
		"conditions": "Conditions", "natures": "Natures", "types": "TypeChart", "learnsets": "Learnsets",
		"formatsdata": "FormatsData"}
	var raw: Variant = JS.getp(d, src[table])
	if raw == null or JS.nullish(raw):
		return out
	for id in JS.keys(raw):
		var e: Variant
		match table:
			"species": e = dex.species.get_(id)
			"moves": e = dex.moves.get_(id)
			"abilities": e = dex.abilities.get_(id)
			"items": e = dex.items.get_(id)
			"conditions": e = dex.conditions.get_(id)
			"natures": e = dex.natures.get_(id)
			"types": e = dex.types.get_(id)
			_: e = JS.getp(raw, id)
		out.append([String(id), e])
	return out


static func names(dex: Variant) -> PackedStringArray:
	var out: PackedStringArray = []
	var aliases: Variant = JS.getp(dex.data, "Aliases")
	var akeys: Array = JS.keys(aliases) if aliases != null and not JS.nullish(aliases) else []
	akeys.sort()
	for a in akeys:
		var r: PackedStringArray = []
		for t in [dex.species, dex.moves, dex.abilities, dex.items]:
			var e: Variant = t.get_(a)
			r.append(String(JS.getp(e, "id")) if e != null and JS.truthy(JS.getp(e, "exists")) else "-")
		out.append("alias:%s=%s" % [a, "/".join(r)])
	var sids: Array = JS.keys(JS.getp(dex.data, "Pokedex"))
	sids.sort()
	for id in sids:
		var s: Variant = dex.species.get_(id)
		var fl: Array = []
		for k in ["otherFormes", "cosmeticFormes", "formeOrder"]:
			var arr: Variant = JS.getp(s, k)
			if arr is Array:
				fl.append_array(arr)
		for f in fl:
			var e: Variant = dex.species.get_(f)
			out.append("forme:%s:%s=%s" % [id, f, ("%s|%s|%s" % [JS.getp(e, "id"), JS.getp(e, "name"), JS.getp(e, "forme")]) if JS.truthy(JS.getp(e, "exists")) else "-"])
	var iids: Array = JS.keys(JS.getp(dex.data, "Items"))
	iids.sort()
	for id in iids:
		var it: Variant = dex.items.get_(id)
		var ms: Variant = JS.getp(it, "megaStone")
		if JS.truthy(ms):
			for k in JS.keys(ms):
				var sid: Variant = JS.getp(dex.species.get_(JS.getp(ms, k)), "id")
				out.append("mega:%s:%s=%s" % [id, k, sid if JS.truthy(sid) else "-"])
		if JS.truthy(JS.getp(it, "zMoveFrom")):
			out.append("z:%s=%s<%s" % [id, JS.getp(dex.moves.get_(JS.getp(it, "zMove")), "id"), JS.getp(dex.moves.get_(JS.getp(it, "zMoveFrom")), "id")])
	out.sort()
	return out


func _ready() -> void:
	var want: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/dex_full.json"))
	var dump_path := OS.get_environment("DEX_DUMP")
	var per: Dictionary = {}
	PSDexMod.Dex.includeMods()
	var mods: Array = JS.keys(PSDexMod.dexes)
	mods.sort()
	var ok := 0
	var total := 0
	for mod in want.keys():
		if not mods.has(mod):
			failures += 1
			print("  FAIL falta el mod %s" % mod)
	for mod in mods:
		var dex: Variant = PSDexMod.Dex.mod(mod)
		per[mod] = {}
		for table in TABLES + ["names"]:
			var lines: PackedStringArray = []
			if table == "names":
				lines = names(dex)
			else:
				for e in entries(dex, table):
					var c: Variant = canon(e[1])
					lines.append("%s=%s" % [e[0], String(c if c != null else "undefined").md5_text()])
				lines.sort()
			var got := {"count": lines.size(), "md5": "\n".join(lines).md5_text()}
			var exp: Dictionary = want.get(mod, {}).get(table, {})
			total += 1
			if int(exp.get("count", -1)) == got["count"] and exp.get("md5", "") == got["md5"]:
				ok += 1
			else:
				failures += 1
				print("  FAIL %s/%s: Showdown %s entradas, nativo %d" % [mod, table, exp.get("count", "?"), got["count"]])
			if not dump_path.is_empty():
				if table == "names":
					per[mod][table] = Array(lines)
				else:
					var m := {}
					for l in lines:
						var i := l.find("=")
						m[l.substr(0, i)] = l.substr(i + 1)
					per[mod][table] = m
	if not dump_path.is_empty():
		var f := FileAccess.open(dump_path, FileAccess.WRITE)
		f.store_string(JSON.stringify(per))
	print("\n%d/%d tablas idénticas a Showdown (%d mods)" % [ok, total, mods.size()])
	print("RESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)
