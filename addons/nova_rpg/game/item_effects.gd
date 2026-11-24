class_name ItemEffects
extends RefCounted
## Qué hace cada objeto al usarlo (los ItemHandlers de Essentials, 041_Items/003 y 004), sobre
## los datos de la partida (PartyPokemon, PlayerData). La mochila pregunta aquí si un objeto se
## puede usar y lo aplica; en combate, BattleBagBridge pasa el resultado al combate de Showdown.
##
## Cada objeto dice su efecto en GameItem.effect (+ effect_params). Efectos incluidos:
##   sobre un Pokémon: heal_hp, full_restore, cure_status, revive, restore_pp, pp_up, ev_up,
##     ev_down, ev_reset, mint, level_up, exp_candy, ability_capsule, ability_patch,
##     evolution_item y las MT/MO/DT (teach_move, por GameItem.field_use)
##   directos: repel, escape_rope, bicycle, field_hook (el juego decide qué hacer)
##   solo en combate (BattleBagBridge): x_item, dire_hit, guard_spec, escape_battle, poke_flute,
##     poke_ball
##
## Efectos propios: ItemEffects.register(&"mi_efecto", func(item, pkmn, ctx, args) -> Dictionary)
## y en el .tres del objeto effect = &"mi_efecto". La función devuelve un resultado como los de
## aquí: {"ok": bool, "message": String, "consume": bool}.

enum Context { FIELD, BATTLE }

const NOT_NOW := "¡Este no es momento de usar eso!"
const NO_EFFECT := "No tendría ningún efecto."
const STAT_NAMES := {"hp": "PS", "atk": "Ataque", "def": "Defensa", "spa": "Ataque Especial",
	"spd": "Defensa Especial", "spe": "Velocidad", "accuracy": "Precisión", "evasion": "Evasión"}
const TYPE_NAMES := {"Normal": "Normal", "Fire": "Fuego", "Water": "Agua", "Electric": "Eléctrico",
	"Grass": "Planta", "Ice": "Hielo", "Fighting": "Lucha", "Poison": "Veneno", "Ground": "Tierra",
	"Flying": "Volador", "Psychic": "Psíquico", "Bug": "Bicho", "Rock": "Roca", "Ghost": "Fantasma",
	"Dragon": "Dragón", "Dark": "Siniestro", "Steel": "Acero", "Fairy": "Hada", "Stellar": "Astral"}
const CURE_TEXT := {"psn": "ya no está envenenado", "tox": "ya no está envenenado",
	"brn": "se ha curado de las quemaduras", "par": "ya no está paralizado",
	"slp": "se ha despertado", "frz": "se ha descongelado"}
## Efectos que actúan sobre un Pokémon del equipo.
const ON_POKEMON := [&"heal_hp", &"full_restore", &"cure_status", &"revive", &"restore_pp", &"pp_up",
	&"ev_up", &"ev_down", &"ev_reset", &"mint", &"level_up", &"exp_candy", &"ability_capsule",
	&"ability_patch", &"evolution_item", &"teach_move"]
## Efectos que eligen además un movimiento.
const ON_MOVE := [&"pp_up"]

static var custom := {}   # efecto -> Callable(item, pkmn, ctx, args) -> Dictionary


## Registra (o sustituye) un efecto.
static func register(effect_id: StringName, handler: Callable) -> void:
	custom[effect_id] = handler


## Efecto de un objeto (las MT/MO/DT enseñan su movimiento aunque no tengan `effect`).
static func effect_of(item: GameItem) -> StringName:
	if item.is_machine():
		return &"teach_move"
	return item.effect


static func _result(ok: bool, message: String = "", consume: bool = true) -> Dictionary:
	return {"ok": ok, "message": message, "consume": consume}


## ¿Se puede usar ahora? "" si sí; si no, el mensaje (p. ej. "¡Este no es momento de usar eso!").
static func usable_in(item: GameItem, ctx: Context) -> String:
	if item == null:
		return NOT_NOW
	if ctx == Context.FIELD and not item.can_use_in_field():
		return NOT_NOW
	if ctx == Context.BATTLE and not item.can_use_in_battle():
		return NOT_NOW
	return ""


