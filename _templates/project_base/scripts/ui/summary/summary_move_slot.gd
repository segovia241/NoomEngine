@tool
class_name SummaryMoveSlot
extends Control
## La casilla de un movimiento en la ficha: el icono de su tipo, el nombre y los PP. Oscura; la
## seleccionada lleva el borde cian que brilla y flechas a los lados; la `marcada` (al reordenar) en
## verde. Escena: scenes/ui/summary/summary_move_slot.tscn.

@export var movimiento := "":
	set(v): movimiento = v; _actualizar()
@export var pp := Vector2i(0, 0):
	set(v): pp = v; _actualizar()
@export var seleccionada := false:
	set(v): seleccionada = v; queue_redraw()
@export var marcada := false:
	set(v): marcada = v; queue_redraw()
@export var color_fondo := SummaryStyle.OSCURO_2
@export var color_borde := SummaryStyle.OSCURO_3
@export var color_seleccion := SummaryStyle.AZUL
@export var color_marcada := Color("48c070")
@export var texto_vacio := "-"
@export var texto_pp := "PP"

var _tipo: SummaryTypeBadge
var _nombre: Label
var _pp: Label
var _t := 0.0


func _ready() -> void:
	_tipo = SummaryTypeBadge.new()
	_tipo.name = "Tipo"
	add_child(_tipo, false, Node.INTERNAL_MODE_FRONT)
	_nombre = SummaryStyle.etiqueta("", SummaryStyle.TEXTO_CLARO, SummaryStyle.TEXTO_CLARO_SOMBRA)
	_pp = SummaryStyle.etiqueta("", SummaryStyle.TEXTO_CLARO, SummaryStyle.TEXTO_CLARO_SOMBRA)
	_pp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_nombre, false, Node.INTERNAL_MODE_FRONT)
	add_child(_pp, false, Node.INTERNAL_MODE_FRONT)
	resized.connect(_actualizar)
	_actualizar()


func mostrar(p: PartyPokemon, i: int) -> void:
	if p == null or i >= p.moves.size():
		movimiento = ""
		pp = Vector2i.ZERO
		return
	pp = Vector2i(p.move_pp[i] if i < p.move_pp.size() else 0, p.move_max_pp(i))
	movimiento = p.moves[i]


func _actualizar() -> void:
	if _nombre == null:
		return
	var mv: BattleMove = BattleDex.get_move(movimiento) if not movimiento.is_empty() else null
	_tipo.visible = mv != null and mv.type != null
	if _tipo.visible:
		_tipo.tipo = String(mv.type.id)
		_tipo.position = Vector2(8, (size.y - 16) / 2.0)
	_nombre.text = mv.name if mv != null else (movimiento if not movimiento.is_empty() else texto_vacio)
	_nombre.position = Vector2(46, (size.y - 16) / 2.0)
	_pp.visible = mv != null
	# Los PP a la derecha, solo los números (el nombre no se pisa con ellos).
	_pp.text = "%d/%d" % [pp.x, pp.y]
	_pp.size = Vector2(40, 16)
	_pp.position = Vector2(size.x - 50, (size.y - 16) / 2.0)
	queue_redraw()


func _process(delta: float) -> void:
	if seleccionada:
		_t += delta
		queue_redraw()


func _draw() -> void:
	var h := size.y
	var forma := PackedVector2Array([Vector2(6, 0), Vector2(size.x, 0), Vector2(size.x - 6, h), Vector2(0, h)])
	draw_colored_polygon(forma, color_fondo)
	var c := color_borde
	if marcada:
		c = color_marcada
	elif seleccionada:
		# El borde late como el de B2W2 (seno de 64 fotogramas).
		c = color_seleccion.lerp(Color.WHITE, 0.25 + 0.25 * sin(_t * TAU * 60.0 / 64.0))
	var cerrado := forma.duplicate()
	cerrado.append(forma[0])
	draw_polyline(cerrado, c, 2.0 if (seleccionada or marcada) else 1.0)
	if seleccionada:
		var m := h / 2.0
		draw_colored_polygon(PackedVector2Array([Vector2(-8, m), Vector2(-2, m - 6), Vector2(-2, m + 6)]), c)
		draw_colored_polygon(PackedVector2Array([Vector2(size.x + 8, m), Vector2(size.x + 2, m - 6), Vector2(size.x + 2, m + 6)]), c)
