extends Node
## Resources del Dex (res://data/dex): fidelidad con los JSON de Showdown, referencias,
## eventos de efectos, componentes, ports de ejemplo, PokemonSet -> Showdown y entradas nuevas.
##   godot --headless --path . res://tests/test_battle_resources.tscn

const Builder := preload("res://tools/battle/dex_builder.gd")

var failures: int = 0
var section_fail: int = 0


func check(cond: bool, label: String, quiet: bool = false) -> void:
	if not cond:
		failures += 1
		print("  FAIL " + label)
	elif not quiet:
		print("  OK   " + label)


func section(title: String, start: int) -> void:
	print(("  OK   " if failures == start else "  FAIL ") + title)


func _ready() -> void:
	_check_tables()
	_check_events()
	_check_dispatch()
	_check_components()
	_check_ports()
	_check_pokemon_set()
	_check_new_entries()
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


# --- JSON <-> resource ---------------------------------------------------------

func _check_tables() -> void:
	var events: Array = Builder.load_json("events")
	for table in BattleDex.TABLES:
		var f := failures
		var data: Dictionary = Builder.load_json(table)
		check(BattleDex.get_all_ids(table).size() == data.size(), "%s: %d resources" % [table, data.size()], true)
		for id in data:
			var d: Dictionary = data[id]
			var r: BattleDexEntry = BattleDex._fetch(table, id)
			if r == null:
				check(false, "%s/%s no carga" % [table, id])
				continue
			check(r.id == StringName(id) and r.name == String(d.get("name", id)) and r.num == int(d.get("num", 0)), "%s/%s base" % [table, id], true)
			call("_check_" + table, id, d, r)
			_check_leftovers(table, id, d, r, events)
		section("%s: %d entradas fieles a Showdown" % [table, data.size()], f)


## Toda clave no modelada acaba en extra / event_constants / event_priorities.
func _check_leftovers(table: String, id: String, d: Dictionary, r: BattleDexEntry, events: Array) -> void:
	var mapping: Dictionary = Builder.MAPPINGS[table]
	for key in d:
		var v: Variant = d[key]
		if key in Builder.BASE_KEYS or mapping.has(key) or v == null or (v is bool and not v):
			continue
		if r.extra.has(key):
			continue
		if r is BattleEventEffect and (r.event_constants.has(StringName(key)) or r.event_priorities.has(StringName(key))):
			continue
		if _specially_mapped(table, key):
			continue
		check(false, "%s/%s: el campo '%s' se perdió" % [table, id, key])
	if r is BattleEventEffect:
		for k in r.event_constants:
			check(String(k) in events, "%s/%s: constante de evento desconocido %s" % [table, id, k], true)


func _specially_mapped(table: String, key: String) -> bool:
	const SPECIAL := {
		"abilities": ["flags", "condition"],
		"items": ["naturalGift", "zMove", "condition"],
		"moves": ["type", "accuracy", "flags", "secondaries", "secondary", "self", "multihit", "selfSwitch",
			"ohko", "condition", "isZ", "isMax", "zMove", "maxMove", "selfBoost"],
		"species": ["types", "abilities", "battleOnly"],
	}
	return key in SPECIAL.get(table, [])


func _check_types(id: String, d: Dictionary, r: BattleType) -> void:
	check(_dict_eq(r.damage_taken, d["damage_taken"]), "types/%s damage_taken" % id, true)


func _check_natures(id: String, d: Dictionary, r: BattleNature) -> void:
	check(r.plus == d["plus"] and r.minus == d["minus"], "natures/%s" % id, true)


func _check_abilities(id: String, d: Dictionary, r: BattleAbility) -> void:
	check(is_equal_approx(r.rating, float(d.get("rating", 0))), "abilities/%s rating" % id, true)
	check(_set_eq(r.flags, d.get("flags", {}).keys()), "abilities/%s flags" % id, true)
	check((r.condition != null) == d.has("condition"), "abilities/%s condition" % id, true)


