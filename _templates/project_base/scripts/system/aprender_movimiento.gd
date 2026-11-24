class_name AprenderMovimiento
extends RefCounted
## Aprender un movimiento como Black 2 / White 2 (BattleClient_LearnMoveSeq de ov167/btl_client.c, y lo
## mismo fuera del combate con las MT, los caramelos y la evolución). Con hueco: «¡X aprendió Y!». Con
## cuatro:
##   «X quiere aprender Y.» / «Pero X ya conoce cuatro movimientos.» / «¿Quieres que olvide uno para
##   aprender Y?» (Sí / No)
##   Sí: la ficha en modo olvidar (SummaryScreen con la opción "olvidar", PSTATUS_MODE_FORGET_MOVE):
##       eligiendo uno: «1, 2 y... ... ...», el ¡Puf! (SEQ_SE_KON), «¡Puf! X olvidó Z.», «Y...» y
##       «¡X aprendió Y!»; sin elegir ninguno vuelve a preguntar.
##   No: «¿Dejar de aprender Y?» (Sí: «X no aprendió Y.»; No: vuelve a preguntar).
## Los textos son los de move_learning.txt de pokebw2 (MoveLearning_Text_*), en español; se cambian en
## `textos`.
##
## Cada pantalla pone cómo se ven los mensajes con un diccionario `ui`:
##   "decir": func(texto) (corrutina: vuelve cuando se ha leído),
##   "preguntar": func(texto) -> bool (corrutina: Sí / No),
##   "aprendido": func(texto) opcional (el mensaje de aprendido con su fanfarria; si no, "decir"),
##   "elegir": func(pokemon, movimiento) -> int opcional (si no, la ficha en modo olvidar),
##   "olvidar_mo": bool opcional (dejar olvidar los de MO).
## Uso:
##   var ok: bool = await AprenderMovimiento.aprender(self, pokemon, "surf", ui)

static var textos := {
	"aprendio": "¡%s aprendió %s!",
	"quiere": "%s quiere aprender %s.",
	"ya_cuatro": "Pero %s ya conoce cuatro movimientos.",
	"sustituir": "¿Quieres que olvide uno para aprender %s?",
	"contar": "1, 2 y... ... ...",
	"olvido": "¡Puf! %s olvidó %s.",
	"y": "Y...",
	"dejar": "¿Dejar de aprender %s?",
	"no_aprendio": "%s no aprendió %s.",
}
static var sonido_puf_ruta := "res://audio/sfx/ui/olvidar_puf.ogg"


## Una espera de un callback (para pantallas que avisan con un Callable en vez de con una señal).
class Espera:
	extends RefCounted
	signal listo(valor: Variant)
	var hecho := false
	var valor: Variant = null

	func terminar(v: Variant = null) -> void:
		if hecho:
			return
		hecho = true
		valor = v
		listo.emit(v)


## Llama a `f(terminar)` y espera a que se llame `terminar(valor)`; devuelve el valor. Corrutina.
static func esperar(f: Callable) -> Variant:
	var e := Espera.new()
	f.call(e.terminar)
	if e.hecho:
		return e.valor
	return await e.listo


## La secuencia entera para `pk` y el movimiento `mv`. Devuelve true si lo ha aprendido. Corrutina.
static func aprender(host: Node, pk: PartyPokemon, mv: String, ui: Dictionary) -> bool:
	mv = BattleUtils.to_id(mv)
	if pk == null or mv.is_empty() or pk.knows_move(mv):
		return false
	var nombre := pk.display_name()
	var nombre_mv := ItemEffects.move_name(mv)
	if pk.moves.size() < 4:
		pk.learn_move(mv)
		await _aprendido(ui, nombre, nombre_mv)
		return true
	while true:
		await _decir(ui, textos["quiere"] % [nombre, nombre_mv])
		await _decir(ui, textos["ya_cuatro"] % nombre)
		if await _preguntar(ui, textos["sustituir"] % nombre_mv):
			var i := await _elegir(host, pk, mv, ui)
			if i >= 0 and i < pk.moves.size():
				var viejo := ItemEffects.move_name(pk.moves[i])
				pk.learn_move(mv, i)
				await _decir(ui, textos["contar"])
				sonar(host, load(sonido_puf_ruta) if ResourceLoader.exists(sonido_puf_ruta) else null)
				await _decir(ui, textos["olvido"] % [nombre, viejo])
				await _decir(ui, textos["y"])
				await _aprendido(ui, nombre, nombre_mv)
				return true
			continue   # LEARN_SEQ_SELECT_FORGET sin elegir: vuelve a LEARN_SEQ_ASK_FORGET
		if await _preguntar(ui, textos["dejar"] % nombre_mv, true):
			await _decir(ui, textos["no_aprendio"] % [nombre, nombre_mv])
			return false
	return false


## Los movimientos de `ids` uno tras otro (los de una subida de nivel). Devuelve los aprendidos.
static func aprender_varios(host: Node, pk: PartyPokemon, ids: Array, ui: Dictionary) -> PackedStringArray:
	var hechos := PackedStringArray()
	for mv in ids:
		if await aprender(host, pk, String(mv), ui):
			hechos.append(BattleUtils.to_id(String(mv)))
	return hechos


