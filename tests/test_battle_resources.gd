extends Node
## Resources del Dex (res://data/dex): ida y vuelta exacta con los datos crudos de Showdown,
## eventos de efectos, componentes, PokemonSet -> Showdown y entradas nuevas.
##   godot --headless --path . res://tests/test_battle_resources.tscn

const Builder := preload("res://tools/battle/dex_builder.gd")

var failures: int = 0


func check(cond: bool, label: String, quiet: bool = false) -> void:
	if not cond:
		failures += 1
		print("  FAIL " + label)
	elif not quiet:
		print("  OK   " + label)


func section(title: String, start: int) -> void:
	print(("  OK   " if failures == start else "  FAIL ") + title)


func _ready() -> void:
	_check_roundtrip()
	_check_scripts()
	_check_events()
	_check_dispatch()
	_check_components()
	_check_pokemon_set()
	_check_new_entries()
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


# --- datos crudos de Showdown <-> resource ---------------------------------------

## resource -> datos de Showdown tiene que devolver EXACTAMENTE los datos crudos (data/*.ts).
func _check_roundtrip() -> void:
	var fd: Dictionary = Builder.load_json("formats_data")
	for table in BattleDex.TABLES:
		var f := failures
		var data: Dictionary = Builder.load_json(table)
		check(BattleDex.get_all_ids(table).size() == data.size(), "%s: %d resources" % [table, data.size()], true)
		var shown := 0
		for id in data:
			var res: BattleDexEntry = BattleDex._fetch(table, id)
			if res == null:
				check(false, "%s/%s no carga" % [table, id])
				continue
			var got := BattleDexSchema.to_showdown(table, res)
			if table == "types":
				got.erase("name")
			var diff := _diff(data[id], got, "")
			if not diff.is_empty() and shown < 5:
				shown += 1
				print("      %s/%s: %s" % [table, id, diff])
			check(diff.is_empty(), "%s/%s ida y vuelta" % [table, id], true)
			if table == "species":
				var want_fd: Dictionary = fd.get(id, {})
				check(_diff(want_fd, BattleDexSchema.formats_data_out(res), "", true).is_empty(), "species/%s formats-data" % id, true)
		section("%s: %d entradas idénticas a data/*.ts" % [table, data.size()], f)


## Diferencias entre dos valores JSON (vacío = iguales). Números int/float equivalentes.
func _diff(a: Variant, b: Variant, path: String, ignore_order: bool = false) -> String:
	if (a is int or a is float) and (b is int or b is float):
		return "" if float(a) == float(b) else "%s: %s != %s" % [path, a, b]
	if typeof(a) != typeof(b):
		return "%s: %s != %s" % [path, JSON.stringify(a), JSON.stringify(b)]
	if a is Dictionary:
		for k in a:
			if not b.has(k):
				return "%s.%s falta" % [path, k]
			var d := _diff(a[k], b[k], path + "." + str(k))
			if not d.is_empty():
				return d
		for k in b:
			if not a.has(k):
				return "%s.%s sobra (%s)" % [path, k, JSON.stringify(b[k])]
		if not ignore_order and a.size() > 1 and Array(a.keys()) != Array(b.keys()):
			return "%s: orden de claves %s != %s" % [path, a.keys(), b.keys()]
		return ""
	if a is Array:
		if a.size() != b.size():
			return "%s: tamaño %d != %d" % [path, a.size(), b.size()]
		for i in a.size():
			var d := _diff(a[i], b[i], "%s[%d]" % [path, i])
			if not d.is_empty():
				return d
		return ""
	return "" if a == b else "%s: %s != %s" % [path, a, b]


# --- scripts de efectos transpilados ----------------------------------------------

func _check_scripts() -> void:
	var f := failures
	var callbacks: Dictionary = Builder.load_json("callbacks")
	var total := 0
	for table in ["moves", "abilities", "items", "conditions"]:
		for id in callbacks.get(table, {}):
			var res := BattleDex._fetch(table, id) as BattleEventEffect
			total += 1
			check(res != null and res.pending_callbacks.is_empty(), "%s/%s: todos los callbacks portados %s" % [table, id, res.pending_callbacks if res else ""], true)
	check(total > 1000, "%d entradas con callbacks de Showdown, todas portadas" % total)
	section("callbacks de Showdown portados a GDScript", f)


