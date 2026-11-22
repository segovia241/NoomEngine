@tool
class_name SummaryArt
extends Control
## El Pokémon en la ficha: su sprite de frente animado (AnimatedSpeciesRect, con su forma, sexo y
## variocolor) sobre un fondo de rayas diagonales. Acciones: `girar` (lo voltea), `ampliar` (cambia
## entre escala normal y `escala_ampliada`) y `grito` (su grito, res://audio/cries/<id>.ogg). Escena:
## scenes/ui/summary/summary_art.tscn.

signal grito_sonado(especie: String)

@export var escala := 1.0:
	set(v): escala = v; _aplicar_escala()
@export var escala_ampliada := 1.5
## El recuadro con el que se decide la escala del sprite (el mismo en todas las páginas, para que el
## Pokémon se vea igual de grande en todas): si no cabe en él, a la mitad.
@export var caja_referencia := Vector2(120, 120)
@export var con_fondo := true:
	set(v): con_fondo = v; queue_redraw()
@export var color_fondo := Color("dfe8f2")
@export var color_rayas := SummaryStyle.AZUL_OSCURO
@export var color_rayas_2 := Color("9fb8d0")
## Rayas: ancho y separación.
@export var rayas := Vector2(14, 34)
@export var con_marco := false:
	set(v): con_marco = v; queue_redraw()

var sprite: AnimatedSpeciesRect
var especie := ""
var ampliado := false
var _cry: AudioStreamPlayer


func _ready() -> void:
	clip_contents = true
	sprite = AnimatedSpeciesRect.new()
	sprite.name = "Sprite"
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sprite, false, Node.INTERNAL_MODE_FRONT)
	resized.connect(_ajustar)
	resized.connect(queue_redraw)


func mostrar(p: PartyPokemon) -> void:
	if p == null:
		return
	mostrar_especie(p.species, p.shiny, p.gender == "F")


func mostrar_especie(sp: String, shiny := false, hembra := false) -> void:
	especie = sp
	if sprite == null:
		return
	sprite.display_scale = escala * (escala_ampliada if ampliado else 1.0)
	sprite.set_species(sp, false, shiny, hembra)
	_ajustar()


func girar() -> void:
	if sprite != null:
		sprite.flip_h = not sprite.flip_h


func ampliar() -> void:
	ampliado = not ampliado
	_aplicar_escala()


func _aplicar_escala() -> void:
	if sprite == null or sprite.sheet == null:
		return
	sprite.display_scale = escala * (escala_ampliada if ampliado else 1.0)
	_ajustar()


func grito() -> void:
	if especie.is_empty():
		return
	var ruta := "res://audio/cries/%s.ogg" % BattleStageView.sprite_id(especie)
	if not ResourceLoader.exists(ruta):
		return
	if _cry == null:
		_cry = AudioStreamPlayer.new()
		_cry.bus = &"SFX"
		add_child(_cry, false, Node.INTERNAL_MODE_FRONT)
	_cry.stream = load(ruta)
	_cry.play()
	grito_sonado.emit(especie)


## Pone la hoja con la escala pedida y, si no cabe en `caja_referencia` (sin ampliar), a la mitad (y
## otra vez si hace falta); luego la centra en el recuadro.
func _ajustar() -> void:
	if sprite == null or sprite.sheet == null:
		return
	var vis := sprite.set_sheet(sprite.sheet)
	var caja := caja_referencia * (escala_ampliada if ampliado else 1.0)
	while (vis.x > caja.x or vis.y > caja.y) and sprite.display_scale > 0.25:
		sprite.display_scale *= 0.5
		vis = sprite.set_sheet(sprite.sheet)
	_centrar()


func _centrar() -> void:
	if sprite == null or sprite.texture == null:
		return
	# Sin el pivote de abajo en el centro de AnimatedSpeciesRect: la escala cuenta desde la esquina.
	sprite.pivot_offset = Vector2.ZERO
	var vis := sprite.size * sprite.scale
	sprite.position = ((size - vis) / 2.0).round()


func _draw() -> void:
	if not con_fondo:
		return
	draw_rect(Rect2(Vector2.ZERO, size), color_fondo)
	# Rayas diagonales (de abajo a la izquierda arriba a la derecha), como la ficha de la imagen.
	var paso := rayas.y
	var x := -size.y
	var i := 0
	while x < size.x + size.y:
		var c := color_rayas if i % 3 != 1 else color_rayas_2
		draw_colored_polygon(PackedVector2Array([Vector2(x + size.y, 0), Vector2(x + size.y + rayas.x, 0),
			Vector2(x + rayas.x, size.y), Vector2(x, size.y)]), c)
		x += paso
		i += 1
	if con_marco:
		draw_rect(Rect2(Vector2.ZERO, size), SummaryStyle.LINEA, false, 1.0)
