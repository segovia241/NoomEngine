class_name ShopScreen
extends CanvasLayer
## Tienda (scrcmd_shop.c de B2W2, simplificada): COMPRAR / VENDER / SALIR, la lista de objetos con
## su precio, la cantidad con ↑/↓ (←/→ de 10 en 10), el dinero a la vista y la descripción del
## objeto. Los scripts la abren con `pokemart(Lista)`; desde código:
##
##   var shop := ShopScreen.open_overlay(self, [&"potion", &"poke_ball"])
##   shop.closed.connect(func(): ...)
##
## Compra: se cobra `GameItem.price` por unidad (si la mochila no tiene sitio no se cobra). Venta:
## `GameItem.get_sell_price()` por unidad; los objetos clave y los que valen 0 no se venden.
## A elige, B vuelve. Se borra solo al cerrarse.
##
## Sonidos (audio/sfx/ui): el cursor, aceptar y cancelar de siempre y `shop_buy.ogg` (SEQ_SE_SYS_22
## de B2W2, tools/rpg/build_shop_sounds.py) al pagar o cobrar. Se cambian con `sound_*`.

signal closed
signal bought(item: GameItem, quantity: int)
signal sold(item: GameItem, quantity: int)

enum State { MENU, BUY, SELL, QUANTITY, MESSAGE, CLOSED }

const MENU_ENTRIES := ["COMPRAR", "VENDER", "SALIR"]
## Sonidos (cursor, aceptar, cancelar y pagar).
@export var sound_cursor: AudioStream = preload("res://audio/sfx/ui/select.ogg")
@export var sound_decide: AudioStream = preload("res://audio/sfx/ui/decide.ogg")
@export var sound_cancel: AudioStream = preload("res://audio/sfx/ui/cancel.ogg")
@export var sound_buy: AudioStream = preload("res://audio/sfx/ui/shop_buy.ogg")
const VISIBLE_ROWS := 8

var data: PlayerData
## Objetos a la venta (ids de GameItem).
var stock: Array[StringName] = []
var state := State.MENU
var cursor := 0
var scroll := 0
## Lo que se está viendo en la lista (ids) y la compra o venta en curso.
var rows: Array[StringName] = []
var selling := false
var quantity := 1
var _item: GameItem
var _after_message := State.MENU
var _prev := 0
var _hold := 0

var _menu_panel: PanelContainer
var _menu_label: Label
var _list_panel: PanelContainer
var _list_label: Label
var _money_label: Label
var _info_label: Label
var _qty_panel: PanelContainer
var _qty_label: Label
var _sfx: AudioStreamPlayer


static func open_overlay(host: Node, items: Array, player_data: PlayerData = null) -> ShopScreen:
	var s := ShopScreen.new()
	host.add_child(s)
	s.open(items, player_data if player_data != null else PlayerData.current)
	return s


## Para NovaScript.register_screen("shop", ShopScreen.open_for_script) (pokemart: args = [objetos]).
static func open_for_script(map: Node, args: Array) -> Object:
	return open_overlay(map, args[0])


func _init() -> void:
	layer = 30


func _ready() -> void:
	RpgInput.ensure_actions()
	_sfx = AudioStreamPlayer.new()
	_sfx.bus = &"SFX"
	add_child(_sfx)
	_menu_panel = _panel(Vector2(4, 4), Vector2(78, 0))
	_menu_label = _label(_menu_panel)
	_money_label = _label(_panel(Vector2(4, 70), Vector2(78, 0)))
	_list_panel = _panel(Vector2(90, 4), Vector2(0, 0), true)
	_list_label = _label(_list_panel)
	_qty_panel = _panel(Vector2(4, 120), Vector2(120, 0))
	_qty_label = _label(_qty_panel)
	var info := _panel(Vector2(4, -4), Vector2(0, 0), true, true)
	_info_label = _label(info)
	info.custom_minimum_size = Vector2(0, 44)


func open(items: Array, player_data: PlayerData) -> void:
	data = player_data
	stock.clear()
	for i in items:
		if GameItem.get_item(StringName(i)) != null:
			stock.append(StringName(i))
	_enter_menu()
	_prev = RpgInput.read_held()


func _play(stream: AudioStream) -> void:
	if stream == null or _sfx == null:
		return
	_sfx.stream = stream
	_sfx.play()


