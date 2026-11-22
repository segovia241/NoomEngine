@tool
class_name SummaryPanel
extends Control
## Un panel de la ficha: un rectángulo con las esquinas cortadas en diagonal (como los de la ficha de
## B2W2, p_status 065-078.nscr), con borde, sombra y, si `titulo` no está vacío, una cabecera oscura con
## el título. Escena: scenes/ui/summary/summary_panel.tscn. Todo son exports.

@export var fondo := SummaryStyle.BLANCO:
	set(v): fondo = v; queue_redraw()
@export var borde := SummaryStyle.LINEA:
	set(v): borde = v; queue_redraw()
@export var grosor_borde := 1.0:
	set(v): grosor_borde = v; queue_redraw()
## Corte de cada esquina en píxeles: x arriba a la izquierda, y arriba a la derecha, z abajo a la
## derecha, w abajo a la izquierda.
@export var cortes := Vector4(0, 10, 0, 10):
	set(v): cortes = v; queue_redraw()
## Sombra (desplazamiento y color; alfa 0 = sin sombra).
@export var sombra := Vector2(2, 2):
	set(v): sombra = v; queue_redraw()
@export var color_sombra := Color(0, 0, 0, 0.25):
	set(v): color_sombra = v; queue_redraw()
@export_group("Cabecera")
## Texto de la cabecera ("" = sin cabecera).
@export var titulo := "":
	set(v): titulo = v; _poner_titulo()
@export var alto_cabecera := 18.0:
	set(v): alto_cabecera = v; queue_redraw(); _poner_titulo()
@export var color_cabecera := SummaryStyle.OSCURO_2:
	set(v): color_cabecera = v; queue_redraw()
## Ancho de la cabecera (0 = todo el panel); acaba en diagonal.
@export var ancho_cabecera := 0.0:
	set(v): ancho_cabecera = v; queue_redraw()
@export var color_titulo := SummaryStyle.TEXTO_CLARO
@export var sombra_titulo := SummaryStyle.TEXTO_CLARO_SOMBRA

var _titulo: Label


func _ready() -> void:
	resized.connect(queue_redraw)
	_poner_titulo()


func _poner_titulo() -> void:
	if not is_inside_tree():
		return
	if titulo.is_empty():
		if _titulo != null:
			_titulo.queue_free()
			_titulo = null
		queue_redraw()
		return
	if _titulo == null:
		_titulo = SummaryStyle.etiqueta("", color_titulo, sombra_titulo)
		_titulo.name = "Titulo"
		add_child(_titulo, false, Node.INTERNAL_MODE_FRONT)
	_titulo.text = titulo
	_titulo.position = Vector2(8 + cortes.x, (alto_cabecera - 16) / 2.0)
	queue_redraw()


## El contorno del panel con sus cortes, en un rectángulo `r`.
static func contorno(r: Rect2, c: Vector4) -> PackedVector2Array:
	var p := r.position
	var e := r.end
	return PackedVector2Array([
		Vector2(p.x + c.x, p.y), Vector2(e.x - c.y, p.y), Vector2(e.x, p.y + c.y), Vector2(e.x, e.y - c.z),
		Vector2(e.x - c.z, e.y), Vector2(p.x + c.w, e.y), Vector2(p.x, e.y - c.w), Vector2(p.x, p.y + c.x)])


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	if color_sombra.a > 0.0 and sombra != Vector2.ZERO:
		draw_colored_polygon(contorno(Rect2(sombra, size), cortes), color_sombra)
	var forma := contorno(r, cortes)
	draw_colored_polygon(forma, fondo)
	if not titulo.is_empty():
		var w := ancho_cabecera if ancho_cabecera > 0.0 else size.x
		var cab := PackedVector2Array([Vector2(cortes.x, 0), Vector2(w - (cortes.y if ancho_cabecera <= 0.0 else 0.0), 0),
			Vector2(w - (0.0 if ancho_cabecera <= 0.0 else alto_cabecera), alto_cabecera), Vector2(0, alto_cabecera),
			Vector2(0, cortes.x)])
		draw_colored_polygon(cab, color_cabecera)
	if grosor_borde > 0.0 and borde.a > 0.0:
		var cerrado := forma.duplicate()
		cerrado.append(forma[0])
		draw_polyline(cerrado, borde, grosor_borde)