## La ficha en modo olvidar: el índice del movimiento elegido, o -1. Corrutina.
static func elegir_con_ficha(host: Node, pk: PartyPokemon, mv: String, con_mo := false) -> int:
	var ficha := SummaryScreen.open_overlay(host, [pk], 0, {"olvidar": mv, "olvidar_mo": con_mo,
		"capa": capa_encima(host, 31)})
	var i := int(await ficha.olvido_elegido)
	# Como B2W2 (PSTA_SEQ_EXIT): se sigue cuando la ficha se ha ido, y sin la A que la cerró pulsada
	# (si no, se saltaría el mensaje siguiente).
	if is_instance_valid(ficha):
		await ficha.closed
	for n in 60:
		if RpgInput.read_held() & (RpgInput.A | RpgInput.B) == 0:
			break
		await host.get_tree().process_frame
	return i


## Sí / No con la caja de elección de los scripts (PksChoiceBox), leyendo los botones; B es «No».
## Para pantallas sin pregunta propia (la evolución). Corrutina.
static func si_no(host: Node) -> bool:
	var caja := PksChoiceBox.new(PackedStringArray(["Sí", "No"]), 0, true, 1)
	caja.layer = capa_encima(host, 11)
	host.add_child(caja)
	var previas := RpgInput.read_held()
	while is_instance_valid(caja):
		await host.get_tree().process_frame
		var held := RpgInput.read_held()
		var nuevas := held & ~previas
		previas = held
		if caja.update(nuevas):
			break
	var r := caja.result == 0
	caja.queue_free()
	return r


## El tutor de los scripts (comando teachmove; NovaScript.register_screen("teachmove", ...)): args =
## [pokemon, movimiento]. Usa la caja de mensajes del mapa y el Sí / No de los scripts; pone VAR_RESULT
## (1 si lo aprendió) y emite `closed` al acabar.
static func open_for_script(map: Node, args: Array) -> Node:
	var sesion := SesionScript.new()
	map.add_child(sesion)
	_tutor(map, sesion, args[0], String(args[1]))
	return sesion


class SesionScript:
	extends Node
	signal closed


static func _tutor(map: Node, sesion: Node, pk: PartyPokemon, mv: String) -> void:
	var ui := ui_caja_mapa(map, map.get("message_box"))
	var ok := await aprender(map, pk, mv, ui)
	NovaScript.set_var("VAR_RESULT", 1 if ok else 0)
	sesion.closed.emit()
	sesion.queue_free()


## Los mensajes con la caja de mensajes del mapa (RpgMessageBox: map.message_box) y el Sí / No de los
## scripts, para las pantallas que abren los scripts (el tutor, el inicial).
static func ui_caja_mapa(map: Node, caja: Variant) -> Dictionary:
	return {
		"decir": func(t: String) -> void:
			if caja == null:
				return
			caja.show_message(t, false)
			while is_instance_valid(caja) and caja.is_open():
				await map.get_tree().process_frame,
		# Sin caja, null: AprenderMovimiento toma la respuesta por defecto (no sustituir, desistir).
		"preguntar": func(t: String) -> Variant:
			if caja == null:
				return null
			caja.show_message(t, true)
			while is_instance_valid(caja) and caja.is_open() and not caja.is_printed():
				await map.get_tree().process_frame
			var si := await si_no(map)
			if is_instance_valid(caja):
				caja.close()
			return si,
	}


## La capa para algo que va encima de `host` (la de su CanvasLayer más uno, o `minima`).
static func capa_encima(host: Node, minima: int) -> int:
	var n := host
	while n != null:
		if n is CanvasLayer:
			return maxi(minima, (n as CanvasLayer).layer + 1)
		n = n.get_parent()
	return minima


static func sonar(host: Node, s: AudioStream) -> void:
	if s == null or host == null or not host.is_inside_tree():
		return
	var p := AudioStreamPlayer.new()
	p.bus = &"SFX"
	p.stream = s
	host.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


static func _decir(ui: Dictionary, t: String) -> void:
	var f: Variant = ui.get("decir")
	if f is Callable and (f as Callable).is_valid():
		await (f as Callable).call(t)


static func _aprendido(ui: Dictionary, nombre: String, nombre_mv: String) -> void:
	var t: String = textos["aprendio"] % [nombre, nombre_mv]
	var f: Variant = ui.get("aprendido")
	if f is Callable and (f as Callable).is_valid():
		await (f as Callable).call(t)
	else:
		await _decir(ui, t)


## Sin "preguntar", `defecto` (no sustituir y sí desistir: la secuencia acaba).
static func _preguntar(ui: Dictionary, t: String, defecto := false) -> bool:
	var f: Variant = ui.get("preguntar")
	if f is Callable and (f as Callable).is_valid():
		var r: Variant = await (f as Callable).call(t)
		return bool(r) if r is bool or r is int else defecto
	return defecto


static func _elegir(host: Node, pk: PartyPokemon, mv: String, ui: Dictionary) -> int:
	var f: Variant = ui.get("elegir")
	if f is Callable and (f as Callable).is_valid():
		return int(await (f as Callable).call(pk, mv))
	return await elegir_con_ficha(host, pk, mv, bool(ui.get("olvidar_mo", false)))