# --- eventos -------------------------------------------------------------------

func _check_events() -> void:
	var f := failures
	check(BattleEvents.METHODS.size() > 400, "BattleEvents: %d eventos" % BattleEvents.METHODS.size())
	check(BattleEvents.method_name(&"onModifySpA") == &"on_modify_sp_a" and BattleEvents.method_name(&"basePowerCallback") == &"base_power_callback", "nombres snake_case")
	check(BattleEvents.event_name(&"on_residual") == &"onResidual", "evento inverso")
	var seen: Dictionary = {}
	for k in BattleEvents.METHODS:
		check(not seen.has(BattleEvents.METHODS[k]), "método duplicado " + BattleEvents.METHODS[k], true)
		seen[BattleEvents.METHODS[k]] = k
	for file in DirAccess.get_files_at("res://addons/nova_battle/effects/common"):
		if file.get_extension() != "gd":
			continue
		var script: Script = load("res://addons/nova_battle/effects/common".path_join(file))
		for m in script.get_script_method_list():
			var n: String = m["name"]
			if n.begins_with("on_") or n.ends_with("_callback"):
				check(BattleEvents.is_method(n), "%s: %s es un evento de Showdown" % [file, n], true)
	section("eventos de Showdown y nombres de manejadores", f)


func _check_dispatch() -> void:
	var f := failures
	var tech := BattleDex.get_ability("technician")
	var h := tech.get_event_handlers(&"onBasePower")
	check(h.size() == 1 and h[0]["owner"] == tech and h[0]["priority"] == 30, "Technician: onBasePower (script transpilado) prioridad 30")
	h = BattleDex.get_condition("brn").get_event_handlers(&"onResidual")
	check(h.size() == 1 and h[0]["order"] == 10, "brn: onResidual orden 10")
	h = BattleDex.get_ability("battlearmor").get_event_handlers(&"onCriticalHit")
	check(h.size() == 1 and h[0]["has_constant"] and h[0]["constant"] == false, "Battle Armor: onCriticalHit constante false")
	var leftovers: BattleItem = BattleDex.get_item("leftovers").duplicate()
	leftovers.effects = [ResidualHealEffect.new()]
	h = leftovers.get_event_handlers(&"onResidual")
	check(h.size() == 2 and h[1]["owner"] is ResidualHealEffect and h[1]["order"] == 5 and h[1]["sub_order"] == 4, "Leftovers + componente: orden del objeto (5/4)")
	# El puente al simulador encadena script + componente en un único callback
	var d := PSDexBridge.entry_data("items", leftovers)
	check(d.get("onResidual") is JSFunction and d.get("onResidualOrder") == 5, "puente: onResidual enlazado y prioridad")
	section("despacho de eventos (script, constantes, componentes, prioridades)", f)


# --- componentes con un battle simulado (API de Showdown) --------------------------

class StubBattle:
	extends RefCounted
	var calls: Array = []
	var effect: Variant = {"name": "Prueba"}
	var field: StubBattle
	var heal_result: bool = true
	func chainModify(m: Variant) -> Variant:
		calls.append(["chainModify", m]); return ["chain", m]
	func add(a = null, b = null, c = null, d = null, e = null) -> void:
		calls.append(["add", a, b, c, d, e].filter(func(x): return x != null))
	func heal(amount: float, _t = null, _s = null, _e = null) -> bool:
		calls.append(["heal", amount]); return heal_result
	func damage(amount: float, target = null, source = null, _e = null) -> void:
		calls.append(["damage", amount, target, source])
	func boost(boosts: Dictionary, target = null, source = null, _e = null, _sec = false) -> bool:
		calls.append(["boost", boosts, target, source]); return true
	func checkMoveMakesContact(move, _s, _t, _a = false) -> bool:
		return JS.truthy(JS.getp(JS.getp(move, "flags"), "contact"))
	func setWeather(w: String) -> void:
		calls.append(["weather", w])
	func setTerrain(t: String) -> void:
		calls.append(["terrain", t])


class StubMon:
	extends RefCounted
	var name: String = "mon"
	var hp: int = 100
	var maxhp: int = 100
	var baseMaxhp: int = 160
	var status: String = ""
	var types: Array = ["Normal"]
	var volatiles: Dictionary = {}
	var foes: Array = []
	func hasType(t: String) -> bool:
		return types.has(t)
	func adjacentFoes() -> Array:
		return foes