func _check_items(id: String, d: Dictionary, r: BattleItem) -> void:
	check(r.is_berry == bool(d.get("isBerry", false)) and r.is_gem == bool(d.get("isGem", false)), "items/%s flags" % id, true)
	check(_dict_eq(r.mega_stone, d.get("megaStone", {})), "items/%s megaStone" % id, true)
	var z: Variant = d.get("zMove", false)
	check(r.is_z_crystal == (z is String or (z is bool and z)) and r.z_move == (z if z is String else ""), "items/%s zMove" % id, true)
	check(r.natural_gift_power == int(d.get("naturalGift", {}).get("basePower", 0)), "items/%s naturalGift" % id, true)


func _check_conditions(id: String, d: Dictionary, r: BattleCondition) -> void:
	check(r.duration == int(d.get("duration", 0)) and r.effect_type == String(d.get("effectType", "")), "conditions/%s" % id, true)


func _check_moves(id: String, d: Dictionary, r: BattleMove) -> void:
	var acc: Variant = d.get("accuracy", 100)
	check(r.type != null and r.type.name == d["type"], "moves/%s type" % id, true)
	check(r.base_power == int(d.get("basePower", 0)) and r.pp == int(d.get("pp", 0)) and r.priority == int(d.get("priority", 0))
		and r.category == d.get("category") and r.target == d.get("target") and r.crit_ratio == int(d.get("critRatio", 1)),
		"moves/%s básicos" % id, true)
	check(r.always_hits == (acc is bool and acc) and r.accuracy == (0 if acc is bool else int(acc)), "moves/%s accuracy" % id, true)
	check(_set_eq(r.flags, d.get("flags", {}).keys()), "moves/%s flags" % id, true)
	var secs: Array = d.get("secondaries", []) if d.get("secondaries") is Array else []
	check(r.secondaries.size() == secs.size(), "moves/%s secondaries" % id, true)
	for i in mini(secs.size(), r.secondaries.size()):
		var s: BattleSecondary = r.secondaries[i]
		check(s.chance == int(secs[i].get("chance", 0)) and s.status == String(secs[i].get("status", ""))
			and s.volatile_status == String(secs[i].get("volatileStatus", "")) and _dict_eq(s.boosts, secs[i].get("boosts", {}))
			and _dict_eq(s.self_boosts, secs[i].get("self", {}).get("boosts", {})), "moves/%s secondary %d" % [id, i], true)
	check(Array(r.drain) == _ints(d.get("drain", [])) and Array(r.recoil) == _ints(d.get("recoil", [])) and Array(r.heal) == _ints(d.get("heal", [])), "moves/%s fracciones" % id, true)
	var mh: Variant = d.get("multihit", null)
	check(Array(r.multihit) == _ints([] if mh == null else (mh if mh is Array else [mh, mh])), "moves/%s multihit" % id, true)
	check((r.self_effect != null) == (d.get("self") is Dictionary), "moves/%s self" % id, true)
	check((r.condition != null) == d.has("condition"), "moves/%s condition" % id, true)
	check(r.z_move_power == int(d.get("zMove", {}).get("basePower", 0)) and r.max_move_power == int(d.get("maxMove", {}).get("basePower", 0)), "moves/%s Z/Max" % id, true)


func _check_species(id: String, d: Dictionary, r: BattleSpecies) -> void:
	check(r.get_type_names() == Array(d["types"]), "species/%s types" % id, true)
	check(_dict_eq(r.base_stats, d["baseStats"]), "species/%s baseStats" % id, true)
	for slot in d.get("abilities", {}):
		var ok: bool = (r.abilities.has(slot) and r.abilities[slot].name == d["abilities"][slot]) or r.extra.get("ability_" + slot) == d["abilities"][slot]
		check(ok, "species/%s ability %s" % [id, slot], true)
	check(is_equal_approx(r.weight_kg, float(d.get("weightkg", 0))) and r.prevo == String(d.get("prevo", "")) and Array(r.evos) == d.get("evos", []), "species/%s evo/peso" % id, true)
	var ls: Dictionary = Builder.load_json("learnsets").get(id, {}) if _learnsets.is_empty() else _learnsets.get(id, {})
	check(r.learnset.size() == ls.size(), "species/%s learnset %d vs %d" % [id, r.learnset.size(), ls.size()], true)


