@tool
class_name StorageSlot
extends PanelContainer
## Una casilla del PC o del equipo (scenes/storage/storage_slot.tscn). Enseña el icono de menú del
## Pokémon (graphics/pokemon/icons; si no hay, su sprite en pequeño) y su estado:
##   ocupada o vacía (`state`), bajo el cursor (`hovered`), cogida para moverla (`picked`) y si
##   lleva objeto. Cada combinación tiene su estilo (exports `style_*`), y el icono se anima bajo
##   el cursor como en los juegos. La maneja StorageScreen; se puede cambiar la escena entera.

signal state_changed(slot: StorageSlot)

enum SlotState { EMPTY, FILLED }

## Estilos de la casilla según su estado.
@export var style_empty: StyleBox
@export var style_filled: StyleBox
@export var style_hovered: StyleBox
@export var style_picked: StyleBox
## Segundos entre los dos fotogramas del icono bajo el cursor.
@export var icon_frame_time := 0.18
## El icono salta un poco bajo el cursor (píxeles).
@export var hover_lift := 2.0

var state: SlotState = SlotState.EMPTY
var hovered := false
var picked := false
## Pokémon de la casilla (o null).
var pokemon: PartyPokemon
## Dónde está: {"area": "box"/"party", "box": n, "index": i} (lo pone StorageScreen).
var where := {}

var _frames: Array[Texture2D] = []
var _t := 0.0
var _frame := 0


func _ready() -> void:
	_apply()


## Pone el Pokémon (o null para vaciarla).
func setup(p: PartyPokemon) -> void:
	pokemon = p
	state = SlotState.FILLED if p != null else SlotState.EMPTY
	_frames = icon_frames(p)
	_frame = 0
	var icon := get_node_or_null("%Icon") as TextureRect
	if icon != null:
		icon.texture = _frames[0] if not _frames.is_empty() else null
	var item := get_node_or_null("%ItemMark") as CanvasItem
	if item != null:
		item.visible = p != null and not String(p.item).is_empty()
	_apply()


func set_hovered(on: bool) -> void:
	if hovered == on:
		return
	hovered = on
	_t = 0.0
	_frame = 0
	_apply()


func set_picked(on: bool) -> void:
	if picked == on:
		return
	picked = on
	_apply()


func _apply() -> void:
	var s: StyleBox = style_empty
	if state == SlotState.FILLED and style_filled != null:
		s = style_filled
	if picked and style_picked != null:
		s = style_picked
	if hovered and style_hovered != null:
		s = style_hovered
	if s != null:
		add_theme_stylebox_override("panel", s)
	var icon := get_node_or_null("%Icon") as TextureRect
	if icon != null:
		icon.modulate.a = 0.45 if picked else 1.0
		icon.position.y = -hover_lift if hovered and state == SlotState.FILLED else 0.0
		if not _frames.is_empty():
			icon.texture = _frames[_frame % _frames.size()]
	state_changed.emit(self)


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or not hovered or _frames.size() < 2:
		return
	_t += delta
	if _t >= icon_frame_time:
		_t = 0.0
		_frame = (_frame + 1) % _frames.size()
		(get_node("%Icon") as TextureRect).texture = _frames[_frame]


## Fotogramas del icono de un Pokémon: el icono de menú (2 fotogramas) o, si no hay, su sprite.
static func icon_frames(p: PartyPokemon) -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	if p == null:
		return out
	var female := p.gender == "F"
	var tex := SpeciesSprites.icon(p.species, p.shiny, female)
	if tex != null:
		var h := tex.get_height()
		var n := maxi(1, tex.get_width() / maxi(1, h))
		for i in n:
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(i * h, 0, h, h)
			out.append(at)
		return out
	var sheet := SpeciesSprites.texture(p.species, false, p.shiny, female)
	if sheet == null:
		return out
	var info := SpeciesSprites.sheet_info(sheet)
	var used: Rect2i = info.get("used", Rect2i(Vector2i.ZERO, sheet.get_size()))
	var at2 := AtlasTexture.new()
	at2.atlas = sheet
	at2.region = Rect2(used)
	out.append(at2)
	return out
