@tool
class_name SummaryHexagon
extends Control
## El gráfico hexagonal de las estadísticas (o de los EV, o de los cinco atributos de concurso: el
## número de lados es el de `valores`): un polígono relleno sobre los anillos de la escala, con el nombre
## y el valor de cada vértice. El de la naturaleza que sube en `color_sube` y el que baja en
## `color_baja`. Escena: scenes/ui/summary/summary_hexagon.tscn.

## Nombres de los vértices (empezando arriba, en el sentido de las agujas del reloj).
@export var nombres: PackedStringArray = ["PS", "Ataque", "Defensa", "Def. Esp.", "At. Esp.", "Velocidad"]:
	set(v): nombres = v; _rehacer()
## Valores de cada vértice (los números que se ven).
@export var valores: PackedFloat32Array = [156, 90, 120, 120, 113, 178]:
	set(v): valores = v; _rehacer()
## Textos de los valores ("" = el número); p. ej. «156 / 156».
@export var textos: PackedStringArray = []:
	set(v): textos = v; _rehacer()
## El valor que llena el gráfico (0 = el mayor de los valores).
@export var maximo := 0.0:
	set(v): maximo = v; queue_redraw()
@export var radio := 58.0:
	set(v): radio = v; _rehacer()
## Ancho de cada etiqueta (nombre y valor; con los IVs, también la valoración del Juez).
@export var ancho_etiquetas := 110.0:
	set(v): ancho_etiquetas = v; _rehacer()
## Distancia de las etiquetas (nombre y valor) a los vértices.
@export var separacion_etiquetas := 22.0:
	set(v): separacion_etiquetas = v; _rehacer()
@export var anillos := 4:
	set(v): anillos = v; queue_redraw()
@export var color_relleno := Color(0.37, 0.8, 0.98, 0.85)
@export var color_borde := Color("2a95d8")
@export var color_fondo := SummaryStyle.OSCURO_2
@export var color_anillos := Color("536079")
## Índices de los vértices que la naturaleza sube y baja (-1 = ninguno).
@export var sube := -1:
	set(v): sube = v; _rehacer()
@export var baja := -1:
	set(v): baja = v; _rehacer()
@export var color_sube := SummaryStyle.ROJO
@export var color_baja := Color("3a7ff0")

var _etiquetas: Array[Label] = []


func _ready() -> void:
	resized.connect(_rehacer)
	_rehacer()


func centro() -> Vector2:
	return size / 2.0 + Vector2(0, 4)


func vertice(i: int, r: float) -> Vector2:
	var n := maxi(valores.size(), 3)
	var a := -PI / 2.0 + TAU * i / n
	return centro() + Vector2(cos(a), sin(a)) * r


func _rehacer() -> void:
	if not is_inside_tree():
		return
	for l in _etiquetas:
		l.queue_free()
	_etiquetas.clear()
	for i in valores.size():
		var color := SummaryStyle.TEXTO
		if i == sube:
			color = color_sube
		elif i == baja:
			color = color_baja
		var texto := (nombres[i] if i < nombres.size() else "") + "\n" + \
			(textos[i] if i < textos.size() and not textos[i].is_empty() else str(int(valores[i])))
		var l := SummaryStyle.etiqueta(texto, color)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.size = Vector2(ancho_etiquetas, 32)
		var p := vertice(i, radio + separacion_etiquetas)
		l.position = (p - l.size / 2.0).round()
		add_child(l, false, Node.INTERNAL_MODE_FRONT)
		_etiquetas.append(l)
	queue_redraw()


func _draw() -> void:
	var n := valores.size()
	if n < 3:
		return
	var fondo := PackedVector2Array()
	for i in n:
		fondo.append(vertice(i, radio + 4))
	draw_colored_polygon(fondo, color_fondo)
	for k in range(1, anillos + 1):
		var anillo := PackedVector2Array()
		for i in n + 1:
			anillo.append(vertice(i % n, radio * k / anillos))
		draw_polyline(anillo, color_anillos, 1.0)
	for i in n:
		draw_line(centro(), vertice(i, radio), color_anillos, 1.0)
	var tope := maximo
	if tope <= 0.0:
		for v in valores:
			tope = maxf(tope, v)
	if tope <= 0.0:
		return
	var poligono := PackedVector2Array()
	for i in n:
		poligono.append(vertice(i, radio * clampf(valores[i] / tope, 0.04, 1.0)))
	draw_colored_polygon(poligono, color_relleno)
	poligono.append(poligono[0])
	draw_polyline(poligono, color_borde, 1.0)