var _learnsets: Dictionary = {}


func _init() -> void:
	_learnsets = Builder.load_json("learnsets")


# --- eventos -------------------------------------------------------------------

func _check_events() -> void:
	var f := failures
	check(BattleEvents.METHODS.size() > 400, "BattleEvents: %d eventos" % BattleEvents.METHODS.size())
	check(BattleEvents.method_name(&"onModifySpA") == &"on_modify_sp_a" and BattleEvents.method_name(&"basePowerCallback") == &"base_power_callback", "nombres snake_case")
	check(BattleEvents.event_name(&"on_residual") == &"onResidual", "evento inverso")
	# Nombres únicos (dos eventos no pueden compartir método)
	var seen: Dictionary = {}
	for k in BattleEvents.METHODS:
		check(not seen.has(BattleEvents.METHODS[k]), "método duplicado " + BattleEvents.METHODS[k], true)
		seen[BattleEvents.METHODS[k]] = k
	# Ningún script de efecto define métodos on_* que no sean eventos (errores de escritura)
	for dir in ["res://addons/nova_battle/effects/common", "res://addons/nova_battle/dex/abilities",
			"res://addons/nova_battle/dex/moves", "res://addons/nova_battle/dex/conditions"]:
		for file in DirAccess.get_files_at(dir):
			if file.get_extension() != "gd":
				continue
			var script: Script = load(dir.path_join(file))
			for m in script.get_script_method_list():
				var n: String = m["name"]
				if n.begins_with("on_") or n.ends_with("_callback"):
					check(BattleEvents.is_method(n), "%s: %s es un evento de Showdown" % [file, n], true)
	section("eventos de Showdown y nombres de manejadores", f)


func _check_dispatch() -> void:
	var f := failures
	var tech := BattleDex.get_ability("technician")
	var h := tech.get_event_handlers(&"onBasePower")
	check(h.size() == 1 and h[0]["owner"] == tech and h[0]["method"] == &"on_base_power" and h[0]["priority"] == 30, "Technician: onBasePower prioridad 30")
	var brn := BattleDex.get_condition("brn")
	h = brn.get_event_handlers(&"onResidual")
	check(h.size() == 1 and h[0]["order"] == 10 and h[0]["sub_order"] == null, "brn: onResidual orden 10")
	var armor := BattleDex.get_ability("battlearmor")
	h = armor.get_event_handlers(&"onCriticalHit")
	check(h.size() == 1 and h[0]["has_constant"] and h[0]["constant"] == false, "Battle Armor: onCriticalHit constante false")
	# Componente añadido en tiempo de ejecución (sin tocar el .tres)
	var leftovers: BattleItem = BattleDex.get_item("leftovers").duplicate()
	leftovers.effects = [ResidualHealEffect.new()]
	h = leftovers.get_event_handlers(&"onResidual")
	check(h.size() == 1 and h[0]["owner"] is ResidualHealEffect and h[0]["order"] == 5 and h[0]["sub_order"] == 4, "Leftovers + ResidualHealEffect usa el orden del objeto (5/4)")
	check(not leftovers.has_event_handler(&"onBasePower"), "sin manejador -> vacío")
	check(BattleDex.get_ability("technician").find_unknown_handlers().is_empty(), "find_unknown_handlers")
	section("despacho de eventos (script propio, constantes, componentes, prioridades)", f)


# --- componentes y ports con un battle simulado ----------------------------------