## ¿Hay que elegir un Pokémon del equipo?
static func needs_pokemon(item: GameItem, ctx: Context) -> bool:
	if ctx == Context.FIELD:
		return item.field_use in [GameItem.FieldUse.ON_POKEMON, GameItem.FieldUse.TM,
			GameItem.FieldUse.HM, GameItem.FieldUse.TR]
	return item.battle_use in [GameItem.BattleUse.ON_POKEMON, GameItem.BattleUse.ON_MOVE]


## ¿Hay que elegir además un movimiento? (Éter, Más PP...)
static func needs_move(item: GameItem) -> bool:
	var e := effect_of(item)
	if e == &"restore_pp":
		return not bool(item.effect_params.get("all_moves", false))
	return e in ON_MOVE


## Antes de usarlo sobre `pkmn`: "" si tendría efecto; si no, el motivo.
static func check_on(item: GameItem, pkmn: PartyPokemon, ctx: Context = Context.FIELD, move_index: int = -1) -> String:
	var e := effect_of(item)
	var a := item.effect_params
	if custom.has(e):
		return ""
	var fainted := pkmn.is_fainted()
	match e:
		&"heal_hp":
			return NO_EFFECT if fainted or pkmn.hp >= pkmn.max_hp() else ""
		&"full_restore":
			return NO_EFFECT if fainted or (pkmn.hp >= pkmn.max_hp() and pkmn.status.is_empty()) else ""
		&"cure_status":
			return "" if not fainted and _cures(a, pkmn.status) else NO_EFFECT
		&"revive":
			return "" if fainted else NO_EFFECT
		&"restore_pp":
			if fainted and ctx == Context.BATTLE:
				return NO_EFFECT
			if bool(a.get("all_moves", false)):
				for i in pkmn.moves.size():
					if pkmn.move_pp[i] < pkmn.move_max_pp(i):
						return ""
				return NO_EFFECT
			if move_index >= 0:
				return "" if pkmn.move_pp[move_index] < pkmn.move_max_pp(move_index) else NO_EFFECT
			return ""
		&"pp_up":
			if move_index >= 0:
				var mv := BattleDex.get_move(pkmn.moves[move_index])
				return NO_EFFECT if pkmn.pp_ups[move_index] >= 3 or (mv != null and mv.no_pp_boosts) else ""
			return ""
		&"ev_up":
			var s: String = a.get("stat", "hp")
			return NO_EFFECT if int(pkmn.evs.get(s, 0)) >= PartyPokemon.MAX_EV_STAT or pkmn.ev_total() >= PartyPokemon.MAX_EV_TOTAL else ""
		&"ev_down":
			return NO_EFFECT if int(pkmn.evs.get(a.get("stat", "hp"), 0)) <= 0 else ""
		&"ev_reset":
			return NO_EFFECT if pkmn.ev_total() == 0 else ""
		&"mint":
			return NO_EFFECT if pkmn.nature == a.get("nature", "") else ""
		&"level_up", &"exp_candy":
			return NO_EFFECT if pkmn.level >= PartyPokemon.MAX_LEVEL else ""
		&"ability_capsule":
			var sp := pkmn.get_species()
			if sp == null or not (pkmn.ability_slot in ["0", "1"]):
				return NO_EFFECT
			var other := "1" if pkmn.ability_slot == "0" else "0"
			return "" if sp.abilities.has(other) and sp.abilities[other] != null and String(sp.abilities[other].id) != pkmn.ability else NO_EFFECT
		&"ability_patch":
			var sp := pkmn.get_species()
			return "" if sp != null and sp.abilities.has("H") and sp.abilities["H"] != null and pkmn.ability_slot != "H" else NO_EFFECT
		&"evolution_item":
			return "" if evolution_for(pkmn, item) != null else NO_EFFECT
		&"teach_move":
			if item.move == &"":
				return NO_EFFECT
			if pkmn.knows_move(item.move):
				return "%s ya conoce %s." % [pkmn.display_name(), move_name(item.move)]
			return "" if pkmn.can_learn(item.move) else "%s no puede aprender %s." % [pkmn.display_name(), move_name(item.move)]
	return NO_EFFECT


