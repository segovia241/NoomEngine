@tool
class_name SummaryBar
extends Control
## Una barra de la ficha: la de los PS (verde, amarilla por debajo de la mitad, roja por debajo de un
## quinto, como AppMenuCommon / PokeListPlate_DrawHpBar), la de la experiencia (azul) o una de
## segmentos (el nivel Dinamax: 10). Escena: scenes/ui/summary/summary_bar.tscn.

enum Modo { PS, EXPERIENCIA, SEGMENTOS }

@export var modo := Modo.PS:
	set(v): modo = v; queue_redraw()
## 0..1
@export_range(0.0, 1.0) var valor := 1.0:
	set(v): valor = clampf(v, 0.0, 1.0); queue_redraw()
## Con SEGMENTOS: cuántos hay y cuántos llenos.
@export var segmentos := 10:
	set(v): segmentos = maxi(v, 1); queue_redraw()
@export var llenos := 0:
	set(v): llenos = v; queue_redraw()
@export var color_fondo := SummaryStyle.OSCURO_2
@export var color_vacio := Color("8a95a8")
@export var color_experiencia := SummaryStyle.AZUL
@export var colores_ps := [Color("48d058"), Color("f8c030"), Color("f85838")]


func color_relleno() -> Color:
	match modo:
		Modo.EXPERIENCIA, Modo.SEGMENTOS:
			return color_experiencia
	if valor > 0.5:
		return colores_ps[0]
	return colores_ps[1] if valor > 0.2 else colores_ps[2]


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var inclinacion := size.y * 0.5
	if modo == Modo.SEGMENTOS:
		var paso := (size.x - inclinacion) / segmentos
		for i in segmentos:
			var x := i * paso
			var c := color_relleno() if i < llenos else color_vacio
			draw_colored_polygon(PackedVector2Array([Vector2(x + inclinacion, 0), Vector2(x + paso - 1 + inclinacion, 0),
				Vector2(x + paso - 1, size.y), Vector2(x, size.y)]), c)
		return
	var forma := PackedVector2Array([Vector2(inclinacion, 0), Vector2(size.x, 0), Vector2(size.x - inclinacion, size.y),
		Vector2(0, size.y)])
	draw_colored_polygon(forma, color_fondo)
	var w := (size.x - inclinacion - 2) * valor
	if w > 0.0:
		var y0 := 2.0
		var y1 := size.y - 2.0
		var c := color_relleno()
		# El borde izquierdo sigue la diagonal de la barra: x = inclinación · (1 - y / alto).
		var a := inclinacion * (1.0 - y0 / size.y) + 1.0
		var b := inclinacion * (1.0 - y1 / size.y) + 1.0
		draw_colored_polygon(PackedVector2Array([Vector2(a, y0), Vector2(a + w, y0), Vector2(b + w, y1), Vector2(b, y1)]), c)
		draw_line(Vector2(a, y0 + 0.5), Vector2(a + w, y0 + 0.5), c.lightened(0.35), 1.0)
	if r.size.x <= 0.0:
		return
