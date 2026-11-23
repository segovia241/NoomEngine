@tool
class_name SummaryMarkings
extends Control
## Las seis marcas de la caja (círculo, triángulo, cuadrado, corazón, estrella, rombo) con los iconos de
## B2W2 (graphics/ui/resumen/marcas, app_menu_common 144): encendidas u apagadas según `marcas` (bits
## 0-5, PartyPokemon.markings). Con `editando` se mueve un cursor y A cambia la marca. Escena:
## scenes/ui/summary/summary_markings.tscn.

signal cambiadas(marcas: int)

const NOMBRES := ["circulo", "triangulo", "cuadrado", "corazon", "estrella", "rombo"]

@export var marcas := 0:
	set(v): marcas = v; _actualizar()
@export var separacion := 12.0:
	set(v): separacion = v; _actualizar()
## Una debajo de otra (en columna) en vez de en fila.
@export var vertical := false:
	set(v): vertical = v; _actualizar()
@export var escala := 1.0:
	set(v): escala = v; _actualizar()
@export var color_cursor := SummaryStyle.AZUL

var editando := false:
	set(v): editando = v; queue_redraw()
var cursor := 0:
	set(v): cursor = wrapi(v, 0, NOMBRES.size()); queue_redraw()
var _iconos: Array[TextureRect] = []


func _ready() -> void:
	for i in NOMBRES.size():
		var t := TextureRect.new()
		t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		t.stretch_mode = TextureRect.STRETCH_SCALE
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(t, false, Node.INTERNAL_MODE_FRONT)
		_iconos.append(t)
	_actualizar()


func encendida(i: int) -> bool:
	return (marcas >> i) & 1 == 1


func cambiar(i: int) -> void:
	marcas ^= 1 << i
	cambiadas.emit(marcas)


func _actualizar() -> void:
	for i in _iconos.size():
		var t := SummaryStyle.textura("marcas/%s_%s.png" % [NOMBRES[i], "on" if encendida(i) else "off"])
		_iconos[i].texture = t
		if t != null:
			_iconos[i].size = t.get_size() * escala
		if vertical:
			_iconos[i].position = Vector2((size.x - _iconos[i].size.x) / 2.0, i * separacion).round()
		else:
			_iconos[i].position = Vector2(i * separacion, (size.y - _iconos[i].size.y) / 2.0).round()
	queue_redraw()


## Lee los botones mientras se edita: izquierda / derecha (o arriba / abajo, en columna) mueven, A
## cambia, B termina. Devuelve si sigue editando.
func entrada(nuevas: int) -> bool:
	if nuevas & (RpgInput.LEFT | RpgInput.UP):
		cursor -= 1
	elif nuevas & (RpgInput.RIGHT | RpgInput.DOWN):
		cursor += 1
	elif nuevas & RpgInput.A:
		cambiar(cursor)
	elif nuevas & RpgInput.B:
		editando = false
	return editando


func _draw() -> void:
	if editando and cursor < _iconos.size():
		var r := Rect2(_iconos[cursor].position, _iconos[cursor].size).grow(3)
		draw_rect(r, color_cursor, false, 2.0)
