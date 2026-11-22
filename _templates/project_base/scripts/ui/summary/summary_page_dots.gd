@tool
class_name SummaryPageDots
extends Control
## Las páginas de la ficha como cuadritos 1:1 en fila (el orden de las páginas; la actual, rellena en
## cian, las demás solo con el borde) y, si `con_texto`, «PAGE 1 / 5» y las teclas L / R a los lados. Escena: scenes/ui/summary/summary_page_dots.tscn.

@export var paginas := 5:
	set(v): paginas = maxi(v, 1); _actualizar()
@export var actual := 0:
	set(v): actual = v; _actualizar()
@export var con_texto := false:
	set(v): con_texto = v; _actualizar()
@export var formato := "PAGE %d / %d"
@export var color_punto := Color("5d6b82")
@export var color_actual := SummaryStyle.AZUL
@export var separacion := 12.0:
	set(v): separacion = v; queue_redraw()
## Lado de cada cuadrito.
@export var lado := 7.0:
	set(v): lado = v; queue_redraw()

var _texto: Label
var _l: Label
var _r: Label


func _ready() -> void:
	_texto = SummaryStyle.etiqueta("", SummaryStyle.TEXTO_CLARO, SummaryStyle.TEXTO_CLARO_SOMBRA)
	_l = SummaryStyle.etiqueta("L", SummaryStyle.TEXTO, SummaryStyle.TEXTO_SOMBRA)
	_r = SummaryStyle.etiqueta("R", SummaryStyle.TEXTO, SummaryStyle.TEXTO_SOMBRA)
	for l in [_texto, _l, _r]:
		add_child(l, false, Node.INTERNAL_MODE_FRONT)
	resized.connect(_actualizar)
	_actualizar()


func _actualizar() -> void:
	if _texto == null:
		return
	for l in [_texto, _l, _r]:
		l.visible = con_texto
	_texto.text = formato % [actual + 1, paginas]
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.size = Vector2(size.x, 16)
	_texto.position = Vector2(0, 0)
	_l.position = Vector2(6, size.y - 18)
	_r.position = Vector2(size.x - 14, size.y - 18)
	queue_redraw()


func _draw() -> void:
	var y := size.y - 10.0 if con_texto else size.y / 2.0
	if con_texto:
		draw_colored_polygon(PackedVector2Array([Vector2(24, 0), Vector2(size.x - 24, 0), Vector2(size.x - 30, 16),
			Vector2(30, 16)]), SummaryStyle.OSCURO_2)
		for x in [0.0, size.x - 20.0]:
			draw_rect(Rect2(x + 2, size.y - 20, 16, 18), SummaryStyle.BLANCO)
			draw_rect(Rect2(x + 2, size.y - 20, 16, 18), SummaryStyle.OSCURO_2, false, 1.0)
	var ancho := separacion * (paginas - 1)
	for i in paginas:
		var c := Vector2(size.x / 2.0 - ancho / 2.0 + i * separacion, y)
		var r := Rect2((c - Vector2(lado, lado) / 2.0).round(), Vector2(lado, lado))
		if i == actual:
			draw_rect(r, color_actual)
			draw_rect(r.grow(1.0), color_actual.lightened(0.4), false, 1.0)
		else:
			draw_rect(r.grow(-0.5), color_punto, false, 1.0)
