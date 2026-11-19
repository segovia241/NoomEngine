class_name PksCommands
extends RefCounted
## Los comandos de script de pokeemerald (asm/macros/event.inc, src/scrcmd.c) hechos con Nova.
## Cada uno es func(ctx: PksScriptContext, args: Array) -> Variant (ver PksScriptContext: null
## sigue, un Callable espera, STOP para). Lista completa y ejemplos: docs/SCRIPTING.md.
##
## Para añadir uno sin tocar este archivo: NovaScript.register_command("nombre", func(ctx, args): ...).

const MSGBOX_NPC := 2
const MSGBOX_SIGN := 3
const MSGBOX_DEFAULT := 4
const MSGBOX_YESNO := 5
const MSGBOX_AUTOCLOSE := 6


static func register_all() -> void:
	var c := NovaScript.commands
	# --- Flujo
	c["end"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		ctx.finish()
		return PksScriptContext.STOP
	c["return"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		ctx.do_return()
		return PksScriptContext.STOP if ctx.done else null
	c["goto"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		ctx.goto_label(_arg(a, 0))
		return null
	c["call"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		ctx.call_label(_arg(a, 0))
		return null
	c["nop"] = func(_ctx: PksScriptContext, _a: Array) -> Variant: return null
	c["nop1"] = c["nop"]
	c["waitstate"] = c["nop"]
	c["goto_if_set"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		if NovaScript.get_flag(_arg(a, 0)):
			ctx.goto_label(_arg(a, 1))
		return null
	c["goto_if_unset"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		if not NovaScript.get_flag(_arg(a, 0)):
			ctx.goto_label(_arg(a, 1))
		return null
	c["call_if_set"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		if NovaScript.get_flag(_arg(a, 0)):
			ctx.call_label(_arg(a, 1))
		return null
	c["call_if_unset"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		if not NovaScript.get_flag(_arg(a, 0)):
			ctx.call_label(_arg(a, 1))
		return null
	c["compare"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		ctx.comparison = _compare(NovaScript.value(_arg(a, 0)), NovaScript.value(_arg(a, 1)))
		return null
	c["compare_var_to_value"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		ctx.comparison = _compare(NovaScript.value(_arg(a, 0)), NovaScript.raw_value(_arg(a, 1)))
		return null
	c["compare_var_to_var"] = c["compare"]
	# goto_if_eq LABEL (tras compare) o goto_if_eq VAR, VALOR, LABEL (las macros nuevas).
	for cond in ["lt", "eq", "gt", "le", "ge", "ne"]:
		c["goto_if_" + cond] = Callable(PksCommands, "_cond_jump").bind(cond, false)
		c["call_if_" + cond] = Callable(PksCommands, "_cond_jump").bind(cond, true)
	c["goto_if"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		if _test(ctx.comparison, NovaScript.value(_arg(a, 0))):
			ctx.goto_label(_arg(a, 1))
		return null
	c["call_if"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		if _test(ctx.comparison, NovaScript.value(_arg(a, 0))):
			ctx.call_label(_arg(a, 1))
		return null
	# switch VAR / case VALOR, ETIQUETA: las macros de pokeemerald (copyvar VAR_0x8000, VAR y
	# compare VAR_0x8000, VALOR + goto_if_eq).
	c["switch"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_var("VAR_0x8000", NovaScript.value(_arg(a, 0)))
		return null
	c["case"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		ctx.comparison = _compare(NovaScript.get_var("VAR_0x8000"), NovaScript.value(_arg(a, 0)))
		if ctx.comparison == 1:
			ctx.goto_label(_arg(a, 1))
		return null

	# --- Flags y vars
	c["setflag"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_flag(_arg(a, 0), true)
		return null
	c["clearflag"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_flag(_arg(a, 0), false)
		return null
	c["checkflag"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		ctx.comparison = 1 if NovaScript.get_flag(_arg(a, 0)) else 0
		return null
	c["setvar"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_var(_arg(a, 0), NovaScript.raw_value(_arg(a, 1)))
		return null
	c["addvar"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_var(_arg(a, 0), NovaScript.get_var(_arg(a, 0)) + NovaScript.raw_value(_arg(a, 1)))
		return null
	c["subvar"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_var(_arg(a, 0), NovaScript.get_var(_arg(a, 0)) - NovaScript.value(_arg(a, 1)))
		return null
	c["copyvar"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_var(_arg(a, 0), NovaScript.get_var(_arg(a, 1)))
		return null
	c["setorcopyvar"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_var(_arg(a, 0), NovaScript.value(_arg(a, 1)))
		return null
	c["random"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		var n := maxi(1, NovaScript.value(_arg(a, 0)))
		NovaScript.set_var("VAR_RESULT", RpgRandom.next() % n)
		return null
	c["checktrainerflag"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		ctx.comparison = 1 if NovaScript.trainer_defeated(_arg(a, 0)) else 0
		return null
	c["settrainerflag"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_trainer_defeated(_arg(a, 0), true)
		return null
	c["cleartrainerflag"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_trainer_defeated(_arg(a, 0), false)
		return null

	# --- Mensajes
	c["msgbox"] = Callable(PksCommands, "_msgbox")
	c["message"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		_show(ctx, _text(ctx, _arg(a, 0)), true)
		return null
	c["waitmessage"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		return func() -> bool: return ctx.map.message_box == null or not ctx.map.message_box.is_open() or ctx.map.message_box.is_printed()
	c["closemessage"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		if ctx.map.message_box != null:
			ctx.map.message_box.close()
		return null
	c["waitbuttonpress"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		var start := ctx.map.frame_count
		return func() -> bool: return ctx.map.frame_count > start and (ctx.map.new_keys & (RpgInput.A | RpgInput.B)) != 0
	c["yesnobox"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		return _choose(ctx, PackedStringArray(["Sí", "No"]), 0, true, 0, true)
	# multichoice X, Y, OPCIONES, B_CANCELA: las opciones son un texto con una por línea o
	# separadas por «|» (multichoice(0, 0, "Agua|Fuego|Planta", TRUE)).
	c["multichoice"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var opts := _options(ctx, _arg(a, 2))
		return _choose(ctx, opts, 0, NovaScript.value(_arg(a, 3, "0")) == 0, 127, false)
	c["multichoicedefault"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var opts := _options(ctx, _arg(a, 2))
		return _choose(ctx, opts, NovaScript.value(_arg(a, 3, "0")), NovaScript.value(_arg(a, 4, "0")) == 0, 127, false)
	c["bufferstring"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_string_var(_arg(a, 0), NovaScript.format_text(_text(ctx, _arg(a, 1))))
		return null
	c["bufferspeciesname"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_string_var(_arg(a, 0), _species_name(NovaScript.species_id(_arg(a, 1))))
		return null
	c["bufferitemname"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		var it := GameItem.get_item(StringName(NovaScript.item_id(_arg(a, 1))))
		NovaScript.set_string_var(_arg(a, 0), it.name if it != null else _arg(a, 1))
		return null
	c["buffernumberstring"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_string_var(_arg(a, 0), str(NovaScript.value(_arg(a, 1))))
		return null

	# --- Objetos y movimientos
	c["lock"] = func(ctx: PksScriptContext, _a: Array) -> Variant: return _lock(ctx, false)
	c["lockall"] = func(ctx: PksScriptContext, _a: Array) -> Variant: return _lock(ctx, true)
	c["release"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		ctx.release_all()
		return null
	c["releaseall"] = c["release"]
	c["faceplayer"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		if ctx.object != null and ctx.object != ctx.map.player:
			ctx.object.clear_held_movement_if_active()
			ctx.object.face_player()
		return null
	c["applymovement"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var o := _object(ctx, _arg(a, 0))
		if o != null:
			ctx.start_movement(o, ctx.program.movement(_arg(a, 1)))
		return null
	c["waitmovement"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var id := _arg(a, 0, "0")
		var o: ObjectEvent = null if id == "0" else _object(ctx, id)
		return func() -> bool: return ctx.movement_finished(o)
	c["turnobject"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var o := _object(ctx, _arg(a, 0))
		if o != null:
			var d := NovaScript.value(_arg(a, 1))
			if o == ctx.map.player:
				ctx.map.player.object_event_turn(d)
			else:
				o.clear_held_movement_if_active()
				o.set_held_movement(ObjectEvent.get_face_direction_movement_action(d))
		return null
	c["removeobject"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var o := _object(ctx, _arg(a, 0))
		if o != null and o != ctx.map.player:
			# Como RemoveObjectEventByLocalIdAndMap: si tiene flag, se pone (no vuelve a salir).
			if not o.event_flag.is_empty():
				NovaScript.set_flag(o.event_flag, true)
			ctx.map.remove_object(o)
		return null
	c["setobjectxy"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var o := _object(ctx, _arg(a, 0))
		if o != null:
			o.move_to_map_coords(NovaScript.value(_arg(a, 1)), NovaScript.value(_arg(a, 2)))
		return null

	# --- Combates
	# trainerbattle_single TRAINER, TEXTO_INICIO, TEXTO_DERROTA[, SCRIPT_DESPUÉS]: si ya está
	# vencido, sigue; si no, dice su texto, combate y, si se gana, queda vencido (y va al script de
	# después, si lo hay; si no, el script acaba).
	c["trainerbattle_single"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		return _trainer_battle(ctx, _arg(a, 0), _arg(a, 1), _arg(a, 2), _arg(a, 3))
	c["trainerbattle_no_intro"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		return _trainer_battle(ctx, _arg(a, 0), "", _arg(a, 1), "")
	c["setwildbattle"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		ctx.wild_battle = [NovaScript.species_id(_arg(a, 0)), NovaScript.value(_arg(a, 1, "5")), NovaScript.item_id(_arg(a, 2, "ITEM_NONE"))]
		return null
	# dowildbattle: el combate de setwildbattle; al volver, VAR_RESULT = B_OUTCOME_*.
	c["dowildbattle"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		if ctx.wild_battle.is_empty():
			ctx.fail("dowildbattle sin setwildbattle")
			return null
		var w: Array = ctx.wild_battle
		var info := {"kind": "wild", "pokemon": [{"species": w[0], "level": w[1], "item": w[2]}]}
		return ctx.start_battle(info, NovaScript.OUTCOME_WON)

	# --- Pokémon, objetos y dinero
	# givemon ESPECIE, NIVEL[, OBJETO]: VAR_RESULT 0 al equipo, 1 al PC, 2 no cabe.
	c["givemon"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		var pk := PartyPokemon.create(NovaScript.species_id(_arg(a, 0)), NovaScript.value(_arg(a, 1, "5")))
		var result := 2
		if pk != null and PlayerData.current != null:
			var item := NovaScript.item_id(_arg(a, 2, "ITEM_NONE"))
			if item != "none":
				pk.item = StringName(item)
			match PlayerData.current.receive(pk):
				"party": result = 0
				"pc": result = 1
		NovaScript.set_var("VAR_RESULT", result)
		return null
	# Nova: setmonexp PUESTO, EXP — el Pokémon del equipo en ese puesto (0 = el primero) pasa a tener
	# esa experiencia total (y el nivel que le toque). VAR_RESULT 1 si existe.
	c["setmonexp"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var pk := _party_mon(ctx, _arg(a, 0))
		if pk != null:
			var curve := GrowthRate.curve_of(pk.species)
			var exp := clampi(NovaScript.value(_arg(a, 1)), 0, pk.exp_at(PartyPokemon.MAX_LEVEL))
			var lv := clampi(GrowthRate.level_for(curve, exp), 1, PartyPokemon.MAX_LEVEL)
			if lv != pk.level:
				pk.experience = 0
				pk.set_level(lv)
			pk.experience = exp
		NovaScript.set_var("VAR_RESULT", 1 if pk != null else 0)
		return null
	# Nova: setmonexpleft PUESTO, PUNTOS — le deja a PUNTOS de experiencia de subir al nivel
	# siguiente, sin cambiar su nivel (setmonexpleft(0, 1): le falta 1 punto).
	c["setmonexpleft"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var pk := _party_mon(ctx, _arg(a, 0))
		if pk != null and pk.level < PartyPokemon.MAX_LEVEL:
			var left := clampi(NovaScript.value(_arg(a, 1)), 1, pk.exp_at(pk.level + 1) - pk.exp_at(pk.level))
			pk.experience = pk.exp_at(pk.level + 1) - left
		NovaScript.set_var("VAR_RESULT", 1 if pk != null else 0)
		return null
	c["getpartysize"] = func(_ctx: PksScriptContext, _a: Array) -> Variant:
		NovaScript.set_var("VAR_RESULT", PlayerData.current.party.size() if PlayerData.current != null else 0)
		return null
	c["additem"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_var("VAR_RESULT", 1 if _bag().add(StringName(NovaScript.item_id(_arg(a, 0))), NovaScript.value(_arg(a, 1, "1"))) else 0)
		return null
	c["removeitem"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_var("VAR_RESULT", 1 if _bag().remove(StringName(NovaScript.item_id(_arg(a, 0))), NovaScript.value(_arg(a, 1, "1"))) else 0)
		return null
	c["checkitem"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_var("VAR_RESULT", 1 if _bag().has(StringName(NovaScript.item_id(_arg(a, 0))), NovaScript.value(_arg(a, 1, "1"))) else 0)
		return null
	c["checkitemspace"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_var("VAR_RESULT", 1 if _bag().can_add(StringName(NovaScript.item_id(_arg(a, 0))), NovaScript.value(_arg(a, 1, "1"))) else 0)
		return null
	# giveitem OBJETO[, CANTIDAD]: lo añade y dice «¡Has obtenido X!» (std_obtain_item).
	c["giveitem"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var id := StringName(NovaScript.item_id(_arg(a, 0)))
		var qty := NovaScript.value(_arg(a, 1, "1"))
		var ok := _bag().add(id, qty)
		NovaScript.set_var("VAR_RESULT", 1 if ok else 0)
		var it := GameItem.get_item(id)
		var name: String = it.name if it != null else String(id)
		var text := ("¡Has obtenido %s!" % name) if qty <= 1 else ("¡Has obtenido %d %s!" % [qty, it.name_plural if it != null and not it.name_plural.is_empty() else name])
		if not ok:
			text = "No te queda sitio en la mochila..."
		_show(ctx, text, false)
		return _wait_closed(ctx)
	# finditem OBJETO[, CANTIDAD]: un objeto del suelo (Std_FindItem de pokeemerald). Si cabe en la
	# mochila dice «¡X encontró Y!» y quita el objeto del mapa (con su event_flag, para que no vuelva
	# a salir); si no cabe, se queda donde estaba. VAR_RESULT = 1 si lo cogió. Un objeto oculto es
	# un ObjectEvent sin gráfico con el mismo script.
	c["finditem"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var id := StringName(NovaScript.item_id(_arg(a, 0)))
		var qty := NovaScript.value(_arg(a, 1, "1"))
		var ok := _bag().add(id, qty)
		NovaScript.set_var("VAR_RESULT", 1 if ok else 0)
		var it := GameItem.get_item(id)
		var what := (it.display_name(qty) if it != null else String(id))
		if qty > 1:
			what = "%d %s" % [qty, what]
		var who := PlayerData.current.player_name
		if ok:
			var o := ctx.object
			if o != null and o != ctx.map.player:
				if not o.event_flag.is_empty():
					NovaScript.set_flag(o.event_flag, true)
				ctx.map.remove_object(o)
			_show(ctx, "¡%s encontró %s!" % [who, what], false)
		else:
			_show(ctx, "%s encontró %s, pero no le queda sitio en la mochila..." % [who, what], false)
		return _wait_closed(ctx)
	# pokemart LISTA: la tienda con los objetos de la lista (`mart(Lista) { ITEM_X ... }`).
	c["pokemart"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var items: Array = []
		for i in ctx.program.mart(_arg(a, 0)):
			items.append(NovaScript.item_id(String(i)))
		return _open_screen(ctx, "shop", [items])
	c["addmoney"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		PlayerData.current.add_money(NovaScript.value(_arg(a, 0)))
		return null
	c["removemoney"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		PlayerData.current.add_money(-NovaScript.value(_arg(a, 0)))
		return null
	c["checkmoney"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_var("VAR_RESULT", 1 if PlayerData.current.money >= NovaScript.value(_arg(a, 0)) else 0)
		return null

	# --- Clima (setweather guarda; doweather lo pone con fundido; resetweather vuelve al del mapa)
	c["setweather"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_map_weather(ctx.map, NovaScript.value(_arg(a, 0)))
		return null
	c["resetweather"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		NovaScript.set_map_weather(ctx.map, -1)
		return null
	c["doweather"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		if ctx.map != null and not ctx.immediate:
			ctx.map.refresh_weather_with_fade()
		return null

	# --- Sonido y esperas
	c["delay"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var until := ctx.map.frame_count + NovaScript.value(_arg(a, 0))
		return func() -> bool: return ctx.map.frame_count >= until
	c["playse"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		if ctx.map != null and ctx.map.field_effects != null:
			ctx.map.field_effects.play_se(StringName(_arg(a, 0).trim_prefix("SE_").to_lower()))
		return null
	c["waitse"] = c["nop"]
	c["playmoncry"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		_play_cry(ctx, NovaScript.species_id(_arg(a, 0)))
		return null
	c["waitmoncry"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		var p: Variant = ctx.data.get("cry_player")
		return func() -> bool: return not is_instance_valid(p) or not (p as AudioStreamPlayer).playing

	# --- special / specialvar (NovaScript.register_special)
	c["special"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		return _special(ctx, _arg(a, 0), "")
	c["specialvar"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		return _special(ctx, _arg(a, 1), _arg(a, 0))
	NovaScript.specials["HealPlayerParty"] = func(_ctx: PksScriptContext) -> Variant:
		if PlayerData.current != null:
			PlayerData.current.heal_party()
		return null
	NovaScript.specials["GetBattleOutcome"] = func(_ctx: PksScriptContext) -> Variant:
		return NovaScript.battle_outcome
	NovaScript.specials["GetPlayerFacingDirection"] = func(ctx: PksScriptContext) -> Variant:
		return ctx.map.player.facing_direction if ctx.map != null and ctx.map.player != null else 0


# ---------------------------------------------------------------------------
# Ayudas
# ---------------------------------------------------------------------------

static func _arg(a: Array, i: int, default_value := "") -> String:
	return String(a[i]) if i < a.size() else default_value


static func _compare(a: int, b: int) -> int:
	return 0 if a < b else (1 if a == b else 2)


## sScriptConditionTable de pokeemerald: condición (0 lt, 1 eq, 2 gt, 3 le, 4 ge, 5 ne) y
## resultado de compare.
static func _test(comparison: int, condition: int) -> bool:
	match condition:
		0: return comparison == 0
		1: return comparison == 1
		2: return comparison == 2
		3: return comparison != 2
		4: return comparison != 0
		5: return comparison != 1
	return false


static func _cond_jump(ctx: PksScriptContext, a: Array, cond: String, is_call: bool) -> Variant:
	var label := _arg(a, 0)
	if a.size() >= 3:
		ctx.comparison = _compare(NovaScript.value(_arg(a, 0)), NovaScript.value(_arg(a, 1)))
		label = _arg(a, 2)
	var conds := {"lt": 0, "eq": 1, "gt": 2, "le": 3, "ge": 4, "ne": 5}
	if _test(ctx.comparison, conds[cond]):
		if is_call:
			ctx.call_label(label)
		else:
			ctx.goto_label(label)
	return null


## Texto de un argumento: la etiqueta de un texto del programa (o el texto tal cual, si no lo es).
static func _text(ctx: PksScriptContext, arg: String) -> String:
	if ctx.program.has_label(arg):
		return ctx.program.text(arg)
	return PksProgram.unquote(arg)


static func _options(ctx: PksScriptContext, arg: String) -> PackedStringArray:
	var t := NovaScript.format_text(_text(ctx, arg))
	var parts := t.split("|") if t.contains("|") else t.split("\n")
	var out := PackedStringArray()
	for p in parts:
		if not p.strip_edges().is_empty():
			out.append(p.strip_edges())
	return out


static func _show(ctx: PksScriptContext, text: String, hold: bool) -> void:
	if ctx.map != null and ctx.map.message_box != null and not ctx.immediate:
		ctx.map.player_controls_locked = true
		ctx.map.message_box.show_message(NovaScript.format_text(text), hold)


static func _wait_closed(ctx: PksScriptContext) -> Callable:
	return func() -> bool: return ctx.map.message_box == null or not ctx.map.message_box.is_open()


## msgbox TEXTO[, TIPO]: los Std_MsgboxX de pokeemerald (data/scripts/std_msgbox.inc).
static func _msgbox(ctx: PksScriptContext, a: Array) -> Variant:
	var text := _text(ctx, _arg(a, 0))
	var type := NovaScript.value(_arg(a, 1, "MSGBOX_DEFAULT")) if a.size() > 1 else MSGBOX_DEFAULT
	match type:
		MSGBOX_NPC:
			# lock, faceplayer, mensaje, A, release
			var lock_wait: Callable = _lock(ctx, false)
			ctx.data["npc_msg"] = true
			return func() -> bool:
				if lock_wait.is_valid() and not lock_wait.call():
					return false
				lock_wait = Callable()
				if ctx.data.get("npc_msg", false):
					ctx.data.erase("npc_msg")
					if ctx.object != null and ctx.object != ctx.map.player:
						ctx.object.clear_held_movement_if_active()
						ctx.object.face_player()
					_show(ctx, text, false)
				if ctx.map.message_box.is_open():
					return false
				ctx.release_all()
				return true
		MSGBOX_SIGN:
			_lock(ctx, true)
			_show(ctx, text, false)
			return func() -> bool:
				if ctx.map.message_box.is_open():
					return false
				ctx.release_all()
				return true
		MSGBOX_YESNO:
			_show(ctx, text, true)
			return _then(func() -> bool: return ctx.map.message_box.is_printed(),
				_choose(ctx, PackedStringArray(["Sí", "No"]), 0, true, 0, true))
		_:
			_show(ctx, text, false)
			return _wait_closed(ctx)


## Abre una pantalla del juego (NovaScript.register_screen) y espera a que se cierre. Sin pantalla
## registrada (o en una prueba sin mapa) no hace nada.
static func _open_screen(ctx: PksScriptContext, name: String, args: Array) -> Variant:
	if ctx.immediate or ctx.map == null or not NovaScript.screens.has(name):
		return null
	var screen: Variant = (NovaScript.screens[name] as Callable).call(ctx.map, args)
	if screen == null or not is_instance_valid(screen):
		return null
	var state := [false]
	(screen as Object).connect("closed", func(_a: Variant = null) -> void: state[0] = true)
	return func() -> bool: return state[0]


## Encadena dos esperas.
static func _then(first: Callable, second: Variant) -> Callable:
	var state := [false]
	return func() -> bool:
		if not state[0]:
			if not first.call():
				return false
			state[0] = true
		return not (second is Callable) or (second as Callable).call()


## Abre la caja de elección y espera; VAR_RESULT = la opción (Sí = 1 y No = 0 si `yes_no`).
static func _choose(ctx: PksScriptContext, opts: PackedStringArray, cursor: int, can_cancel: bool,
		cancel_value: int, yes_no: bool) -> Callable:
	var box: Array = [null]
	var start := ctx.map.frame_count
	return func() -> bool:
		if box[0] == null:
			var b := PksChoiceBox.new(opts, cursor, can_cancel, cancel_value)
			ctx.map.add_child(b)
			box[0] = b
			return false
		var b: PksChoiceBox = box[0]
		if ctx.map.frame_count <= start or not b.update(ctx.map.new_keys):
			return false
		var r := b.result
		if yes_no:
			r = 1 if r == 0 else 0   # Sí = 1 (YES), No o B = 0 (NO)
		NovaScript.set_var("VAR_RESULT", r)
		b.queue_free()
		if ctx.map.message_box != null and ctx.map.message_box.is_holding():
			ctx.map.message_box.close()
		return true


## lock / lockall (ScrCmd_lock: FreezeObjects_WaitForPlayerAndSelected): congela a los demás y
## espera a que el jugador (y con quien habla) se paren.
static func _lock(ctx: PksScriptContext, all: bool) -> Variant:
	var map := ctx.map
	if map == null or ctx.immediate:
		return null
	map.player_controls_locked = true
	ctx.released = false
	for o in map.objects:
		if o != map.player and (all or o != ctx.object):
			o.freeze()
	return func() -> bool:
		if map.player != null and not map.player.is_standing_still():
			return false
		if map.player != null:
			map.player.player_freeze()
			map.player.stop_avatar()
		if not all and ctx.object != null and ctx.object != map.player:
			if ctx.object.single_movement_active:
				return false
			ctx.object.freeze()
		return true


static func _object(ctx: PksScriptContext, id: String) -> ObjectEvent:
	var key: Variant = id
	if NovaScript.constant(id) != null:
		key = int(NovaScript.constant(id))
	elif id.is_valid_int() or id.begins_with("0x"):
		key = NovaScript.raw_value(id)
	var o := NovaScript.find_object(ctx.map, key)
	if o == null:
		ctx.fail("no hay ningún objeto «%s» en el mapa (nombre del nodo, local_id u OBJ_EVENT_ID_PLAYER)" % id)
	return o


## Pokémon del equipo en el puesto `arg` (0 = el primero), o null (avisa).
static func _party_mon(ctx: PksScriptContext, arg: String) -> PartyPokemon:
	var i := NovaScript.value(arg)
	var party: Array = PlayerData.current.party if PlayerData.current != null else []
	if i < 0 or i >= party.size():
		ctx.fail("no hay Pokémon en el puesto %d del equipo" % i)
		return null
	return party[i]


static func _bag() -> PlayerBag:
	return PlayerData.current.bag


static func _species_name(species: String) -> String:
	var sp := BattleDex.get_species(species)
	return sp.name if sp != null else species.capitalize()


static func _play_cry(ctx: PksScriptContext, species: String) -> void:
	var cry := BattleStageView.species_cry(species, false)
	if cry == null or ctx.map == null:
		return
	var p := AudioStreamPlayer.new()
	p.bus = &"Cries"
	p.stream = cry
	ctx.map.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
	ctx.data["cry_player"] = p


static func _special(ctx: PksScriptContext, name: String, var_name: String) -> Variant:
	var h: Callable = NovaScript.specials.get(name, Callable())
	if not h.is_valid():
		ctx.fail("special desconocido «%s» (NovaScript.register_special)" % name)
		return null
	var r: Variant = h.call(ctx)
	if not var_name.is_empty():
		NovaScript.set_var(var_name, int(r) if r != null and not (r is Callable) else 0)
	return r if r is Callable else null


static func _trainer_battle(ctx: PksScriptContext, trainer: String, intro: String, defeat: String, cont: String) -> Variant:
	if NovaScript.trainer_defeated(trainer):
		return null
	var td := NovaScript.trainer_data(trainer)
	if td == null:
		ctx.fail("no hay datos del entrenador %s (res://data/trainers/%s.tres)" % [trainer, trainer.trim_prefix("TRAINER_").to_lower()])
		return null
	var info := {"kind": "trainer", "trainer": trainer, "name": td.display_name(), "team": td.team,
		"prize": td.prize_money, "lose_text": NovaScript.format_text(_text(ctx, defeat)) if not defeat.is_empty() else td.lose_text,
		"format": td.battle_format, "continue": cont, "data": td}
	if intro.is_empty():
		return ctx.start_battle(info, NovaScript.OUTCOME_WON)
	_show(ctx, _text(ctx, intro), false)
	var started := [false]
	return func() -> bool:
		if ctx.map.message_box.is_open():
			return false
		if not started[0]:
			started[0] = true
			var r: Variant = ctx.start_battle(info, NovaScript.OUTCOME_WON)
			if r is StringName and r == PksScriptContext.STOP:
				ctx.done = true
		return true
