@tool
class_name SummaryArt
extends Control
## El Pokémon en la ficha: su sprite de frente animado con su sombra, **igual que en combate**
## (AnimatedSpeciesSprite + SpeciesShadow, con la sombra del rival, que también se ve de frente), con su
## forma, sexo y variocolor. Acción: `grito` (su grito; también al hacer clic sobre el Pokémon).
## Volver a mostrar el mismo Pokémon no reinicia su animación (las páginas lo repintan, p. ej. con Select
## en Estadísticas). Escena: scenes/ui/summary/summary_art.tscn.

signal grito_sonado(especie: String)

## Escala extra sobre la del combate (las hojas de B2W2 ya van a ×2, SpeciesSprites.animated_scale).
## La misma para todas las especies, como en B2W2 (p_sta_sub.c: MCSSSys_AddPartyPkm a tamaño fijo):
## Charizard se ve más grande que Eevee igual que en combate; lo que no cabe en el recuadro se recorta.
@export var escala := 1.0:
	set(v): escala = v; _colocar()
## Dónde va el Pokémon en el recuadro: x (fracción del ancho) es el centro de lo que ocupa; y (píxeles
## desde abajo) es su suelo, el origen de MCSS: los voladores quedan por encima, como en combate.
@export var suelo := Vector2(0.5, 14.0):
	set(v): suelo = v; _colocar()
## Un fondo liso detrás (sin rayas). Por defecto, transparente: se ve el panel de la página.
@export var con_fondo := false:
	set(v): con_fondo = v; queue_redraw()
@export var color_fondo := Color("dfe8f2")
@export var con_marco := false:
	set(v): con_marco = v; queue_redraw()

@export_group("Sombra")
## La sombra del combate (SpeciesShadow), como la del rival en BattleStageView pero más alta (0,55 en vez
## de 0,36) para que se vea en la ficha.
@export var con_sombra := true:
	set(v): con_sombra = v; _poner_sombra()
@export var sombra_color := Color(0, 0, 0, 0.48):
	set(v): sombra_color = v; _poner_sombra()
@export_range(0.0, 1.0, 0.01) var sombra_aplastado := 0.55:
	set(v): sombra_aplastado = v; _poner_sombra()
@export_range(-80.0, 80.0, 1.0) var sombra_inclinacion_grados := 38.0:
	set(v): sombra_inclinacion_grados = v; _poner_sombra()
@export var sombra_desplazamiento := Vector2.ZERO:
	set(v): sombra_desplazamiento = v; _poner_sombra()
@export_group("")

## Hacer clic sobre el Pokémon suena su grito.
@export var grito_al_pulsar := true

var sprite: AnimatedSpeciesSprite
var sombra: SpeciesShadow
var especie := ""
## La hoja que se ve (para no reiniciar la animación si se pide la misma).
var _hoja: Texture2D
var _cry: AudioStreamPlayer


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP if grito_al_pulsar else Control.MOUSE_FILTER_IGNORE
	sombra = SpeciesShadow.new()
	sombra.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sombra, false, Node.INTERNAL_MODE_FRONT)
	sprite = AnimatedSpeciesSprite.new()
	sprite.name = "Sprite"
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite, false, Node.INTERNAL_MODE_FRONT)
	sombra.source = sprite
	_poner_sombra()
	resized.connect(_colocar)
	resized.connect(queue_redraw)


func mostrar(p: PartyPokemon) -> void:
	if p == null:
		return
	mostrar_especie(p.species, p.shiny, p.gender == "F")


func mostrar_especie(sp: String, shiny := false, hembra := false) -> void:
	especie = sp
	if sprite == null:
		return
	var tex := SpeciesSprites.texture(sp, false, shiny, hembra)
	if tex == _hoja and sprite.texture == tex:
		return
	_hoja = tex
	sprite.setup(tex)
	_colocar()


func grito() -> void:
	if especie.is_empty():
		return
	var s := BattleStageView.species_cry(especie)
	if s == null:
		return
	if _cry == null:
		_cry = AudioStreamPlayer.new()
		_cry.bus = &"SFX"
		add_child(_cry, false, Node.INTERNAL_MODE_FRONT)
	_cry.stream = s
	_cry.play()
	grito_sonado.emit(especie)


## Si el punto (local) cae sobre lo que se ve del Pokémon.
func sobre_pokemon(punto: Vector2) -> bool:
	if sprite == null or sprite.texture == null:
		return false
	var tam := sprite.visible_size()
	return Rect2(sprite.visible_center() - tam / 2.0, tam).has_point(punto)


func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if grito_al_pulsar and mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT \
			and sobre_pokemon(mb.position):
		grito()
		accept_event()


## Escala (la del combate × `escala`) y posición: el suelo del
## Pokémon (SpeciesSprites.ground_point, el origen de MCSS) en `suelo`, centrado por lo que ocupa.
func _colocar() -> void:
	if sprite == null or sprite.texture == null or sprite.info.is_empty():
		return
	var info := sprite.info
	sprite.scale = Vector2.ONE * float(info["scale"]) * escala
	if info["animated"]:
		var used: Rect2i = info["used"]
		var cx := used.position.x + used.size.x / 2.0
		sprite.offset = Vector2(-cx, -SpeciesSprites.ground_point(info).y)
	sprite.position = Vector2(size.x * suelo.x, size.y - suelo.y).round()
	if sombra != null and con_sombra:
		sombra.sync()


func _poner_sombra() -> void:
	if sombra == null:
		return
	sombra.color = sombra_color
	sombra.squash = sombra_aplastado
	sombra.lean = deg_to_rad(sombra_inclinacion_grados)
	sombra.shift = sombra_desplazamiento
	sombra.set_process(con_sombra)
	sombra.visible = con_sombra
	if con_sombra:
		sombra.sync()


func _draw() -> void:
	if con_fondo:
		draw_rect(Rect2(Vector2.ZERO, size), color_fondo)
	if con_marco:
		draw_rect(Rect2(Vector2.ZERO, size), SummaryStyle.LINEA, false, 1.0)
