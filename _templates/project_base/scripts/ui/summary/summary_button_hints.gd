@tool
class_name SummaryButtonHints
extends Control
## Las ayudas de los botones de abajo («Ⓐ Confirmar  Ⓧ Detalles  Ⓨ Cambiar vista  Ⓑ Volver»): un círculo
## blanco con la letra y el texto, alineados a la derecha. `pistas` es una lista de [botón, texto]; la
## pone cada página (SummaryPage.botones). Escena: scenes/ui/summary/summary_button_hints.tscn.

@export var pistas: Array = [["A", "Confirmar"], ["X", "Detalles"], ["Y", "Cambiar vista"], ["B", "Volver"]]:
	set(v): pistas = v; _rehacer()
@export var separacion := 14.0
@export var color_circulo := SummaryStyle.BLANCO
@export var color_letra := SummaryStyle.OSCURO
@export var color_texto := SummaryStyle.TEXTO_CLARO

var _etiquetas: Array[Label] = []
## Dónde va cada botón: un círculo (una letra) o una píldora (SELECT, START...): Rect2.
var _circulos: Array[Rect2] = []


func _ready() -> void:
	resized.connect(_rehacer)
	_rehacer()


func _rehacer() -> void:
	if not is_inside_tree():
		return
	for l in _etiquetas:
		l.queue_free()
	_etiquetas.clear()
	_circulos.clear()
	var x := size.x
	var y := (size.y - 16) / 2.0
	for i in range(pistas.size() - 1, -1, -1):
		var p: Array = pistas[i]
		var t := SummaryStyle.etiqueta(String(p[1]), color_texto, SummaryStyle.TEXTO_CLARO_SOMBRA)
		var w := SummaryStyle.fuente().get_string_size(t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, SummaryStyle.TAM_FUENTE).x
		x -= w
		t.position = Vector2(x, y)
		add_child(t, false, Node.INTERNAL_MODE_FRONT)
		_etiquetas.append(t)
		var boton := String(p[0])
		var ancho := 16.0
		if boton.length() > 1:
			ancho = SummaryStyle.fuente().get_string_size(boton, HORIZONTAL_ALIGNMENT_LEFT, -1, SummaryStyle.TAM_FUENTE).x + 16
		x -= ancho + 6
		var letra := SummaryStyle.etiqueta(boton, color_letra, Color(0, 0, 0, 0))
		letra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		letra.size = Vector2(ancho, 16)
		letra.position = Vector2(x, y)
		add_child(letra, false, Node.INTERNAL_MODE_FRONT)
		_etiquetas.append(letra)
		_circulos.append(Rect2(x - 1, size.y / 2.0 - 9, ancho + 2, 18))
		x -= separacion
	queue_redraw()


func _draw() -> void:
	for r in _circulos:
		if r.size.x <= 20.0:
			draw_circle(r.get_center(), 9.0, color_circulo)
		else:
			draw_circle(Vector2(r.position.x + 9, r.get_center().y), 9.0, color_circulo)
			draw_circle(Vector2(r.end.x - 9, r.get_center().y), 9.0, color_circulo)
			draw_rect(Rect2(r.position.x + 9, r.position.y, r.size.x - 18, r.size.y), color_circulo)
