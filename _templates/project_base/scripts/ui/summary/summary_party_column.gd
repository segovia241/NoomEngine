@tool
class_name SummaryPartyColumn
extends Control
## La columna del equipo en el lateral de la ficha: `huecos` casillas en vertical, cada una con el
## icono de la especie (StorageSlot.icon_frames). La del Pokémon que se ve va en cian y su icono se
## mueve; las vacías se ven apagadas; los debilitados, oscurecidos. Con el ratón, un clic en una casilla
## con Pokémon (que no sea un Huevo) emite `elegido(indice)`. Escena:
## scenes/ui/summary/summary_party_column.tscn.

signal elegido(indice: int)

## Los Pokémon de la columna (el equipo o una caja) y el que se ve.
var lista: Array = []

@export var huecos := 6:
	set(v): huecos = maxi(v, 1); _rehacer()
@export var actual := 0:
	set(v): actual = v; _colocar()
@export var separacion := 4.0:
	set(v): separacion = v; _rehacer()
@export var inclinacion := 6.0:
	set(v): inclinacion = v; queue_redraw()
## Cuadros por segundo del icono del que se ve.
@export var velocidad_icono := 4.0
@export var color_fondo := SummaryStyle.OSCURO_2
@export var color_borde := SummaryStyle.OSCURO_3
@export var color_actual := SummaryStyle.AZUL
@export var color_encima := SummaryStyle.AZUL_OSCURO
## El borde de las casillas sin Pokémon.
@export var color_vacia := Color(SummaryStyle.LINEA, 0.3)
@export var color_debilitado := Color(0.45, 0.45, 0.5)

var _iconos: Array[TextureRect] = []
var _cuadros: Array = []
var _encima := -1
var _t := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(_colocar)
	mouse_exited.connect(func() -> void:
		_encima = -1
		queue_redraw())
	_rehacer()


## Pone los Pokémon y el que se ve.
func mostrar(pokemon: Array, indice: int) -> void:
	lista = pokemon
	_cuadros.clear()
	for i in huecos:
		var p: PartyPokemon = lista[i] if i < lista.size() else null
		var cuadros: Array = []
		if p != null:
			for tex in StorageSlot.icon_frames(p):
				cuadros.append(_recortar(tex, rect_de(i).size))
		_cuadros.append(cuadros)
	actual = indice
	_rehacer()


## Los iconos (64 × 64, con aire alrededor) van a 1:1: lo que no cabe en la casilla se recorta por
## igual a los lados y por arriba (la parte de abajo, donde apoya el Pokémon, se queda).
func _recortar(tex: Texture2D, tam: Vector2) -> Texture2D:
	var at := tex as AtlasTexture
	var region := at.region if at != null else Rect2(Vector2.ZERO, tex.get_size())
	var w := minf(region.size.x, floorf(tam.x))
	var h := minf(region.size.y, floorf(tam.y))
	if w >= region.size.x and h >= region.size.y:
		return tex
	var r := AtlasTexture.new()
	r.atlas = at.atlas if at != null else tex
	r.region = Rect2(region.position + Vector2(floorf((region.size.x - w) / 2.0), region.size.y - h), Vector2(w, h))
	return r


func rect_de(i: int) -> Rect2:
	var h := (size.y - separacion * (huecos - 1)) / huecos
	return Rect2(0, i * (h + separacion), size.x, h)


## La casilla bajo un punto (local), o -1.
func hueco_en(punto: Vector2) -> int:
	for i in huecos:
		if rect_de(i).has_point(punto):
			return i
	return -1


func se_puede_elegir(i: int) -> bool:
	if i < 0 or i >= lista.size():
		return false
	var p: PartyPokemon = lista[i]
	return p != null and not p.is_egg()


func _rehacer() -> void:
	if not is_inside_tree():
		return
	for t in _iconos:
		t.queue_free()
	_iconos.clear()
	for i in huecos:
		var t := TextureRect.new()
		t.name = "Icono%d" % i
		t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		add_child(t, false, Node.INTERNAL_MODE_FRONT)
		_iconos.append(t)
	_colocar()


func _colocar() -> void:
	for i in _iconos.size():
		var t := _iconos[i]
		var r := rect_de(i)
		var cuadros: Array = _cuadros[i] if i < _cuadros.size() else []
		t.texture = cuadros[0] if not cuadros.is_empty() else null
		t.position = r.position
		t.size = r.size
		var p: PartyPokemon = lista[i] if i < lista.size() else null
		t.modulate = color_debilitado if p != null and not p.is_egg() and p.hp == 0 else Color.WHITE
	queue_redraw()


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or actual < 0 or actual >= _iconos.size() or actual >= _cuadros.size():
		return
	var cuadros: Array = _cuadros[actual]
	if cuadros.size() > 1:
		_t += delta
		_iconos[actual].texture = cuadros[int(_t * velocidad_icono) % cuadros.size()]


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var n := hueco_en(event.position)
		n = n if se_puede_elegir(n) else -1
		if n != _encima:
			_encima = n
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if n >= 0 else Control.CURSOR_ARROW
			queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var i := hueco_en(event.position)
		if se_puede_elegir(i):
			accept_event()
			elegido.emit(i)


func _draw() -> void:
	for i in huecos:
		var r := rect_de(i)
		var k := inclinacion
		var forma := PackedVector2Array([r.position + Vector2(k, 0), Vector2(r.end.x, r.position.y),
			Vector2(r.end.x - k, r.end.y), Vector2(r.position.x, r.end.y)])
		var hay := i < lista.size() and lista[i] != null
		var c := color_fondo
		if i == actual and hay:
			c = color_actual
		elif i == _encima:
			c = color_encima
		elif not hay:
			c = Color(color_fondo, 0.6)
		draw_colored_polygon(forma, c)
		var cerrado := forma.duplicate()
		cerrado.append(forma[0])
		if i == actual and hay:
			draw_line(forma[0] + Vector2(0, 1), forma[1] + Vector2(0, 1), color_actual.lightened(0.45), 1.0)
		else:
			draw_polyline(cerrado, color_borde if hay else color_vacia, 1.0)
