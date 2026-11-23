@tool
class_name SummaryHeader
extends Control
## La barra de identificación de la ficha: la Ball en la que vive, el nombre (o mote), el sexo, el nivel
## y, si `con_numero`, el número de la Pokédex en su caja blanca a la derecha. Escena:
## scenes/ui/summary/summary_header.tscn.
##
## Como la ficha de B2W2 (PStaSub_CreateActors / PStaSub_Load, src/ov207/p_sta_sub.c), también el
## estado: tras el nivel, el icono del problema de estado (graphics/ui/resumen/estados/, el de
## AppMenuCommon_GetStatusIcon: debilitado si no le quedan PS) o, si no tiene ninguno y tiene el
## Pokérus ahora, la etiqueta «PKRS» (pokerus.png); y tras el nombre y la estrella del variocolor, la
## carita del Pokérus ya pasado (pokerus_curado.png).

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
## El icono del problema de estado o, sin estado, «PKRS» si tiene el Pokérus (estados/<clave>.png, pokerus.png).
var _estado: TextureRect
## La carita del Pokérus ya pasado (pokerus_curado.png), tras el nombre y la estrella.
var _pokerus_curado: TextureRect
## Lo que enseña `_estado`: "par", "slp", "frz", "psn", "tox", "brn", "fnt", "pkrs" o "" (nada).
var estado_mostrado := ""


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
	_estado = _icono("Estado")
	_pokerus_curado = _icono("PokerusCurado")
	_pokerus_curado.texture = SummaryStyle.textura("pokerus_curado.png")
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
	if p.is_egg():
		mostrar_estado("", false)
	else:
		mostrar_estado(clave_estado(p), p.pokerus_curado())


## La clave del icono de estado de un Pokémon como AppMenuCommon_GetStatusIcon (app_menu_common.c): «fnt»
## si no le quedan PS, si no su problema de estado («tox», el gravemente envenenado, con su icono de
## B2W2); sin estado, «pkrs» si tiene el Pokérus ahora (doesPokerusHaveDuration); "" si nada.
static func clave_estado(p: PartyPokemon) -> String:
	if p == null or p.is_egg():
		return ""
	if p.hp == 0:
		return "fnt"
	if p.status in ["par", "slp", "frz", "psn", "tox", "brn"]:
		return p.status
	if p.pokerus_activo():
		return "pkrs"
	return ""


## Enseña el icono de estado `clave` (ver `clave_estado`; "" = ninguno) y la carita del Pokérus pasado.
func mostrar_estado(clave: String, pokerus_curado := false) -> void:
	if _estado == null:
		return
	estado_mostrado = clave
	var t: Texture2D = null
	if clave == "pkrs":
		t = SummaryStyle.textura("pokerus.png")
	elif clave != "":
		t = SummaryStyle.textura("estados/%s.png" % clave)
	_estado.texture = t
	_estado.visible = t != null
	_pokerus_curado.visible = pokerus_curado
	_colocar()


func _icono(nombre: String) -> TextureRect:
	var r := TextureRect.new()
	r.name = nombre
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.visible = false
	add_child(r, false, Node.INTERNAL_MODE_FRONT)
	return r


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
	# La carita del Pokérus pasado va tras la estrella (en B2W2, sIconXs: estrella en 152, carita en 160).
	var x_carita := 40 + ancho_nombre + 4 + (10.0 if _variocolor.visible else 0.0)
	_pokerus_curado.position = Vector2(x_carita, (size.y - 8) / 2.0).round()
	# El icono de estado tras la columna del nivel (en B2W2, a la derecha del nivel: statusSetup 241, 31).
	var ancho_nivel := SummaryStyle.fuente().get_string_size(prefijo_nivel + "100", HORIZONTAL_ALIGNMENT_LEFT, -1, SummaryStyle.TAM_FUENTE).x
	if _estado.texture != null:
		_estado.size = _estado.texture.get_size()
		_estado.position = Vector2(barra * 0.6 + ancho_nivel + 10, (size.y - _estado.size.y) / 2.0).round()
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