func _battle() -> StubBattle:
	var b := StubBattle.new()
	b.field = b
	return b


func _check_components() -> void:
	var f := failures
	var b := _battle()
	var mon := StubMon.new()
	var mv := {"type": "Fire", "category": "Physical", "flags": {"contact": 1}}

	var blaze := StatModifierEffect.new()
	blaze.stats = PackedStringArray(["atk", "spa"])
	blaze.move_type = "Fire"
	blaze.hp_threshold = 1.0 / 3.0
	check(blaze.on_modify_atk(b, 100, mon, null, mv) == null, "Blaze: sin efecto con HP alto")
	mon.hp = 33
	check(blaze.on_modify_atk(b, 100, mon, null, mv) == ["chain", 1.5] and blaze.on_modify_sp_a(b, 100, mon, null, mv) == ["chain", 1.5], "Blaze: x1.5 con HP <= 1/3")
	check(blaze.on_modify_def(b, 100, mon, null, mv) == null, "Blaze: no toca Def")

	var charcoal := BasePowerModifierEffect.new()
	charcoal.move_type = "Fire"
	check(charcoal.on_base_power(b, 80, mon, null, mv) == ["chain", 1.2], "Charcoal x1.2")

	var absorb := TypeAbsorbEffect.new()
	absorb.heal_fraction = 0.25
	var foe := StubMon.new()
	var elec := {"type": "Electric", "flags": {}}
	b.calls.clear()
	check(absorb.on_try_hit(b, mon, foe, elec) == BattleEvents.NULL and b.calls[0] == ["heal", 40.0], "Volt Absorb: cura 1/4 y bloquea (NULL)")
	check(absorb.on_try_hit(b, mon, mon, elec) == null, "no se absorbe a sí mismo")

	var immunity := StatusImmunityEffect.new()
	check(immunity.on_set_status(b, {"id": "psn"}, mon, foe, null) == false and immunity.on_set_status(b, {"id": "brn"}, mon, foe, null) == null, "Immunity: bloquea psn, no brn")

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

	var rough := ContactDamageEffect.new()
	b.calls.clear()
	rough.on_damaging_hit(b, 50, mon, foe, mv)
	check(b.calls == [["damage", 20.0, foe, mon]], "Rough Skin: 1/8 al atacante con contacto")
	section("componentes reutilizables", f)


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
	check(text.begins_with("Chompy (Garchomp) (F) @ Choice Band\nAbility: Rough Skin\nLevel: 50\nTera Type: Fire\nEVs: 4 HP / 252 Atk / 252 Spe\nJolly Nature\nIVs: 0 SpA\n- Earthquake"), "export de Showdown")
	var stats := s.calculate_stats()
	check(stats["atk"] == 182 and stats["spe"] == 169, "stats del set L50 (atk %d, spe %d)" % [stats.get("atk", 0), stats.get("spe", 0)])
	check(BattleDex.get_species("garchomp").can_learn("earthquake") and not BattleDex.get_species("garchomp").can_learn("thunderbolt"), "learnset de Garchomp")
	check(BattleDex.get_species("charizardmegax").can_learn("flareblitz"), "una Mega hereda el learnset de su base")
	# Showdown nativo: importa el texto igual que Showdown
	var imported: Array = PSTeamsMod.Teams.call("import", text)
	var set0: Variant = imported[0] if not imported.is_empty() else {}
	check(JS.getp(set0, "species") == "Garchomp" and JS.getp(set0, "name") == "Chompy" and JS.getp(set0, "item") == "Choice Band"
		and JS.getp(set0, "teraType") == "Fire" and int(JS.getp(set0, "level")) == 50 and JS.getp(set0, "moves").size() == 4, "Teams.import nativo lee el set")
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
	# Datos que recibe el simulador: campos obligatorios presentes aunque tengan su valor por defecto
	var d := PSDexBridge.entry_data("moves", loaded)
	check(d.get("pp") == 5 and d.get("priority") == 0 and d.get("target") == "normal" and d.get("type") == "Fire"
		and d.get("secondaries", [{}])[0].get("status") == "brn" and d.get("onBasePower") is JSFunction, "datos para el simulador (pp, prioridad, secundario, componente)")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	BattleDex.clear_cache()
	section("crear entradas nuevas", f)