## Usa el objeto sobre `pkmn`. Para teach_move con 4 movimientos, `replace_index` es el que se
## olvida (si falta, devuelve {"ok": false, "needs_replace": true}). No quita el objeto de la
## mochila: eso lo hace quien llama si "consume" es true.
static func use_on(item: GameItem, pkmn: PartyPokemon, ctx: Context = Context.FIELD,
		move_index: int = -1, replace_index: int = -1) -> Dictionary:
	var e := effect_of(item)
	var a := item.effect_params
	if custom.has(e):
		return (custom[e] as Callable).call(item, pkmn, ctx, {"move_index": move_index, "replace_index": replace_index})
	var why := check_on(item, pkmn, ctx, move_index)
	if not why.is_empty():
		return _result(false, why, false)
	var name := pkmn.display_name()
	match e:
		&"heal_hp":
			var amount := _heal_amount(a, pkmn)
			var healed := mini(amount, pkmn.max_hp() - pkmn.hp)
			pkmn.hp += healed
			return _result(true, "%s ha recuperado %d PS." % [name, healed])
		&"full_restore":
			var healed := pkmn.max_hp() - pkmn.hp
			pkmn.hp = pkmn.max_hp()
			var had := pkmn.status
			pkmn.status = ""
			if healed > 0:
				return _result(true, "%s ha recuperado %d PS." % [name, healed])
			return _result(true, "%s %s." % [name, CURE_TEXT.get(had, "se ha recuperado")])
		&"cure_status":
			var had := pkmn.status
			pkmn.status = ""
			return _result(true, "%s %s." % [name, CURE_TEXT.get(had, "se ha recuperado")])
		&"revive":
			pkmn.hp = maxi(1, int(pkmn.max_hp() * float(a.get("fraction", 0.5))))
			pkmn.status = ""
			return _result(true, "%s ha recuperado la salud." % name)
		&"restore_pp":
			var idx: Array = range(pkmn.moves.size()) if bool(a.get("all_moves", false)) else [move_index]
			for i in idx:
				var mx := pkmn.move_max_pp(i)
				pkmn.move_pp[i] = mx if bool(a.get("full", false)) else mini(mx, pkmn.move_pp[i] + int(a.get("amount", 10)))
			return _result(true, "Se han restaurado los PP." if idx.size() > 1 else "Se han restaurado los PP de %s." % move_name(pkmn.moves[move_index]))
		&"pp_up":
			var stages := int(a.get("stages", 1))
			var before := pkmn.move_max_pp(move_index)
			pkmn.pp_ups[move_index] = mini(3, pkmn.pp_ups[move_index] + stages)
			pkmn.move_pp[move_index] += pkmn.move_max_pp(move_index) - before
			return _result(true, "Han aumentado los PP de %s." % move_name(pkmn.moves[move_index]))
		&"ev_up":
			var s: String = a.get("stat", "hp")
			var room := mini(PartyPokemon.MAX_EV_STAT - int(pkmn.evs.get(s, 0)), PartyPokemon.MAX_EV_TOTAL - pkmn.ev_total())
			var old_max := pkmn.max_hp()
			pkmn.evs[s] = int(pkmn.evs.get(s, 0)) + mini(int(a.get("amount", 10)), room)
			if s == "hp" and pkmn.hp > 0:
				pkmn.hp += pkmn.max_hp() - old_max
			pkmn.happiness = mini(255, pkmn.happiness + 2)
			return _result(true, "Ha aumentado el %s de %s." % [STAT_NAMES[s], name])
		&"ev_down":
			var s: String = a.get("stat", "hp")
			pkmn.evs[s] = maxi(0, int(pkmn.evs.get(s, 0)) - int(a.get("amount", 10)))
			pkmn.hp = mini(pkmn.hp, pkmn.max_hp())
			pkmn.happiness = mini(255, pkmn.happiness + 10)
			return _result(true, "%s está más contento. ¡Ha bajado su %s!" % [name, STAT_NAMES[s]])
		&"ev_reset":
			for s in PartyPokemon.STATS:
				pkmn.evs[s] = 0
			pkmn.hp = mini(pkmn.hp, pkmn.max_hp())
			return _result(true, "Los puntos de esfuerzo de %s han vuelto a cero." % name)
		&"mint":
			pkmn.nature = String(a.get("nature", pkmn.nature))
			pkmn.hp = mini(pkmn.hp, pkmn.max_hp())
			return _result(true, "Ha cambiado la naturaleza de %s." % name)
		&"level_up":
			var pend := []
			var msg := _level_to(pkmn, pkmn.level + int(a.get("levels", 1)), pend)
			return _with_learn(_with_level_evolution(_result(true, msg), pkmn), pend)
		&"exp_candy":
			var lvl := pkmn.level
			pkmn.add_exp(int(a.get("exp", 100)))
			var msg := "%s ha ganado %d puntos de experiencia." % [name, int(a.get("exp", 100))]
			var pend := []
			if pkmn.level > lvl:
				var target := pkmn.level
				pkmn.level = lvl
				msg += "\n" + _level_to(pkmn, target, pend)
			return _with_learn(_with_level_evolution(_result(true, msg), pkmn), pend)
		&"ability_capsule":
			var sp := pkmn.get_species()
			pkmn.ability_slot = "1" if pkmn.ability_slot == "0" else "0"
			pkmn.ability = String(sp.abilities[pkmn.ability_slot].id)
			return _result(true, "La habilidad de %s ha cambiado a %s." % [name, sp.abilities[pkmn.ability_slot].name])
		&"ability_patch":
			var sp := pkmn.get_species()
			pkmn.ability_slot = "H"
			pkmn.ability = String(sp.abilities["H"].id)
			return _result(true, "La habilidad de %s ha cambiado a %s." % [name, sp.abilities["H"].name])
		&"evolution_item":
			# La evolución la hace quien usa el objeto (la mochila abre la escena de evolución
			# con r["evolve"]); sin escena, Evolutions.evolve(pkmn, r["evolve"]).
			var r := _result(true, "")
			r["evolve"] = Evolutions.item_target(pkmn, item.id, {"party": PlayerData.current.party if PlayerData.current else []})
			return r
		&"teach_move":
			var mv := String(item.move)
			if pkmn.moves.size() >= 4 and replace_index < 0:
				var r := _result(false, "%s quiere aprender %s, pero ya conoce cuatro movimientos." % [name, move_name(mv)], false)
				r["needs_replace"] = true
				return r
			var forgot := move_name(pkmn.moves[replace_index]) if pkmn.moves.size() >= 4 else ""
			pkmn.learn_move(mv, replace_index)
			var msg := "¡%s ha aprendido %s!" % [name, move_name(mv)]
			if not forgot.is_empty():
				msg = "%s ha olvidado %s.\n%s" % [name, forgot, msg]
			return _result(true, msg, item.consumable)
	return _result(false, NO_EFFECT, false)


