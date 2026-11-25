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
	# msgstyle NOMBRE: el estilo de caja (data/mensajes/<nombre>.tres: dialogo, grito, pensamiento,
	# cartel_0…3, sistema o uno propio) de los siguientes mensajes del script; msgstyle "" vuelve al de
	# cada tipo de mensaje.
	c["msgstyle"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		ctx.data["estilo_msg"] = PksProgram.unquote(_arg(a, 0, ""))
		return null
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
		if _is_camera(_arg(a, 0)):
			_camera_steps(ctx, ctx.program.movement(_arg(a, 1)))
			return null
		var o := _object(ctx, _arg(a, 0))
		if o != null:
			ctx.start_movement(o, ctx.program.movement(_arg(a, 1)))
		return null
	c["waitmovement"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var id := _arg(a, 0, "0")
		if _is_camera(id):
			return _wait_camera(ctx)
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

	# --- Cinemáticas (los eventos de B2W2; docs/guia_claude/11_eventos_mapa.md)
	_register_cutscene_commands(c)

	# --- Combates
	# trainerbattle_single TRAINER, TEXTO_INICIO, TEXTO_DERROTA[, SCRIPT_DESPUÉS]: si ya está
	# vencido, sigue; si no, dice su texto, combate y, si se gana, queda vencido (y va al script de
	# después, si lo hay; si no, el script acaba).
	c["trainerbattle_single"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		return _trainer_battle(ctx, _arg(a, 0), _arg(a, 1), _arg(a, 2), _arg(a, 3))
	c["trainerbattle_two_trainers"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		return _two_trainers_battle(ctx, a)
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
	# Nova: teachmove PUESTO, MOVIMIENTO — un tutor de movimientos: el Pokémon del equipo en ese puesto
	# (0 = el primero) aprende el movimiento como en B2W2; con cuatro, pregunta cuál olvidar (la ficha
	# en modo olvidar) o si desiste. VAR_RESULT 1 si lo aprendió, 0 si no. Lo hace la pantalla
	# «teachmove» del juego (NovaScript.register_screen; AprenderMovimiento.open_for_script en la
	# plantilla). Sin ella, lo aprende solo si hay hueco.
	c["teachmove"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var pk := _party_mon(ctx, _arg(a, 0))
		var mv := NovaScript.move_id(_arg(a, 1))
		NovaScript.set_var("VAR_RESULT", 0)
		if pk == null or mv.is_empty() or pk.knows_move(mv):
			return null
		if NovaScript.screens.has("teachmove") and not ctx.immediate and ctx.map != null:
			return _open_screen(ctx, "teachmove", [pk, mv])
		if pk.moves.size() < 4:
			pk.learn_move(mv)
			NovaScript.set_var("VAR_RESULT", 1)
		return null
	# Nova: choosestarter — la caja del Pokémon inicial de B2W2 (callPoke3Select): los tres de
	# data/inicial/inicial.tres (ConfigInicial), «¡X eligió a Y!» con la fanfarria y el mote. Da el
	# Pokémon y pone VAR_RESULT (0, 1 o 2), VAR_STARTER_MON, VAR_RIVAL_STARTER, STR_VAR_1 (el elegido) y
	# STR_VAR_2 (el del rival). Lo hace la pantalla «starter» del juego (NovaScript.register_screen;
	# EleccionInicial.open_for_script en la plantilla).
	c["choosestarter"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		NovaScript.set_var("VAR_RESULT", 0)
		if not NovaScript.screens.has("starter"):
			ctx.fail("choosestarter: no hay pantalla «starter» (NovaScript.register_screen)")
			return null
		return _open_screen(ctx, "starter", [])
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
		elif not ctx.immediate:
			NovaScript.play_fanfare("key_item" if it != null and it.is_key_item() else "item")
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
			if not ctx.immediate:
				NovaScript.play_fanfare("key_item" if it != null and it.is_key_item() else "item")
			var o := ctx.object
			if o != null and o != ctx.map.player:
				if not o.event_flag.is_empty():
					NovaScript.set_flag(o.event_flag, true)
				ctx.map.remove_object(o)
			_show(ctx, "¡%s encontró %s!" % [who, what], false)
			# Como B2W2 (global_7000: PlayerSetSpecialSequence 16 + movimiento 154 mientras sale el
			# mensaje): el jugador alza el objeto (pose «objeto», con gráficos de B2W2) y, encima, se ve
			# su icono. Al cerrarse el mensaje, vuelve a su cuadro.
			var pl: ObjectEvent = ctx.map.player if ctx.map != null else null
			if pl != null and not ctx.immediate:
				var icono := pl.mostrar_icono_encima(it.get_icon() if it != null else null)
				pl.reproducir_pose("objeto")
				var espera := _wait_closed(ctx)
				return func() -> bool:
					if not espera.call():
						return false
					pl.terminar_pose()
					if is_instance_valid(icono):
						icono.queue_free()
					return true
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

	# --- Música (playbgm, savebgm, fadedefaultbgm, fadenewbgm, fadeoutbgm, fadeinbgm)
	# MUS_X se busca en data/music (NovaScript.music_track). playbgm cambia de golpe; las demás
	# se funden. fadeoutbgm apaga la música "por un rato": fadeinbgm la recupera.
	c["playbgm"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var t := _track(a, 0)
		if t != null:
			if NovaScript.value(_arg(a, 1, "0")) != 0:
				NovaScript.saved_music = t
			if not ctx.immediate and ctx.map != null:
				RpgMusic.play(t, ctx.map.get_tree(), 0.0)
		return null
	c["savebgm"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.saved_music = _track(a, 0)
		return null
	c["fadedefaultbgm"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		NovaScript.saved_music = null
		if not ctx.immediate and ctx.map != null and ctx.map.music != null:
			RpgMusic.play(ctx.map.music, ctx.map.get_tree())
		return null
	c["fadenewbgm"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var t := _track(a, 0)
		if t != null and not ctx.immediate and ctx.map != null:
			RpgMusic.play(t, ctx.map.get_tree())
		return null
	c["fadeoutbgm"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		if ctx.immediate or ctx.map == null:
			return null
		NovaScript.paused_music = RpgMusic.current()
		return _wait_tween(RpgMusic.fade_out(_fade_seconds(NovaScript.value(_arg(a, 0, "0")))))
	c["playfanfare"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		if not ctx.immediate and not NovaScript.play_fanfare(_arg(a, 0)):
			push_warning("NovaScript: no existe la fanfarria «%s» (res://audio/me/<nombre>.ogg)" % _arg(a, 0))
		return null
	c["waitfanfare"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		if ctx.immediate:
			return null
		return func() -> bool: return not NovaScript.fanfare_playing()
	c["fadeinbgm"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var t := NovaScript.paused_music
		NovaScript.paused_music = null
		if t != null and not ctx.immediate and ctx.map != null:
			RpgMusic.play(t, ctx.map.get_tree(), _fade_seconds(NovaScript.value(_arg(a, 0, "0"))))
		return null

	# --- Pantalla: fadescreen MODO[, VELOCIDAD] (FADE_TO_BLACK, FADE_FROM_BLACK, FADE_TO_WHITE,
	# FADE_FROM_WHITE). Espera a que acabe el fundido; la pantalla se queda como la deja.
	c["fadescreen"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		return _fade_screen(ctx, NovaScript.value(_arg(a, 0)), 0)
	c["fadescreenspeed"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		return _fade_screen(ctx, NovaScript.value(_arg(a, 0)), NovaScript.value(_arg(a, 1, "0")))

	# --- Viajes: warp MAPA[, WARP | X, Y | WARP, X, Y]. warp suena y funde; warpsilent funde sin
	# sonido; warpteleport es como warp. El script acaba al irse. Ver _warp.
	c["warp"] = func(ctx: PksScriptContext, a: Array) -> Variant: return _warp(ctx, a, false)
	c["warpsilent"] = func(ctx: PksScriptContext, a: Array) -> Variant: return _warp(ctx, a, true)
	c["warpteleport"] = c["warp"]
	# setrespawn: el sitio al que vuelve el jugador al perder. Sin argumentos, donde está ahora (en el
	# script de la enfermera: la casilla delante de ella, y ella es la que habla al volver); o
	# setrespawn(MAPA, X, Y[, DIRECCIÓN[, ENFERMERA]]) con el local_id de la enfermera (0 = casa).
	c["setrespawn"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var pd := PlayerData.current
		if a.is_empty():
			if ctx.map != null and ctx.map.player != null:
				pd.respawn_scene = ctx.map.scene_file_path
				pd.respawn_coords = ctx.map.player.current_coords
				pd.respawn_facing = ctx.map.player.facing_direction
				pd.respawn_nurse = ctx.object.local_id if ctx.object != null and ctx.object != ctx.map.player else 0
			return null
		var scene := NovaScript.map_scene_path(_arg(a, 0))
		if scene.is_empty():
			push_error("setrespawn: no existe el mapa «%s»" % _arg(a, 0))
			return null
		pd.respawn_scene = scene
		pd.respawn_coords = Vector2i(NovaScript.value(_arg(a, 1, "0")), NovaScript.value(_arg(a, 2, "0")))
		pd.respawn_facing = NovaScript.value(_arg(a, 3, "DIR_SOUTH")) if a.size() > 3 else RpgConst.DIR_SOUTH
		pd.respawn_nurse = NovaScript.value(_arg(a, 4, "0")) if a.size() > 4 else 0
		return null
	# dofieldeffect(FLDEFF_POKECENTER_HEAL) + waitfieldeffect(FLDEFF_POKECENTER_HEAL): la máquina del
	# Centro Pokémon con una Poké Ball por Pokémon del equipo y la fanfarria de curar
	# (RpgFieldEffects.pokecenter_heal; EventPokeCenHeal de B2W2). Otros efectos no hacen nada.
	c["dofieldeffect"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		if _arg(a, 0) == "FLDEFF_POKECENTER_HEAL" and not ctx.immediate and ctx.map != null and ctx.map.field_effects != null:
			var count := PlayerData.current.party.size() if PlayerData.current != null else 0
			ctx.data["fldeff_" + _arg(a, 0)] = ctx.map.field_effects.pokecenter_heal(count)
		return null
	c["waitfieldeffect"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var w: Variant = ctx.data.get("fldeff_" + _arg(a, 0))
		ctx.data.erase("fldeff_" + _arg(a, 0))
		return w if w is Callable else null

	# --- Equipo: checkpartymove MOVIMIENTO. VAR_RESULT = puesto del primer Pokémon que lo sabe
	# (0..5) o 6 si ninguno; VAR_0x8004 = ese puesto y STR_VAR_1 = su especie.
	c["checkpartymove"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		var move := NovaScript.move_id(_arg(a, 0))
		var party := PlayerData.current.party
		NovaScript.set_var("VAR_RESULT", PlayerData.MAX_PARTY)
		for i in party.size():
			if not party[i].is_egg() and party[i].knows_move(move):
				NovaScript.set_var("VAR_RESULT", i)
				NovaScript.set_var("VAR_0x8004", i)
				NovaScript.set_string_var("STR_VAR_1", _species_name(party[i].species))
				break
		return null

	# --- Objetos del mapa. addobject hace salir uno que no salió por su event_flag (FLAG_HIDE_*);
	# showobjectat / hideobjectat lo muestran o lo ocultan sin quitarlo (sigue ocupando su casilla).
	# El MAPA es opcional: si es otro mapa, no hacen nada.
	c["addobject"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		if ctx.map != null and _same_map(ctx, _arg(a, 1)):
			var id := NovaScript.value(_arg(a, 0))
			if NovaScript.find_object(ctx.map, id) == null:
				ctx.map.spawn_hidden_object(id)
		return null
	c["showobjectat"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		return _set_invisible(ctx, a, false)
	c["hideobjectat"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		return _set_invisible(ctx, a, true)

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

	# --- Estaciones (RpgSeason). getseason VAR: la estación del mundo (Scrcmd_GameState_RTCGetSeason
	# de B2W2: 0 primavera .. 3 invierno). setseason SEASON_X la fuerza y la pone ya (sin cartel);
	# resetseason vuelve a la del reloj. seasonbanner enseña el cartel de la estación actual y espera
	# (Scrcmd_Fade_CallSeasonBanner).
	c["getseason"] = func(_ctx: PksScriptContext, a: Array) -> Variant:
		NovaScript.set_var(_arg(a, 0, "VAR_RESULT"), RpgSeason.current())
		return null
	c["setseason"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		RpgSeason.force(NovaScript.value(_arg(a, 0)))
		if ctx.map != null:
			ctx.map.refresh_season(false)
		else:
			RpgSeason.set_current(RpgSeason.target())
		return null
	c["resetseason"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		RpgSeason.force(-1)
		if ctx.map != null:
			ctx.map.refresh_season(false)
		return null
	c["seasonbanner"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		if ctx.map == null or ctx.immediate:
			return null
		var s := RpgSeason.current()
		var b := ctx.map.show_season_banner(s, s)
		return func() -> bool: return b.done or not is_instance_valid(b)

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
			PlayerData.current.heal_party()   # también recarga el Teraorbe
		return null
	# Recarga el Teraorbe sin curar (cristales de Teracristal, un NPC…). En modo normal se gasta al
	# teracristalizar (FLAG_TERAORBE_SIN_CARGA).
	NovaScript.specials["RecargarTeraorbe"] = func(_ctx: PksScriptContext) -> Variant:
		MecanicasCombate.recargar_teraorbe()
		return null
	# El PC (las cajas: la pantalla «pc» que registra el mapa, StorageScreen en la plantilla). Espera a
	# que se cierre.
	NovaScript.specials["ShowPokemonStorageSystemPC"] = func(ctx: PksScriptContext) -> Variant:
		return _open_screen(ctx, "pc", [])
	# Medallas conseguidas (PlayerData.badges): la enfermera cambia su frase tras perder.
	NovaScript.specials["GetBadgeCount"] = func(_ctx: PksScriptContext) -> Variant:
		return PlayerData.current.badges.size() if PlayerData.current != null else 0
	NovaScript.specials["GetBattleOutcome"] = func(_ctx: PksScriptContext) -> Variant:
		return NovaScript.battle_outcome
	NovaScript.specials["GetPlayerFacingDirection"] = func(ctx: PksScriptContext) -> Variant:
		return ctx.map.player.facing_direction if ctx.map != null and ctx.map.player != null else 0
	# La cámara de pokeemerald es un objeto: SpawnCameraObject la suelta del jugador (y luego se mueve
	# con applymovement(OBJ_EVENT_ID_CAMERA, ...)); RemoveCameraObject la vuelve a enganchar.
	NovaScript.specials["SpawnCameraObject"] = func(ctx: PksScriptContext) -> Variant:
		if ctx.map != null and not ctx.immediate:
			ctx.map.event_cam().unbind()
		return null
	NovaScript.specials["RemoveCameraObject"] = func(ctx: PksScriptContext) -> Variant:
		if ctx.map != null:
			ctx.map.event_cam().bind()
		return null


## Constantes de las cinemáticas (NovaScript.register_constant).
const CUTSCENE_CONSTANTS := {
	"CAMERA_LINEAR": RpgEventCamera.EASE_LINEAR, "CAMERA_SMOOTH": RpgEventCamera.EASE_SMOOTH,
	"CAMERA_EASE_IN": RpgEventCamera.EASE_IN, "CAMERA_EASE_OUT": RpgEventCamera.EASE_OUT,
	"EMOTE_EXCLAMATION": RpgFieldEffects.EMOTION_EXCLAMATION, "EMOTE_QUESTION": RpgFieldEffects.EMOTION_QUESTION,
	"EMOTE_NOTE": RpgFieldEffects.EMOTION_NOTE, "EMOTE_ELLIPSIS": RpgFieldEffects.EMOTION_ELLIPSIS,
	"EMOTE_HEART": RpgFieldEffects.EMOTION_HEART,
	"SPEED_NORMAL": 0, "SPEED_SLOW": 1, "SPEED_FAST": 2, "SPEED_FASTER": 3,
	"AXIS_X_FIRST": 0, "AXIS_Y_FIRST": 1,
}
## Prefijo del movimiento de andar por velocidad (SPEED_*) y fotogramas por casilla (a 60 por segundo).
const WALK_PREFIX := ["walk_", "walk_slow_", "walk_fast_", "walk_faster_"]
const DIR_NAMES := {RpgConst.DIR_SOUTH: "down", RpgConst.DIR_NORTH: "up", RpgConst.DIR_WEST: "left", RpgConst.DIR_EAST: "right"}
## Fotogramas por casilla de los movimientos que mueven la cámara de pokeemerald (applymovement con
## OBJ_EVENT_ID_CAMERA): el prefijo del movimiento -> fotogramas.
const CAMERA_STEP_FRAMES := {"walk_slow_": 32, "walk_fast_": 8, "walk_faster_": 4, "slide_": 2, "player_run_": 8, "walk_": 16}


## Los comandos de las cinemáticas de B2W2: cámara de evento (scrcmd_camera.c), globos de emoción
## (ACMD_MARK_WAIT_*), andar hasta una casilla o hasta el jugador (ActorWalkRoute), mirarse
## (ActorSetEyeToEye) y ocultar/mostrar.
static func _register_cutscene_commands(c: Dictionary) -> void:
	for k in CUTSCENE_CONSTANTS:
		NovaScript.register_constant(k, CUTSCENE_CONSTANTS[k])
	# camerafree: la cámara deja de seguir al jugador y se queda donde está (EvCameraInit + Unbind).
	c["camerafree"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		if ctx.map != null and not ctx.immediate:
			ctx.map.event_cam().unbind()
		return null
	# cameramoveto OBJETO, FOTOGRAMAS[, SUAVIZADO]: va a enfocar a un objeto (o al jugador) en ese
	# tiempo (EvCameraMoveTo). No espera: camerawait.
	c["cameramoveto"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var o := _object(ctx, _arg(a, 0))
		if o != null:
			_camera_move(ctx, RpgEventCamera.object_point(o), a, 1)
		return null
	# cameramovetoxy X, Y, FOTOGRAMAS[, SUAVIZADO]: al centro de una casilla.
	c["cameramovetoxy"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var t := Vector2(NovaScript.value(_arg(a, 0)), NovaScript.value(_arg(a, 1)))
		_camera_move(ctx, (t + Vector2(0.5, 0.5)) * RpgMap.TILE + (ctx.map.global_position if ctx.map != null else Vector2.ZERO), a, 2)
		return null
	# cameramoveby DX, DY, FOTOGRAMAS[, SUAVIZADO]: tantas casillas desde donde está.
	c["cameramoveby"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		if ctx.map != null:
			var d := Vector2(NovaScript.value(_arg(a, 0)), NovaScript.value(_arg(a, 1))) * RpgMap.TILE
			_camera_move(ctx, ctx.map.event_cam().point() + d, a, 2)
		return null
	# camerawait: espera a que la cámara llegue (EvCameraWait).
	c["camerawait"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		return _wait_camera(ctx)
	# camerareturn FOTOGRAMAS[, SUAVIZADO]: vuelve al jugador y se engancha al llegar
	# (EvCameraMoveToDefault + EvCameraRebind + EvCameraEnd). No espera: camerawait.
	c["camerareturn"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		if ctx.map != null and not ctx.immediate:
			ctx.map.event_cam().return_to_player(NovaScript.value(_arg(a, 0, "0")), NovaScript.value(_arg(a, 1, "0")))
		return null
	# camerabind: se engancha ya al jugador, de golpe (EvCameraRebind).
	c["camerabind"] = func(ctx: PksScriptContext, _a: Array) -> Variant:
		if ctx.map != null:
			ctx.map.event_cam().bind()
		return null
	# camerashake AMPLITUD_X, AMPLITUD_Y, FOTOGRAMAS: tiembla (píxeles) y espera (EvCameraShake).
	c["camerashake"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		if ctx.map == null or ctx.immediate:
			return null
		var cam := ctx.map.event_cam()
		cam.shake(Vector2(NovaScript.value(_arg(a, 0)), NovaScript.value(_arg(a, 1))), NovaScript.value(_arg(a, 2, "30")))
		return func() -> bool: return not cam.is_shaking()
	# emote OBJETO, EMOTE_X[, ESPERAR]: un globo de emoción sobre su cabeza, con su sonido; espera a
	# que se vaya (con FALSE, no). Es el ACMD_MARK_WAIT_* de B2W2 (ActorCmdExec con Move 75...).
	c["emote"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var o := _object(ctx, _arg(a, 0))
		if o == null or ctx.map == null or ctx.map.field_effects == null or ctx.immediate:
			return null
		var e := ctx.map.field_effects.start_emotion_bubble(o, NovaScript.value(_arg(a, 1, "0")))
		if a.size() > 2 and NovaScript.value(_arg(a, 2)) == 0:
			return null
		return func() -> bool: return not e.alive
	# walkto OBJETO, X, Y[, EJE[, VELOCIDAD]]: anda hasta la casilla (X, Y), primero en horizontal
	# (AXIS_X_FIRST) o en vertical (AXIS_Y_FIRST), como ActorWalkRoute. No espera: waitmovement.
	c["walkto"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var o := _object(ctx, _arg(a, 0))
		if o != null:
			var to := Vector2i(NovaScript.value(_arg(a, 1)), NovaScript.value(_arg(a, 2)))
			ctx.start_movement(o, walk_route(o.current_coords, to, NovaScript.value(_arg(a, 3, "0")), NovaScript.value(_arg(a, 4, "0"))))
		return null
	# approachplayer OBJETO[, VELOCIDAD]: anda hasta la casilla de al lado del jugador y le mira (lo
	# que hace el entrenador que te ve). No espera: waitmovement.
	c["approachplayer"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var o := _object(ctx, _arg(a, 0))
		if o != null and ctx.map != null and ctx.map.player != null and o != ctx.map.player:
			ctx.start_movement(o, approach_route(o.current_coords, ctx.map.player.current_coords, NovaScript.value(_arg(a, 1, "0"))))
		return null
	# faceobject A, B: A se gira hacia B (también el jugador).
	c["faceobject"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var o := _object(ctx, _arg(a, 0))
		var t := _object(ctx, _arg(a, 1))
		if o != null and t != null and o != t:
			_turn(ctx, o, ObjectEvent.get_direction_to_face(o.current_coords.x, o.current_coords.y, t.current_coords.x, t.current_coords.y))
		return null
	# faceeachother A, B: los dos se miran (ActorSetEyeToEye, con dos objetos cualesquiera).
	c["faceeachother"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var o := _object(ctx, _arg(a, 0))
		var t := _object(ctx, _arg(a, 1))
		if o != null and t != null and o != t:
			var d := ObjectEvent.get_direction_to_face(o.current_coords.x, o.current_coords.y, t.current_coords.x, t.current_coords.y)
			_turn(ctx, o, d)
			_turn(ctx, t, ObjectEvent.get_opposite_direction(d))
		return null
	# hideobject / showobject OBJETO: lo oculta o lo enseña sin quitarlo (por nombre o local_id).
	c["hideobject"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var o := _object(ctx, _arg(a, 0))
		if o != null:
			o.invisible = true
			o.sync_visual()
		return null
	c["showobject"] = func(ctx: PksScriptContext, a: Array) -> Variant:
		var o := _object(ctx, _arg(a, 0))
		if o != null:
			o.invisible = false
			o.sync_visual()
		return null


## Movimientos de andar de `from` a `to`: primero un eje y luego el otro (ActorWalkRoute, sin rodeos).
static func walk_route(from: Vector2i, to: Vector2i, axis: int, speed: int) -> Array:
	var prefix: String = WALK_PREFIX[clampi(speed, 0, WALK_PREFIX.size() - 1)]
	var d := to - from
	var hx := [prefix + ("right" if d.x > 0 else "left"), absi(d.x)]
	var vy := [prefix + ("down" if d.y > 0 else "up"), absi(d.y)]
	var out: Array = []
	for p in ([hx, vy] if axis == 0 else [vy, hx]):
		for i in int(p[1]):
			out.append(p[0])
	return out


## Movimientos para llegar junto a `target` (la casilla de al lado por la que se llega antes) y
## mirarle: por el eje más corto primero, para acabar de frente.
static func approach_route(from: Vector2i, target: Vector2i, speed: int) -> Array:
	var d := from - target
	var side := Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))
	if side == Vector2i.ZERO:
		side = Vector2i(0, 1)
	var dest := target + side
	# El eje mayor al final: así el último paso va hacia el objetivo.
	var axis := 1 if side.x != 0 else 0
	var out := walk_route(from, dest, axis, speed)
	out.append("face_player")
	return out


static func _turn(ctx: PksScriptContext, o: ObjectEvent, d: int) -> void:
	if o == ctx.map.player:
		ctx.map.player.object_event_turn(d)
	else:
		o.clear_held_movement_if_active()
		o.set_held_movement(ObjectEvent.get_face_direction_movement_action(d))


## ¿El OBJETO de un comando es la cámara (OBJ_EVENT_ID_CAMERA / LOCALID_CAMERA, 127)?
static func _is_camera(id: String) -> bool:
	var v: Variant = NovaScript.constant(id)
	if v == null and (id.is_valid_int() or id.begins_with("0x")):
		v = NovaScript.raw_value(id)
	return v != null and int(v) == int(NovaScript.constant("OBJ_EVENT_ID_CAMERA", 127))


static func _camera_move(ctx: PksScriptContext, target: Vector2, a: Array, frames_arg: int) -> void:
	if ctx.map == null or ctx.immediate:
		return
	ctx.map.event_cam().move_to(target, NovaScript.value(_arg(a, frames_arg, "0")), NovaScript.value(_arg(a, frames_arg + 1, "0")))


static func _wait_camera(ctx: PksScriptContext) -> Variant:
	if ctx.map == null or ctx.immediate or ctx.map.event_camera == null:
		return null
	var cam := ctx.map.event_camera
	return func() -> bool: return not cam.is_moving()


## applymovement(OBJ_EVENT_ID_CAMERA, ...): los pasos de la cámara de pokeemerald (walk_*, delay_*).
static func _camera_steps(ctx: PksScriptContext, steps: Array) -> void:
	if ctx.map == null or ctx.immediate:
		return
	var cam := ctx.map.event_cam()
	for s in steps:
		var n := String(s)
		if n.begins_with("delay_"):
			cam.queue_step(Vector2.ZERO, int(n.trim_prefix("delay_")))
			continue
		for prefix in CAMERA_STEP_FRAMES:
			if n.begins_with(prefix):
				var dir := n.trim_prefix(prefix)
				for d in DIR_NAMES:
					if DIR_NAMES[d] == dir:
						cam.queue_step(Vector2(ObjectEvent.dir_vector(d)) * RpgMap.TILE, CAMERA_STEP_FRAMES[prefix])
				break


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


## Muestra el texto en la caja del mapa: el estilo de `msgstyle` o el del tipo (los carteles, el de
## cartel; el resto, el diálogo de B2W2 con la cola hacia el objeto del script si no es el jugador).
static func _show(ctx: PksScriptContext, text: String, hold: bool, tipo := MSGBOX_DEFAULT) -> void:
	if ctx.map != null and ctx.map.message_box != null and not ctx.immediate:
		ctx.map.player_controls_locked = true
		var estilo := String(ctx.data.get("estilo_msg", ""))
		var quien: Variant = null
		if estilo.is_empty() and tipo == MSGBOX_SIGN:
			estilo = "cartel_0"
		elif tipo != MSGBOX_SIGN and ctx.object != null and ctx.object != ctx.map.player:
			quien = ctx.object
		ctx.map.message_box.show_message(NovaScript.format_text(text), hold, estilo, quien)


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
			_show(ctx, text, false, MSGBOX_SIGN)
			return func() -> bool:
				if ctx.map.message_box.is_open():
					return false
				ctx.release_all()
				return true
		MSGBOX_YESNO:
			_show(ctx, text, true)
			return _then(func() -> bool: return ctx.map.message_box.is_printed(),
				_choose(ctx, PackedStringArray(["Sí", "No"]), 0, true, 0, true))
		MSGBOX_DEFAULT:
			# Std_MsgboxDefault: message, waitmessage, waitbuttonpress. La caja se queda abierta
			# (con el texto escrito) hasta release, closemessage, el final del script o el
			# siguiente mensaje, como en pokeemerald.
			_show(ctx, text, true)
			return _hold_until_press(ctx)
		_:
			_show(ctx, text, false)
			return _wait_closed(ctx)


## La música del argumento `i` (o null, con aviso).
static func _track(a: Array, i: int) -> RpgMusicTrack:
	var t := NovaScript.music_track(_arg(a, i))
	if t == null:
		push_warning("NovaScript: no existe la música «%s»" % _arg(a, i))
	return t


## Segundos de un fundido de música con la velocidad de pokeemerald (0 = la de siempre; más = más rápido).
static func _fade_seconds(speed: int) -> float:
	return 1.0 / maxf(1.0, float(speed))


## Espera a que acabe un fundido (Tween, o null si no hay).
static func _wait_tween(tw: Tween) -> Variant:
	if tw == null or not tw.is_valid():
		return null
	return func() -> bool: return not tw.is_valid() or not tw.is_running()


## fadescreen: 0 FADE_FROM_BLACK, 1 FADE_TO_BLACK, 2 FADE_FROM_WHITE, 3 FADE_TO_WHITE.
static func _fade_screen(ctx: PksScriptContext, mode: int, speed: int) -> Variant:
	if ctx.immediate or ctx.map == null:
		return null
	var seconds := 0.3 / maxf(1.0, float(speed))
	var white := mode >= 2
	var to_color := mode == 1 or mode == 3
	return _wait_tween(RpgMapTravel.fade_to(Color.WHITE if white else Color.BLACK, 1.0 if to_color else 0.0, seconds))


## warp / warpsilent: a otra escena de mapa (MAP_X), al warp de ese nombre, a unas casillas (x, y) o
## al centro. Los números solos no valen como warp (los warps de Nova tienen nombre): usa x, y.
static func _warp(ctx: PksScriptContext, a: Array, silent: bool) -> Variant:
	var scene := NovaScript.map_scene_path(_arg(a, 0))
	if scene.is_empty():
		push_error("warp: no existe el mapa «%s» (res://scenes/maps/<nombre>.tscn o NovaScript.maps)" % _arg(a, 0))
		return null
	if ctx.immediate or ctx.map == null or ctx.map.player == null:
		return null
	var warp_id := &""
	var coords := Vector2i(-1, -1)
	match a.size():
		1:
			pass
		2:
			var w := PksProgram.unquote(_arg(a, 1))
			if w.is_valid_int() or NovaScript.is_var_name(w):
				push_warning("warp: «%s» no es un warp con nombre; usa warp(MAPA, X, Y) o el nombre del warp" % w)
			else:
				warp_id = StringName(w)
		3:
			coords = Vector2i(NovaScript.value(_arg(a, 1)), NovaScript.value(_arg(a, 2)))
		_:
			var w2 := PksProgram.unquote(_arg(a, 1))
			if not w2.is_valid_int():
				warp_id = StringName(w2)
			coords = Vector2i(NovaScript.value(_arg(a, 2)), NovaScript.value(_arg(a, 3)))
	RpgMapTravel.start_script_warp(ctx.map, scene, warp_id, coords, silent)
	return func() -> bool: return false   # el mapa se va: el script no sigue


## ¿El MAPA opcional de un comando es el de ahora? (sin MAPA o desconocido, sí).
static func _same_map(ctx: PksScriptContext, arg: String) -> bool:
	if arg.is_empty():
		return true
	var path := NovaScript.map_scene_path(arg)
	return path.is_empty() or path == ctx.map.scene_file_path


static func _set_invisible(ctx: PksScriptContext, a: Array, hide: bool) -> Variant:
	if ctx.map == null or not _same_map(ctx, _arg(a, 1)):
		return null
	var o := NovaScript.find_object(ctx.map, NovaScript.value(_arg(a, 0)))
	if o != null:
		o.invisible = hide
		o.sync_visual()
	return null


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


## waitmessage + waitbuttonpress: espera a que la última página esté escrita y a que se pulse A o B
## después. Si la caja se cierra por otro lado, sigue.
static func _hold_until_press(ctx: PksScriptContext) -> Callable:
	var printed_at := [-1]
	return func() -> bool:
		var box := ctx.map.message_box
		if box == null or not box.is_open():
			return true
		if printed_at[0] < 0:
			if box.is_printed():
				printed_at[0] = ctx.map.frame_count
			return false
		return ctx.map.frame_count > printed_at[0] and (ctx.map.new_keys & (RpgInput.A | RpgInput.B)) != 0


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
	elif NovaScript.is_var_name(id):
		key = NovaScript.get_var(id)   # applymovement(VAR_LAST_TALKED, ...) como en pokeemerald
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


static func _trainer_data_or_fail(ctx: PksScriptContext, trainer: String) -> TrainerData:
	var td := NovaScript.trainer_data(trainer)
	if td == null:
		ctx.fail("no hay datos del entrenador %s (res://data/trainers/%s.tres)" % [trainer, trainer.trim_prefix("TRAINER_").to_lower()])
	return td


## Lo que el combate necesita de un entrenador (map_test._start_trainer_battle); su sprite y sus
## músicas, las suyas o las de su clase (TrainerData.class_id).
static func _trainer_info(ctx: PksScriptContext, trainer: String, td: TrainerData, defeat: String) -> Dictionary:
	return {"trainer": trainer, "name": td.display_name(), "team": td.team, "prize": td.prize(),
		"lose_text": NovaScript.format_text(_text(ctx, defeat)) if not defeat.is_empty() else td.lose_text,
		"format": td.battle_format, "data": td, "sprite": td.battle_sprite(),
		"battle_music": td.battle_track(), "win_music": td.victory_track()}


static func _trainer_battle(ctx: PksScriptContext, trainer: String, intro: String, defeat: String, cont: String) -> Variant:
	if NovaScript.trainer_defeated(trainer):
		return null
	var td := _trainer_data_or_fail(ctx, trainer)
	if td == null:
		return null
	var info := _trainer_info(ctx, trainer, td, defeat)
	info.merge({"kind": "trainer", "continue": cont})
	return _intros_then_battle(ctx, info, [[td, intro]] if not intro.is_empty() else [])


## trainerbattle_two_trainers A, INICIO_A, DERROTA_A, B, INICIO_B, DERROTA_B[, SCRIPT_DESPUÉS]: un
## combate doble contra dos entrenadores a la vez (el multi de B2W2: BtlvScu_StepTwoTrainersAppear).
## Habla cada uno, cada uno saca a su primer Pokémon y, al ganar, quedan vencidos los dos. El premio
## es la suma. Si los dos ya estaban vencidos, sigue.
static func _two_trainers_battle(ctx: PksScriptContext, a: Array) -> Variant:
	var t1 := _arg(a, 0)
	var t2 := _arg(a, 3)
	if NovaScript.trainer_defeated(t1) and NovaScript.trainer_defeated(t2):
		return null
	var td1 := _trainer_data_or_fail(ctx, t1)
	var td2 := _trainer_data_or_fail(ctx, t2)
	if td1 == null or td2 == null:
		return null
	var info := _trainer_info(ctx, t1, td1, _arg(a, 2))
	var second := _trainer_info(ctx, t2, td2, _arg(a, 5))
	info.merge({"kind": "trainer", "continue": _arg(a, 6), "trainer2": t2, "second": second,
		"team": interleave_teams(td1.team, td2.team), "prize": td1.prize() + td2.prize()})
	if String(info["format"]).is_empty() or not String(info["format"]).contains("doubles"):
		info["format"] = "gen9randomdoublesbattle"
	var intros := []
	for p in [[td1, _arg(a, 1)], [td2, _arg(a, 4)]]:
		if not String(p[1]).is_empty():
			intros.append(p)
	return _intros_then_battle(ctx, info, intros)


## Los dos equipos (formato de Showdown) en uno, alternando: así sale el primero de cada entrenador.
static func interleave_teams(a: String, b: String) -> String:
	var sa := Array(a.strip_edges().split("\n\n", false))
	var sb := Array(b.strip_edges().split("\n\n", false))
	var out := PackedStringArray()
	for i in maxi(sa.size(), sb.size()):
		if i < sa.size():
			out.append(String(sa[i]).strip_edges())
		if i < sb.size():
			out.append(String(sb[i]).strip_edges())
	return "\n\n".join(out)


## Dice el texto de cada entrenador (con su música de «te ha visto»: pokeemerald
## PlayTrainerEncounterMusic, B2W2 SEQ_BGM_EYE_*) y luego empieza el combate.
static func _intros_then_battle(ctx: PksScriptContext, info: Dictionary, intros: Array) -> Variant:
	if intros.is_empty():
		return ctx.start_battle(info, NovaScript.OUTCOME_WON)
	var say := func(i: int) -> void:
		var td: TrainerData = intros[i][0]
		var music := td.encounter_track()
		var now := RpgMusic.current()
		if music != null and (now == null or now.stream != music.stream):
			RpgMusic.play(music, ctx.map.get_tree(), 0.0)
		_show(ctx, _text(ctx, intros[i][1]), false)
	say.call(0)
	var step := [0]
	return func() -> bool:
		if ctx.map.message_box.is_open():
			return false
		step[0] += 1
		if step[0] < intros.size():
			say.call(step[0])
			return false
		var r: Variant = ctx.start_battle(info, NovaScript.OUTCOME_WON)
		if r is StringName and r == PksScriptContext.STOP:
			ctx.done = true
		return true