class StubBattle:
	extends RefCounted
	var calls: Array = []
	var effect: Variant = null
	var event: Dictionary = {"modifier": 1.0}
	var field: StubBattle
	var heal_result: bool = true
	func chain_modify(m: float) -> Variant:
		calls.append(["chain_modify", m]); return ["chain", m]
	func modify(v: int, m: float) -> int:
		return int(v * m)
	func debug(_t: String) -> void:
		pass
	func add(a = null, b = null, c = null, d = null, e = null) -> void:
		calls.append(["add", a, b, c, d, e].filter(func(x): return x != null))
	func heal(amount: float, _t = null, _s = null, _e = null) -> bool:
		calls.append(["heal", amount]); return heal_result
	func damage(amount: float, target = null, source = null, _e = null) -> void:
		calls.append(["damage", amount, target, source])
	func boost(boosts: Dictionary, target = null, source = null, _e = null, _sec = false) -> bool:
		calls.append(["boost", boosts, target, source]); return true
	func check_move_makes_contact(move, _s, _t, _a = false) -> bool:
		return move.has_flag("contact")
	func set_weather(w: String) -> void:
		calls.append(["weather", w])
	func set_terrain(t: String) -> void:
		calls.append(["terrain", t])


class StubMon:
	extends RefCounted
	var name: String = "mon"
	var hp: int = 100
	var maxhp: int = 100
	var base_maxhp: int = 160
	var status: String = ""
	var item: String = ""
	var types: Array = ["Normal"]
	var volatiles: Dictionary = {}
	var foes: Array = []
	func has_type(t: String) -> bool:
		return types.has(t)
	func adjacent_foes() -> Array:
		return foes
	func _to_string() -> String:
		return name


class StubMove:
	extends RefCounted
	var type: String = "Fire"
	var category: String = "Physical"
	var base_power: int = 60
	var status: String = ""
	var flags: Array = ["contact"]
	func has_flag(f: String) -> bool:
		return flags.has(f)
	func get_effect_type() -> String:
		return "Move"


func _battle() -> StubBattle:
	var b := StubBattle.new()
	b.field = b
	b.effect = BattleDex.get_ability("blaze")
	return b


func _check_components() -> void:
	var f := failures
	var b := _battle()
	var mon := StubMon.new()
	var mv := StubMove.new()

	var blaze := StatModifierEffect.new()
	blaze.stats = PackedStringArray(["atk", "spa"])
	blaze.move_type = "Fire"
	blaze.hp_threshold = 1.0 / 3.0
	check(blaze.on_modify_atk(b, 100, mon, null, mv) == null, "Blaze: sin efecto con HP alto")
	mon.hp = 33
	check(blaze.on_modify_atk(b, 100, mon, null, mv) == ["chain", 1.5] and blaze.on_modify_sp_a(b, 100, mon, null, mv) == ["chain", 1.5], "Blaze: x1.5 con HP <= 1/3")
	check(blaze.on_modify_def(b, 100, mon, null, mv) == null, "Blaze: no toca Def")
	mv.type = "Water"
	check(blaze.on_modify_atk(b, 100, mon, null, mv) == null, "Blaze: solo Fuego")

	var charcoal := BasePowerModifierEffect.new()
	charcoal.move_type = "Fire"
	mv.type = "Fire"
	check(charcoal.on_base_power(b, 80, mon, null, mv) == ["chain", 1.2], "Charcoal x1.2")

	var absorb := TypeAbsorbEffect.new()
	absorb.move_type = "Electric"
	absorb.heal_fraction = 0.25
	var foe := StubMon.new()
	mv.type = "Electric"
	b.calls.clear()
	check(absorb.on_try_hit(b, mon, foe, mv) == BattleEvents.NULL and b.calls[0] == ["heal", 40.0], "Volt Absorb: cura 1/4 y bloquea (NULL)")
	b.heal_result = false
	b.calls.clear()
	absorb.on_try_hit(b, mon, foe, mv)
	check(b.calls.size() == 2 and b.calls[1][0] == "add" and b.calls[1][1] == "-immune", "Volt Absorb con PS llenos: -immune")
	check(absorb.on_try_hit(b, mon, mon, mv) == null, "no se absorbe a sí mismo")

	var immunity := StatusImmunityEffect.new()
	var psn := BattleDex.get_condition("psn")
	check(immunity.on_set_status(b, psn, mon, foe, null) == false and immunity.on_set_status(b, BattleDex.get_condition("brn"), mon, foe, null) == null, "Immunity: bloquea psn, no brn")

	var intim := SwitchInBoostFoesEffect.new()
	var f1 := StubMon.new()
	var f2 := StubMon.new()
	f2.volatiles["substitute"] = {}
	mon.foes = [f1, f2]
	b.calls.clear()
	intim.on_start(b, mon)
	check(b.calls[0][1] == "-ability" and b.calls[1] == ["boost", {"atk": -1}, f1, mon] and b.calls[2][1] == "-immune", "Intimidate: -1 Atk, sustituto inmune")

	var drought := SwitchInWeatherEffect.new()
	drought.weather = "sunnyday"
	b.calls.clear()
	drought.on_start(b, mon)
	check(b.calls == [["weather", "sunnyday"]], "Drought: sol")

	var lefties := ResidualHealEffect.new()
	b.calls.clear()
	lefties.on_residual(b, mon, null, null)
	check(b.calls == [["heal", 10.0]], "Leftovers: 160/16 = 10")
	var sludge := ResidualHealEffect.new()
	sludge.only_type = "Poison"
	b.calls.clear()
	sludge.on_residual(b, mon, null, null)
	check(b.calls.is_empty(), "Black Sludge: solo tipo Veneno")

	var rough := ContactDamageEffect.new()
	b.calls.clear()
	rough.on_damaging_hit(b, 50, mon, foe, mv)
	check(b.calls == [["damage", 20.0, foe, mon]], "Rough Skin: 1/8 al atacante con contacto")
	mv.flags = []
	b.calls.clear()
	rough.on_damaging_hit(b, 50, mon, foe, mv)
	check(b.calls.is_empty(), "Rough Skin: sin contacto no hace nada")
	section("componentes reutilizables", f)


