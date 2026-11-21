class_name SaveScreen
extends CanvasLayer
## GUARDAR del menú del mapa (event_save.c de B2W2, simplificado): un resumen de la partida
## (nombre, medallas, Pokédex y tiempo), «¿Quieres guardar la partida?» con Sí / No y, al
## aceptar, GameState.save_game (que apunta también dónde está el jugador para Continuar).
##
##   var s := SaveScreen.open_overlay(self)   # self = el RpgMap
##   s.closed.connect(func(saved: bool): ...)
##
## A elige y B cancela (= No). Se borra solo al cerrarse.

signal closed(saved: bool)

enum State { ASK, SAVED, FAILED, CLOSED }

var map: RpgMap
var state := State.ASK
## 0 = Sí, 1 = No.
var cursor := 0
var _prev := 0
var _summary: Label
var _message: Label
var _choices: Array[Label] = []
var _choice_panel: PanelContainer


## Abre la pantalla de guardar encima de `host` (el mapa, para apuntar el sitio del jugador).
static func open_overlay(host: Node, for_map: RpgMap = null, player_data: PlayerData = null) -> SaveScreen:
	var s := SaveScreen.new()
	s.map = for_map if for_map != null else host as RpgMap
	host.add_child(s)
	s.open(player_data if player_data != null else PlayerData.current)
	return s


func _init() -> void:
	layer = 30


func _ready() -> void:
	RpgInput.ensure_actions()
	_summary = _make_panel(Vector2(4, 4), Vector2.ZERO, false)
	_message = _make_panel(Vector2(4, -4), Vector2(-8, 0), true)
	_choice_panel = _themed_panel()
	_choice_panel.anchor_left = 1.0
	_choice_panel.anchor_right = 1.0
	_choice_panel.anchor_top = 1.0
	_choice_panel.anchor_bottom = 1.0
	_choice_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_choice_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_choice_panel.offset_right = -4
	_choice_panel.offset_bottom = -56
	add_child(_choice_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 1)
	_choice_panel.add_child(box)
	for i in 2:
		var l := Label.new()
		l.theme_type_variation = GameTheme.ETIQUETA_MENSAJE
		box.add_child(l)
		_choices.append(l)


func open(pd: PlayerData) -> void:
	state = State.ASK
	cursor = 0
	_prev = RpgInput.read_held()   # el A que lo abrió no cuenta
	_summary.text = summary_text(pd)
	_message.text = "¿Quieres guardar la partida?"
	_choice_panel.visible = true
	_refresh()


## El resumen que se ve: nombre, medallas, Pokédex y tiempo (testeable sin la pantalla).
static func summary_text(pd: PlayerData) -> String:
	return "JUGADOR  %s\nMEDALLAS  %d\nPOKéDEX  %d\nTIEMPO  %s" % [
		pd.player_name, pd.badges.size(), pd.pokedex.caught.size(), pd.play_time_text()]


## Un panel con la caja blanca de la DS del tema del juego (themes/juego.tres, variante PanelMensaje).
func _themed_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	GameTheme.apply(panel)
	panel.theme_type_variation = GameTheme.PANEL_MENSAJE
	return panel


## Un panel con un Label: arriba a la izquierda (el resumen) o abajo, ancho completo (el mensaje).
func _make_panel(pos: Vector2, extra: Vector2, bottom: bool) -> Label:
	var panel := _themed_panel()
	if bottom:
		panel.anchor_top = 1.0
		panel.anchor_right = 1.0
		panel.anchor_bottom = 1.0
		panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
		panel.offset_left = pos.x
		panel.offset_bottom = pos.y
		panel.offset_right = extra.x
		panel.custom_minimum_size = Vector2(0, 44)
	else:
		panel.offset_left = pos.x
		panel.offset_top = pos.y
	add_child(panel)
	var l := Label.new()
	# Solo el mensaje (ancho completo) parte líneas: el resumen no tiene ancho fijo y, partiendo,
	# se quedaba en una columna de una letra.
	if bottom:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.theme_type_variation = GameTheme.ETIQUETA_MENSAJE
	panel.add_child(l)
	return l


func _refresh() -> void:
	for i in _choices.size():
		_choices[i].text = ("▶ " if i == cursor else "   ") + ("Sí" if i == 0 else "No")


func _physics_process(_d: float) -> void:
	if state == State.CLOSED:
		return
	var held := RpgInput.read_held()
	var keys := held & ~_prev
	_prev = held
	if keys == 0:
		return
	match state:
		State.ASK:
			if keys & (RpgInput.UP | RpgInput.DOWN):
				cursor = 1 - cursor
				_refresh()
			elif keys & RpgInput.A:
				_choose(cursor == 0)
			elif keys & RpgInput.B:
				_choose(false)
		State.SAVED, State.FAILED:
			if keys & (RpgInput.A | RpgInput.B):
				_close(state == State.SAVED)


## Guarda (o no) y pasa al mensaje final.
func _choose(save: bool) -> void:
	if not save:
		_close(false)
		return
	_choice_panel.visible = false
	if GameState.save_game(map) == OK:
		state = State.SAVED
		_message.text = "¡%s ha guardado la partida!" % PlayerData.current.player_name
	else:
		state = State.FAILED
		_message.text = "No se ha podido guardar la partida."


func _close(saved: bool) -> void:
	state = State.CLOSED
	closed.emit(saved)
	queue_free()
