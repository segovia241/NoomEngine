@tool
class_name SummaryTypeBadge
extends Control
## La etiqueta de un tipo (o de una categoría de concurso o de movimiento) con los gráficos de B2W2
## (graphics/ui/resumen/tipos, concursos, categorias; app_menu_common de pokebw2). Los que B2W2 no tiene
## (hada, astral) se dibujan con su color y el nombre. Escena: scenes/ui/summary/summary_type_badge.tscn.

## Id del tipo de Showdown ("grass", "fairy"...), o «concurso:cool», «categoria:physical».
@export var tipo := "normal":
	set(v): tipo = v; _actualizar()
## Escala de la etiqueta (las de B2W2 miden 32 × 16).
@export var escala := 1.0:
	set(v): escala = v; _actualizar()
## Nombres para los tipos que se dibujan (sin gráfico de B2W2).
@export var nombres := {"fairy": "FAIRY", "stellar": "STELLAR"}

var _icono: TextureRect
var _texto: Label


func _ready() -> void:
	_actualizar()


func _actualizar() -> void:
	if not is_inside_tree():
		return
	if _icono == null:
		_icono = TextureRect.new()
		_icono.name = "Icono"
		_icono.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_icono.stretch_mode = TextureRect.STRETCH_SCALE
		_icono.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_icono, false, Node.INTERNAL_MODE_FRONT)
	var t := textura_de(tipo)
	_icono.texture = t
	_icono.visible = t != null
	if t != null:
		_icono.size = t.get_size() * escala
		custom_minimum_size = _icono.size
		size = _icono.size
	else:
		custom_minimum_size = Vector2(32, 16) * escala
		size = custom_minimum_size
	if _texto != null:
		_texto.visible = t == null
	if t == null:
		if _texto == null:
			_texto = SummaryStyle.etiqueta("", SummaryStyle.TEXTO_CLARO, SummaryStyle.TEXTO_CLARO_SOMBRA, true)
			_texto.name = "Texto"
			add_child(_texto, false, Node.INTERNAL_MODE_FRONT)
		_texto.text = String(nombres.get(tipo, tipo.to_upper()))
		_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_texto.size = Vector2(size.x, 8)
		_texto.position = Vector2(0, (size.y - 8) / 2.0)
		_texto.visible = true
	queue_redraw()


## La textura de B2W2 de un tipo («grass»), de un concurso («concurso:cool») o de una categoría
## («categoria:physical»). null si no la hay.
static func textura_de(clave: String) -> Texture2D:
	clave = clave.to_lower()
	if clave.begins_with("concurso:"):
		return SummaryStyle.textura("concursos/%s.png" % clave.trim_prefix("concurso:"))
	if clave.begins_with("categoria:"):
		return SummaryStyle.textura("categorias/%s.png" % clave.trim_prefix("categoria:"))
	return SummaryStyle.textura("tipos/%s.png" % clave)


func _draw() -> void:
	if _icono != null and _icono.visible:
		return
	var c: Color = SummaryStyle.COLORES_TIPO.get(tipo, SummaryStyle.OSCURO_3)
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, c.darkened(0.45))
	draw_rect(r.grow(-1), c)
	draw_rect(Rect2(1, 1, size.x - 2, 1), c.lightened(0.35))