func _check_ports() -> void:
	var f := failures
	var b := _battle()
	var mon := StubMon.new()
	var mv := StubMove.new()
	var tech := BattleDex.get_ability("technician")
	check(tech.on_base_power(b, 60, mon, null, mv) == ["chain", 1.5] and tech.on_base_power(b, 80, mon, null, mv) == null, "Technician (port)")
	var acro := BattleDex.get_move("acrobatics")
	mv.base_power = 55
	check(acro.base_power_callback(b, mon, null, mv) == 110, "Acrobatics sin objeto: 110")
	mon.item = "leftovers"
	check(acro.base_power_callback(b, mon, null, mv) == 55, "Acrobatics con objeto: 55")
	var brn := BattleDex.get_condition("brn")
	b.calls.clear()
	brn.on_residual(b, mon, null, null)
	check(b.calls == [["damage", 10.0, null, null]], "brn: 1/16 por turno")
	b.calls.clear()
	brn.on_start(b, mon, null, BattleDex.get_item("flameorb"))
	check(b.calls[0] == ["add", "-status", mon, "brn", "[from] item: Flame Orb"], "brn: mensaje de Flame Orb")
	b.calls.clear()
	var intimidator := StubMon.new()
	brn.on_start(b, mon, intimidator, BattleDex.get_ability("flamebody"))
	check(b.calls[0][4] == "[from] ability: Flame Body", "brn: mensaje de habilidad")
	section("ports de ejemplo (Technician, Acrobatics, brn)", f)


# --- PokemonSet ------------------------------------------------------------------