## Objetos que no se usan sobre un Pokémon (fuera de combate). `data` = PlayerData.
## Devuelve también "action" para lo que tiene que hacer el mapa al cerrar la mochila:
## "escape_rope", "bicycle" o "field_hook".
static func use_direct(item: GameItem, data: PlayerData, ctx: Context = Context.FIELD) -> Dictionary:
	var e := effect_of(item)
	if custom.has(e):
		return (custom[e] as Callable).call(item, null, ctx, {"data": data})
	match e:
		&"repel":
			if data.repel_steps > 0:
				return _result(false, "Aún tienes activo el efecto de un repelente.", false)
			data.repel_steps = int(item.effect_params.get("steps", 100))
			data.repel_item = item.id
			return _result(true, "Has usado %s.\nLos Pokémon salvajes débiles no se acercarán." % item.name)
		&"escape_rope":
			if data.escape_scene.is_empty():
				return _result(false, "¡No puedes usar eso aquí!", false)
			var r := _result(true, "Has usado %s." % item.name, item.consumable)
			r["action"] = "escape_rope"
			return r
		&"bicycle":
			var r := _result(true, "", false)
			r["action"] = "bicycle"
			return r
		&"field_hook":
			var r := _result(true, "", false)
			r["action"] = "field_hook"
			return r
	return _result(false, NOT_NOW, false)


