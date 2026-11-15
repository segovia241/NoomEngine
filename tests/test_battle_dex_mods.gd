extends Node
## Datos de los 50 mods de Showdown cargados por el motor nativo (herencia `inherit`,
## Scripts.init, learnsets...) comparados con Showdown mediante una firma por tabla.
## Fixtures: node tools/battle/gen_dex_fixtures.js
##   godot --headless --path . res://tests/test_battle_dex_mods.tscn [-- mod/tabla]

const TABLES := ["species", "moves", "abilities", "items", "natures", "types"]
## Mismos campos que tools/battle/dex_signature.js
const FIELDS := {
	"species": ["name", "exists", "num", "gen", "types", "baseStats", "abilities", "tier", "doublesTier", "natDexTier", "isNonstandard", "weightkg", "requiredItem", "battleOnly", "changesFrom", "prevo", "evos", "eggGroups"],
	"moves": ["name", "exists", "num", "gen", "type", "category", "basePower", "accuracy", "pp", "priority", "target", "isNonstandard", "flags", "secondaries", "critRatio", "drain", "recoil", "boosts", "isZ", "isMax"],
	"abilities": ["name", "exists", "num", "gen", "rating", "isNonstandard", "flags"],
	"items": ["name", "exists", "num", "gen", "isNonstandard", "megaStone", "zMove", "onPlate", "fling", "naturalGift", "isBerry", "isGem"],
	"natures": ["name", "exists", "plus", "minus"],
	"types": ["name", "exists", "damageTaken", "HPivs", "isNonstandard"],
}
var failures: int = 0


func _ready() -> void:
	var want: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/dex_mods.json"))
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		var parts := args[0].split("/")
		print("\n".join(signature_lines(PSDexMod.Dex.mod(parts[0]), parts[1])))
		get_tree().quit(0)
		return
	PSDexMod.Dex.includeMods()
	var mods: Array = want.keys()
	mods.sort()
	for mod in mods:
		var dex: Variant = PSDexMod.Dex.mod(mod)
		var bad: Array = []
		for table in TABLES:
			JS.errors.clear()
			var lines := signature_lines(dex, table)
			var w: Dictionary = want[mod][table]
			if lines.size() != int(w["count"]) or "\n".join(lines).md5_text() != w["md5"] or not JS.errors.is_empty():
				bad.append("%s (%d/%d)" % [table, lines.size(), int(w["count"])])
		print(("  OK   " if bad.is_empty() else "  FAIL ") + mod + ("" if bad.is_empty() else ": " + ", ".join(bad)))
		if not bad.is_empty():
			failures += 1
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


static func signature_lines(dex: Variant, table: String) -> PackedStringArray:
	var all: Variant = JS.call_method(JS.getp(dex, table), "all", [])
	var out := PackedStringArray()
	for e in all:
		var vals: Array = []
		for f in FIELDS[table]:
			vals.append(_norm(JS.getp(e, f)))
		out.append(String(JS.getp(e, "id")) + "=" + JS.json_stringify(vals))
	out.sort()
	return out


static func _norm(v: Variant) -> Variant:
	if v == null or v is JSFunction or v is Callable or (v is PackedByteArray and v.is_empty()):
		return JS.NULL
	if v is Array:
		return v.map(_norm)
	if v is Dictionary or v is PSObject:
		var o: Dictionary = {}
		var ks: Array = JS.keys(v)
		ks.sort()
		for k in ks:
			var x: Variant = JS.getp(v, k)
			if x == null or x is JSFunction or x is Callable:
				continue
			o[k] = _norm(x)
		return o
	return v