func _panel(pos: Vector2, size: Vector2, stretch := false, bottom := false) -> PanelContainer:
	# Caja blanca de la DS del tema del juego (themes/juego.tres, variante PanelMensaje).
	var p := PanelContainer.new()
	GameTheme.apply(p)
	p.theme_type_variation = GameTheme.PANEL_MENSAJE
	if bottom:
		p.anchor_top = 1.0
		p.anchor_right = 1.0
		p.anchor_bottom = 1.0
		p.grow_vertical = Control.GROW_DIRECTION_BEGIN
		p.offset_left = pos.x
		p.offset_bottom = pos.y
		p.offset_right = -4
	else:
		p.offset_left = pos.x
		p.offset_top = pos.y
		if stretch:
			p.anchor_right = 1.0
			p.offset_right = -4
		elif size.x > 0:
			p.custom_minimum_size = Vector2(size.x, 0)
	add_child(p)
	return p


func _label(panel: PanelContainer) -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.theme_type_variation = GameTheme.ETIQUETA_MENSAJE
	panel.add_child(l)
	return l


# ---------------------------------------------------------------------------
# Estados
# ---------------------------------------------------------------------------

func _enter_menu() -> void:
	state = State.MENU
	cursor = 0
	_list_panel.visible = false
	_qty_panel.visible = false
	_info_label.text = "¡Bienvenido! ¿Qué desea?"
	_refresh()


func _enter_list(sell: bool) -> void:
	selling = sell
	rows = _sell_rows() if sell else stock.duplicate()
	if rows.is_empty():
		_say("No tienes nada que yo pueda comprarte." if sell else "No hay nada a la venta.", State.MENU)
		return
	state = State.SELL if sell else State.BUY
	cursor = 0
	scroll = 0
	_qty_panel.visible = false
	_refresh()


## Lo que se puede vender de la mochila (todos los bolsillos, sin objetos clave ni de precio 0).
func _sell_rows() -> Array[StringName]:
	var out: Array[StringName] = []
	for p in range(1, PlayerBag.POCKET_COUNT + 1):
		for s in data.bag.slots(p):
			var it := GameItem.get_item(s["id"])
			if it != null and not it.is_key_item() and it.get_sell_price() > 0 and not out.has(it.id):
				out.append(it.id)
	return out


## Precio de una unidad en la lista actual.
func unit_price(it: GameItem) -> int:
	return it.get_sell_price() if selling else it.price


func _say(text: String, next: State) -> void:
	state = State.MESSAGE
	_after_message = next
	_info_label.text = text
	_refresh()


func _refresh() -> void:
	_money_label.text = "DINERO\n%d $" % data.money
	var m := ""
	for i in MENU_ENTRIES.size():
		m += ("▶ " if i == cursor and state == State.MENU else "   ") + MENU_ENTRIES[i] + "\n"
	_menu_label.text = m.strip_edges()
	_list_panel.visible = state in [State.BUY, State.SELL, State.QUANTITY] or (state == State.MESSAGE and not rows.is_empty() and _after_message != State.MENU)
	if _list_panel.visible:
		var t := ""
		for i in range(scroll, mini(scroll + VISIBLE_ROWS, rows.size())):
			var it := GameItem.get_item(rows[i])
			var mark := "▶ " if i == cursor else "   "
			var qty := ("  x%d" % data.bag.quantity(rows[i])) if selling else ""
			t += "%s%s%s  %d $\n" % [mark, it.name, qty, unit_price(it)]
		_list_label.text = t.strip_edges()
		if state in [State.BUY, State.SELL] and cursor < rows.size():
			_info_label.text = GameItem.get_item(rows[cursor]).description
	_qty_panel.visible = state == State.QUANTITY
	if state == State.QUANTITY:
		_qty_label.text = "%s\nx%d   %d $" % [_item.name, quantity, quantity * unit_price(_item)]


# ---------------------------------------------------------------------------
# Entrada
# ---------------------------------------------------------------------------

func _physics_process(_d: float) -> void:
	if state == State.CLOSED:
		return
	var held := RpgInput.read_held()
	var keys := held & ~_prev
	var dirs := RpgInput.UP | RpgInput.DOWN | RpgInput.LEFT | RpgInput.RIGHT
	if held & dirs and held == _prev:
		_hold += 1
		if _hold > 14 and (_hold - 14) % 4 == 0:
			keys |= held & dirs
	else:
		_hold = 0
	_prev = held
	if keys == 0:
		return
	match state:
		State.MENU:
			_input_menu(keys)
		State.BUY, State.SELL:
			_input_list(keys)
		State.QUANTITY:
			_input_quantity(keys)
		State.MESSAGE:
			if keys & (RpgInput.A | RpgInput.B):
				if _after_message == State.MENU:
					_enter_menu()
				else:
					state = _after_message
					_refresh()