## Especie a la que evoluciona `pkmn` con `item` (Piedra Trueno...) según su árbol de evolución
## (EvolutionTree), o null.
static func evolution_for(pkmn: PartyPokemon, item: GameItem) -> BattleSpecies:
	var e := Evolutions.item_target(pkmn, item.id, {"party": PlayerData.current.party if PlayerData.current else []})
	return BattleDex.get_species(e.into) if e != null else null


## Tras subir de nivel con un objeto: r["evolve"] con la evolución por nivel que toque (o nada).
static func _with_level_evolution(r: Dictionary, pkmn: PartyPokemon) -> Dictionary:
	var e := Evolutions.level_up_target(pkmn, {"party": PlayerData.current.party if PlayerData.current else []})
	if e != null:
		r["evolve"] = e
	return r


static func move_name(move_id: String) -> String:
	var names := _move_names()
	if names.has(move_id):
		return names[move_id]
	var mv := BattleDex.get_move(move_id)
	return mv.name if mv else move_id


## Nombre en español de una habilidad (id o nombre de Showdown: "drought", "Drought" -> «Sequía»;
## res://data/text/abilities_es.json, de tools/rpg/build_items.py). Si no está, el que se da.
static func ability_name(ability: String) -> String:
	if _ability_names.is_empty() and FileAccess.file_exists("res://data/text/abilities_es.json"):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/text/abilities_es.json"))
		_ability_names = d if d is Dictionary else {"": ""}
	var id := ""
	for ch in ability.to_lower():
		if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9"):
			id += ch
	return String(_ability_names.get(id, ability))


static var _ability_names: Dictionary = {}
static var _names: Dictionary = {}
static func _move_names() -> Dictionary:
	if _names.is_empty() and FileAccess.file_exists("res://data/text/moves_es.json"):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/text/moves_es.json"))
		_names = d if d is Dictionary else {"": ""}
	return _names


static func _cures(args: Dictionary, status: String) -> bool:
	if status.is_empty():
		return false
	var list: Array = args.get("status", ["all"])
	return list.has("all") or list.has(status)


static func _heal_amount(args: Dictionary, pkmn: PartyPokemon) -> int:
	if bool(args.get("full", false)):
		return pkmn.max_hp()
	if args.has("fraction"):
		return maxi(1, int(pkmn.max_hp() * float(args["fraction"])))
	return int(args.get("amount", 20))


## Tras subir de nivel con un objeto: r["aprender"] con los movimientos que no cabían (cuatro ya
## sabidos); quien usa el objeto los ofrece con AprenderMovimiento (olvidar uno o desistir).
static func _with_learn(r: Dictionary, pendientes: Array) -> Dictionary:
	if not pendientes.is_empty():
		r["aprender"] = pendientes
	return r


## Sube de nivel (Caramelo Raro): aprende los movimientos nuevos si hay hueco (los que no caben van a
## `pendientes`, en orden) y evoluciona por nivel si toca. Devuelve los mensajes.
static func _level_to(pkmn: PartyPokemon, target: int, pendientes: Array = []) -> String:
	var lines := PackedStringArray()
	var name := pkmn.display_name()
	while pkmn.level < mini(target, PartyPokemon.MAX_LEVEL):
		pkmn.set_level(pkmn.level + 1)
		lines.append("¡%s ha subido al nivel %d!" % [name, pkmn.level])
		var sp := pkmn.get_species()
		for mv in _moves_at_level(sp, pkmn.level):
			if pkmn.knows_move(mv):
				continue
			if pkmn.moves.size() < 4 and pendientes.is_empty():
				pkmn.learn_move(mv)
				lines.append("¡%s ha aprendido %s!" % [name, move_name(mv)])
			elif not pendientes.has(mv):
				pendientes.append(mv)
	return "\n".join(lines)


static func _moves_at_level(sp: BattleSpecies, lvl: int) -> PackedStringArray:
	var out := PackedStringArray()
	var ls := sp.get_learnset()
	var tag := "9L%d" % lvl
	for move_id in ls:
		if (ls[move_id] as PackedStringArray).has(tag):
			out.append(String(move_id))
	return out
