@tool
class_name SummaryTabs
extends Control
## Una fila (o columna) de pestañas de la ficha: las páginas del lateral (INFO, STATS…) o las pestañas de
## dentro de una página (STATS / IVs / EVs, POWERS / RIBBONS / CONTESTS, BATTLE / CONTEST). La activa va
## en cian. Cada pestaña puede llevar un icono (`iconos`, texturas; si falta, un símbolo dibujado).
## Escena: scenes/ui/summary/summary_tabs.tscn.

signal cambiada(indice: int)

@export var textos: PackedStringArray = ["STATS", "IVs", "EVs"]:
	set(v): textos = v; _rehacer()
@export var iconos: Array[Texture2D] = []:
	set(v): iconos = v; _rehacer()
@export var vertical := false:
	set(v): vertical = v; _rehacer()
@export var actual := 0:
	set(v):
		var antes := actual
		actual = clampi(v, 0, maxi(textos.size() - 1, 0))
		_rehacer()
		if antes != actual and is_inside_tree():
			cambiada.emit(actual)
## Separación entre pestañas y su inclinación.
@export var separacion := 3.0:
	set(v): separacion = v; _rehacer()
@export var inclinacion := 8.0:
	set(v): inclinacion = v; queue_redraw()
@export var color_fondo := SummaryStyle.OSCURO_2
@export var color_activa := SummaryStyle.AZUL
@export var color_texto := Color("d8e2ee")
@export var color_texto_activa := SummaryStyle.TEXTO_CLARO
## Las pestañas que no se pueden elegir (se ven apagadas).
@export var apagadas: PackedInt32Array = []:
	set(v): apagadas = v; _rehacer()

var _etiquetas: Array[Label] = []
var _iconos: Array[TextureRect] = []


func _ready() -> void:
	resized.connect(_rehacer)
	_rehacer()


func siguiente(paso := 1) -> void:
	if textos.is_empty():
		return
	var n := actual
	for i in textos.size():
		n = wrapi(n + paso, 0, textos.size())
		if not n in apagadas:
			break
	actual = n


func rect_de(i: int) -> Rect2:
	var n := maxi(textos.size(), 1)
	if vertical:
		var h := (size.y - separacion * (n - 1)) / n
		return Rect2(0, i * (h + separacion), size.x, h)
	var w := (size.x - separacion * (n - 1)) / n
	return Rect2(i * (w + separacion), 0, w, size.y)


func _rehacer() -> void:
	if not is_inside_tree():
		return
	for l in _etiquetas:
		l.queue_free()
	for t in _iconos:
		t.queue_free()
	_etiquetas.clear()
	_iconos.clear()
	for i in textos.size():
		var r := rect_de(i)
		var activa := i == actual
		var c := color_texto_activa if activa else color_texto
		if i in apagadas:
			c = c.darkened(0.5)
		var l := SummaryStyle.etiqueta(textos[i], c, SummaryStyle.TEXTO_CLARO_SOMBRA)
		var con_icono := i < iconos.size() and iconos[i] != null
		if vertical:
			l.position = r.position + Vector2(40, (r.size.y - 16) / 2.0)
		else:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.size = Vector2(r.size.x - (18 if con_icono else 0), 16)
			l.position = r.position + Vector2(18 if con_icono else 0, (r.size.y - 16) / 2.0)
		add_child(l, false, Node.INTERNAL_MODE_FRONT)
		_etiquetas.append(l)
		if con_icono:
			var t := TextureRect.new()
			t.texture = iconos[i]
			t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			t.mouse_filter = Control.MOUSE_FILTER_IGNORE
			t.position = r.position + Vector2(12 if vertical else 8, (r.size.y - iconos[i].get_height()) / 2.0)
			add_child(t, false, Node.INTERNAL_MODE_FRONT)
			_iconos.append(t)
	queue_redraw()


func _draw() -> void:
	for i in textos.size():
		var r := rect_de(i)
		var k := inclinacion
		var forma := PackedVector2Array([r.position + Vector2(k, 0), Vector2(r.end.x, r.position.y),
			Vector2(r.end.x - k, r.end.y), Vector2(r.position.x, r.end.y)])
		if vertical:
			forma = PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), Vector2(r.end.x - k, r.end.y),
				Vector2(r.position.x, r.end.y)])
		draw_colored_polygon(forma, color_activa if i == actual else color_fondo)
		if i == actual:
			# Brillo de la activa: una franja clara arriba.
			draw_line(forma[0] + Vector2(0, 1), forma[1] + Vector2(0, 1), color_activa.lightened(0.45), 1.0)
		elif not vertical:
			continue
		if vertical and i != actual:
			draw_line(Vector2(r.position.x, r.end.y - 0.5), Vector2(r.end.x - k, r.end.y - 0.5), SummaryStyle.OSCURO_3, 1.0)
