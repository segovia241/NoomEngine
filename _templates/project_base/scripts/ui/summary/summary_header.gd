@tool
class_name SummaryHeader
extends Control
## La barra de identificación de la ficha: la Ball en la que vive, el nombre (o mote), el sexo, el nivel
## y, si `con_numero`, el número de la Pokédex en su caja blanca a la derecha. Escena:
## scenes/ui/summary/summary_header.tscn.

@export var con_numero := true:
	set(v): con_numero = v; _colocar()
## Ancho de la caja del número (a la derecha).
@export var ancho_numero := 120.0:
	set(v): ancho_numero = v; _colocar()
@export var color_barra := SummaryStyle.OSCURO_2
@export var color_numero := SummaryStyle.BLANCO
@export var prefijo_nivel := "Lv. "
@export var prefijo_numero := "No. "
@export var color_macho := Color("40a8f8")
@export var color_hembra := Color("f86070")

var _ball: TextureRect
var _nombre: Label
var _sexo: Label
var _nivel: Label
var _numero: Label
## La estrella roja de B2W2 de los variocolor (graphics/ui/resumen/variocolor.png), tras el nombre.
var _variocolor: TextureRect


func _ready() -> void:
	_ball = TextureRect.new()
	_ball.name = "Ball"
	_ball.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ball.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ball, false, Node.INTERNAL_MODE_FRONT)
	_nombre = SummaryStyle.etiqueta("", SummaryStyle.TEXTO_CLARO, SummaryStyle.TEXTO_CLARO_SOMBRA)
	_sexo = SummaryStyle.etiqueta("", color_macho, SummaryStyle.TEXTO_CLARO_SOMBRA)
	_nivel = SummaryStyle.etiqueta("", SummaryStyle.TEXTO_CLARO, SummaryStyle.TEXTO_CLARO_SOMBRA)
	_numero = SummaryStyle.etiqueta("", SummaryStyle.TEXTO, SummaryStyle.TEXTO_SOMBRA)
	for l in [_nombre, _sexo, _nivel, _numero]:
		add_child(l, false, Node.INTERNAL_MODE_FRONT)
	_variocolor = TextureRect.new()
	_variocolor.name = "Variocolor"
	_variocolor.texture = SummaryStyle.textura("variocolor.png")
	_variocolor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_variocolor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_variocolor.visible = false
	add_child(_variocolor, false, Node.INTERNAL_MODE_FRONT)
	resized.connect(_colocar)
	if Engine.is_editor_hint():
		mostrar_datos("pokeball", "Serperior", "M", 50, 497)
	_colocar()


## Pone los datos de un Pokémon.
func mostrar(p: PartyPokemon) -> void:
	if p == null:
		return
	var sp := p.get_species()
	mostrar_datos(String(p.poke_ball), p.display_name(), p.gender, p.level, sp.num if sp != null else 0, p.shiny)


func mostrar_datos(ball: String, nombre: String, sexo: String, nivel: int, numero: int, variocolor := false) -> void:
	if _ball == null:
		return
	var t := SummaryStyle.textura("balls/%s.png" % ball)
	if t == null:
		t = SummaryStyle.textura("balls/pokeball.png")
	_ball.texture = t
	_nombre.text = nombre
	_sexo.text = "♂" if sexo == "M" else ("♀" if sexo == "F" else "")
	SummaryStyle.estilo(_sexo, color_hembra if sexo == "F" else color_macho, SummaryStyle.TEXTO_CLARO_SOMBRA)
	_nivel.text = prefijo_nivel + str(nivel)
	_numero.text = prefijo_numero + ("%03d" % numero)
	_variocolor.visible = variocolor
	_colocar()


func _colocar() -> void:
	if _ball == null:
		return
	var y := (size.y - 16) / 2.0
	var barra := size.x - (ancho_numero if con_numero else 0.0)
	_ball.position = Vector2(8, (size.y - 32) / 2.0)
	_nombre.position = Vector2(40, y)
	var ancho_nombre := SummaryStyle.fuente().get_string_size(_nombre.text, HORIZONTAL_ALIGNMENT_LEFT, -1, SummaryStyle.TAM_FUENTE).x
	_variocolor.position = Vector2(40 + ancho_nombre + 4, (size.y - 8) / 2.0).round()
	_sexo.position = Vector2(barra * 0.48, y)
	_nivel.position = Vector2(barra * 0.6, y)
	_numero.visible = con_numero
	_numero.size = Vector2(ancho_numero - 24, 16)
	_numero.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_numero.position = Vector2(barra + 10, y)
	queue_redraw()


func _draw() -> void:
	var barra := size.x - (ancho_numero if con_numero else 0.0)
	var h := size.y
	draw_colored_polygon(PackedVector2Array([Vector2(h * 0.4, 0), Vector2(barra, 0), Vector2(barra - h * 0.5, h),
		Vector2(0, h)]), color_barra)
	# Rayas finas al final de la barra (los cortes de la ficha de B2W2).
	for i in 3:
		var x := barra - h * 0.5 - 14 + i * 5
		draw_line(Vector2(x + h * 0.5, 0), Vector2(x, h), SummaryStyle.OSCURO_3, 2.0)
	if con_numero:
		draw_colored_polygon(PackedVector2Array([Vector2(barra + 2, 0), Vector2(size.x, 0),
			Vector2(size.x - h * 0.5, h), Vector2(barra - h * 0.5 + 2, h)]), color_numero)
		draw_colored_polygon(PackedVector2Array([Vector2(size.x - 4, 0), Vector2(size.x, 0),
			Vector2(size.x - h * 0.5, h), Vector2(size.x - h * 0.5 - 4, h)]), color_barra)