func _check_pokemon_set() -> void:
	var f := failures
	var s := PokemonSet.new()
	s.species = BattleDex.get_species("garchomp")
	s.nickname = "Chompy"
	s.gender = "F"
	s.item = BattleDex.get_item("choiceband")
	s.ability = BattleDex.get_ability("roughskin")
	s.nature = BattleDex.get_nature("jolly")
	s.evs = {"atk": 252, "spe": 252, "hp": 4}
	s.ivs = {"spa": 0}
	s.level = 50
	s.tera_type = BattleDex.get_type("fire")
	for m in ["earthquake", "outrage", "stoneedge", "firefang"]:
		s.moves.append(BattleDex.get_move(m))
	var text := s.to_showdown_text()
	check(text.begins_with("Chompy (Garchomp) (F) @ Choice Band\nAbility: Rough Skin\nLevel: 50\nTera Type: Fire\nEVs: 4 HP / 252 Atk / 252 Spe\nJolly Nature\nIVs: 0 SpA\n- Earthquake"), "export de Showdown:\n" + text, true)
	var stats := s.calculate_stats()
	check(stats["atk"] == 182 and stats["spe"] == 169, "stats del set L50 (atk %d, spe %d)" % [stats.get("atk", 0), stats.get("spe", 0)])
	check(BattleDex.get_species("garchomp").can_learn("earthquake") and not BattleDex.get_species("garchomp").can_learn("thunderbolt"), "learnset de Garchomp")
	check(BattleDex.get_species("charizardmegax").can_learn("flareblitz"), "una Mega hereda el learnset de su base")
	check(BattleDex.get_species("garchomp").can_learn("tackle") or BattleDex.get_species("gible").can_learn("tackle"), "aprende de su preevolución")
	# Showdown real (solo en Nova, si hay Node): Teams.import del texto
	var ps := ProjectSettings.globalize_path("res://").path_join("../pokemon-showdown")
	if DirAccess.dir_exists_absolute(ps.path_join("dist")):
		var js := "const {Teams}=require(process.argv[1]+'/dist/sim');const t=Teams.import(process.argv[2]);console.log(JSON.stringify(t[0]))"
		var out: Array = []
		var code := OS.execute("node", ["-e", js, ps, text], out, true)
		var parsed: Variant = JSON.parse_string(String(out[0]).strip_edges()) if code == 0 else null
		check(parsed is Dictionary and parsed["species"] == "Garchomp" and parsed["name"] == "Chompy" and parsed["item"] == "Choice Band"
			and parsed["ability"] == "Rough Skin" and parsed["nature"] == "Jolly" and parsed["teraType"] == "Fire" and int(parsed["level"]) == 50
			and int(parsed["evs"]["atk"]) == 252 and int(parsed["ivs"]["spa"]) == 0 and parsed["moves"].size() == 4,
			"Showdown importa el set sin pérdidas")
	var team := BattleTeam.new()
	team.members = [s, s]
	check(team.to_showdown_text().count("@ Choice Band") == 2, "BattleTeam export")
	section("PokemonSet / BattleTeam", f)


# --- entradas nuevas creadas en el proyecto ------------------------------------

func _check_new_entries() -> void:
	var f := failures
	var path := "res://data/dex/moves/novatestmove.tres"
	var mv := BattleMove.new()   # id vacío: se toma del nombre del archivo
	mv.name = "Nova Test Move"
	mv.type = BattleDex.get_type("fire")
	mv.category = "Special"
	mv.base_power = 95
	var sec := BattleSecondary.new()
	sec.chance = 30
	sec.status = "brn"
	mv.secondaries = [sec]
	mv.effects = [BasePowerModifierEffect.new()]
	check(ResourceSaver.save(mv, path) == OK, "guardar movimiento nuevo")
	BattleDex.clear_cache()
	check(BattleDex.get_all_ids("moves").has("novatestmove"), "aparece en get_all_ids")
	var loaded := BattleDex.get_move("Nova Test Move")
	check(loaded != null and loaded.id == &"novatestmove" and loaded.get_type_name() == "Fire" and loaded.secondaries[0].status == "brn"
		and loaded.effects[0] is BasePowerModifierEffect, "se carga con tipo, secundario y componente")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	BattleDex.clear_cache()
	section("crear entradas nuevas", f)


# --- utilidades ------------------------------------------------------------------

func _dict_eq(a: Dictionary, b: Dictionary) -> bool:
	if a.size() != b.size():
		return false
	for k in b:
		if not a.has(k) or not is_equal_approx(float(a[k]), float(b[k])):
			return false
	return true


func _ints(a: Array) -> Array:
	return a.map(func(x) -> int: return int(x))


func _set_eq(a: PackedStringArray, b: Array) -> bool:
	var x := Array(a)
	var y := b.duplicate()
	x.sort()
	y.sort()
	return x == y