func _input_menu(keys: int) -> void:
	if keys & RpgInput.UP:
		cursor = (cursor - 1 + MENU_ENTRIES.size()) % MENU_ENTRIES.size()
		_play(sound_cursor)
	elif keys & RpgInput.DOWN:
		cursor = (cursor + 1) % MENU_ENTRIES.size()
		_play(sound_cursor)
	elif keys & RpgInput.A:
		_play(sound_decide if cursor < 2 else sound_cancel)
		match cursor:
			0: _enter_list(false)
			1: _enter_list(true)
			_: _close()
		return
	elif keys & RpgInput.B:
		_play(sound_cancel)
		_close()
		return
	_refresh()


func _input_list(keys: int) -> void:
	if keys & RpgInput.UP:
		cursor = (cursor - 1 + rows.size()) % rows.size()
		_play(sound_cursor)
	elif keys & RpgInput.DOWN:
		cursor = (cursor + 1) % rows.size()
		_play(sound_cursor)
	elif keys & RpgInput.A:
		_play(sound_decide)
		_pick(rows[cursor])
		return
	elif keys & RpgInput.B:
		_play(sound_cancel)
		_enter_menu()
		return
	scroll = clampi(scroll, maxi(0, cursor - VISIBLE_ROWS + 1), cursor)
	_refresh()


func _pick(id: StringName) -> void:
	_item = GameItem.get_item(id)
	if not selling and data.money < _item.price:
		_play(sound_cancel)
		_say("No tienes dinero suficiente.", State.BUY)
		return
	quantity = 1
	# Los objetos que solo caben de uno (MT, clave) se compran sin preguntar la cantidad.
	if max_quantity() <= 1:
		_confirm()
		return
	state = State.QUANTITY
	_refresh()


## Lo máximo que se puede comprar (dinero y sitio) o vender (lo que se tiene).
func max_quantity() -> int:
	if selling:
		return data.bag.quantity(_item.id)
	var by_money := data.money / maxi(1, _item.price) if _item.price > 0 else PlayerBag.MAX_PER_SLOT
	return clampi(mini(by_money, PlayerBag.MAX_PER_SLOT - data.bag.quantity(_item.id)), 0, PlayerBag.MAX_PER_SLOT)


func _input_quantity(keys: int) -> void:
	var top := max_quantity()
	if keys & RpgInput.UP:
		quantity = quantity + 1 if quantity < top else 1
		_play(sound_cursor)
	elif keys & RpgInput.DOWN:
		quantity = quantity - 1 if quantity > 1 else top
		_play(sound_cursor)
	elif keys & RpgInput.RIGHT:
		quantity = mini(top, quantity + 10)
		_play(sound_cursor)
	elif keys & RpgInput.LEFT:
		quantity = maxi(1, quantity - 10)
		_play(sound_cursor)
	elif keys & RpgInput.A:
		_play(sound_decide)
		_confirm()
		return
	elif keys & RpgInput.B:
		_play(sound_cancel)
		state = State.SELL if selling else State.BUY
	_refresh()


## Hace la compra o la venta que está en `_item` y `quantity`.
func _confirm() -> void:
	var back := State.SELL if selling else State.BUY
	if selling:
		if not data.bag.remove(_item.id, quantity):
			_say("No tienes tantos.", back)
			return
		data.add_money(quantity * _item.get_sell_price())
		_play(sound_buy)
		sold.emit(_item, quantity)
		_say("Te doy %d $ por %s. ¡Gracias!" % [quantity * _item.get_sell_price(), _label_for(_item, quantity)], back)
		# Si ya no queda ninguno, se quita de la lista.
		rows = _sell_rows()
		if rows.is_empty():
			_after_message = State.MENU
		cursor = clampi(cursor, 0, maxi(0, rows.size() - 1))
		scroll = clampi(scroll, 0, cursor)
		return
	var cost := quantity * _item.price
	if data.money < cost:
		_play(sound_cancel)
		_say("No tienes dinero suficiente.", back)
	elif not data.bag.can_add(_item.id, quantity):
		_play(sound_cancel)
		_say("No te queda sitio en la mochila.", back)
	else:
		data.bag.add(_item.id, quantity)
		data.add_money(-cost)
		_play(sound_buy)
		bought.emit(_item, quantity)
		_say("¡Aquí tienes %s! ¡Gracias!" % _label_for(_item, quantity), back)


func _label_for(it: GameItem, qty: int) -> String:
	return "%d %s" % [qty, it.display_name(qty)] if qty > 1 else it.name


func _close() -> void:
	state = State.CLOSED
	# El sonido de aceptar o cancelar sigue sonando aunque la pantalla se borre.
	if _sfx != null and _sfx.playing:
		_sfx.reparent(get_tree().root)
		_sfx.finished.connect(_sfx.queue_free)
	closed.emit()
	queue_free()
