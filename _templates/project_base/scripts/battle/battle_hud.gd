@tool
class_name BattleHud
extends Control
## Cuadro de PS de combate con los gráficos de Pokémon Black 2 / White 2 (graphics/ui/battle/hud/,
## sacados de pokebw2 con tools/battle/build_b2w2_hud.py). Dos escenas plantilla:
##   scenes/battle/battle_hud_player.tscn  nombre, sexo, nivel, estado, barra de PS, PS en números
##                                         y barra de experiencia
##   scenes/battle/battle_hud_foe.tscn     nombre, sexo, nivel, estado y barra de PS
## Todo está a escala de la DS (1×) y la escena de combate lo amplía (scale 2). Las piezas son
## nodos normales: se mueven y se cambian en el editor. Las posiciones salen de BtlvGauge_SetPos.
##
## Misma API que BattleDataBox: setup(info), animate_hp(), set_status(), hide_box(),
## set_mechanic_icon(), set_tera(), shown_hp.

## Colores de la barra (HPGauge_GetColor): verde > 1/2, amarillo > 1/5, rojo.
@export var fill_green: Texture2D
@export var fill_yellow: Texture2D
@export var fill_red: Texture2D
## Dígitos 0-9 de 8×8 en fila (para los PS en números).
@export var digits_texture: Texture2D
@export var gender_male: Texture2D
@export var gender_female: Texture2D
## Insignias de tipo (Essentials Graphics/UI/Battle/types_ico.png): una debajo de otra, de
## type_icon_size, en el orden de type_order.
@export var type_icons: Texture2D
@export var type_icon_size := Vector2(32, 13)
@export var type_order: PackedStringArray = ["Normal", "Fighting", "Flying", "Poison", "Ground", "Rock",
	"Bug", "Ghost", "Steel", "???", "Fire", "Water", "Grass", "Electric", "Psychic", "Ice", "Dragon",
	"Dark", "Fairy"]
## Iconos de estado por código de Showdown ("par", "slp"...) o abreviatura ("PAR", "DOR"...).
@export var status_icons: Dictionary = {}
## Segundos que tarda la barra en vaciarse entera (B2W2: ~1 px por fotograma en 48 px).
@export var hp_full_drain_time := 0.8
@export var hp_min_time := 0.25
@export var hp_max_time := 1.0
## Entrada deslizándose desde el lado (BtlvGauge_SlideInTask) al salir un Pokémon nuevo.
@export var slide_in := true
@export var slide_distance := 96.0
@export var slide_time := 0.2
@export var hide_time := 0.2
## Segundos que tarda la barra de experiencia en llenarse entera.
@export var exp_fill_time := 1.2
## Texto de ejemplo en el editor.
@export var preview_name := "Pikachu":
	set(v):
		preview_name = v
		if Engine.is_editor_hint() and is_node_ready():
			_preview()

const STATUS_FROM_ABBR := {"PAR": "par", "CON": "frz", "DOR": "slp", "ENV": "psn", "QUE": "brn", "DEB": "fnt"}

## PS que se ven ahora (cambia durante animate_hp).
var shown_hp := 0.0
var _info: Dictionary = {}
var _tween: Tween
var _base_position := Vector2.ZERO
var _digit_atlas: Array[AtlasTexture] = []
var _name_x := 0.0


func _text_width(l: Label) -> float:
	var f := l.get_theme_font("font")
	var fs := l.get_theme_font_size("font_size")
	return f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x if f != null else 0.0


func _ready() -> void:
	_base_position = position
	_name_x = (%NameLabel as Label).position.x
	_pixel_font(%NameLabel)
	_pixel_font(%LevelLabel)
	if digits_texture != null:
		for d in 10:
			var at := AtlasTexture.new()
			at.atlas = digits_texture
			at.region = Rect2(d * 8, 0, 8, 8)
			_digit_atlas.append(at)
	if Engine.is_editor_hint():
		_preview()


## La fuente de la DS sin suavizado, para que se vea en píxeles al ampliar.
func _pixel_font(l: Label) -> void:
	var f := l.get_theme_font("font") as FontFile
	if f != null and f.antialiasing != TextServer.FONT_ANTIALIASING_NONE:
		f = f.duplicate() as FontFile
		f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
		f.hinting = TextServer.HINTING_NONE
		f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		l.add_theme_font_override("font", f)


func _preview() -> void:
	setup({"name": preview_name, "level": 50, "hp": 35, "max": 60, "gender": "F", "exp": 0.4,
		"types": ["Electric"]})


## info: {name, level, hp, max, status, gender ("M"/"F"), exp (0..1), icon, tera}. Vacío = oculto.
## Cambia la posición de reposo del cuadro (a la que vuelve al deslizarse y al reiniciarse): la usa
## la escena de combate para colocar los de dobles y triples.
func set_base_position(p: Vector2) -> void:
	_base_position = p
	position = p


func setup(info: Dictionary) -> void:
	if not is_node_ready():
		await ready
	if _tween != null and _tween.is_valid():
		_tween.kill()
	var was_hidden := not visible
	visible = not info.is_empty()
	modulate.a = 1.0
	position = _base_position
	_info = info.duplicate()
	if info.is_empty():
		return
	var nl: Label = %NameLabel
	nl.text = String(info.get("name", "?"))
	(%LevelLabel as Label).text = str(int(info.get("level", 1)))
	# BtlvGauge_DrawName: si el nombre pasa de 48 px se escribe 6 px más a la izquierda.
	var name_w := _text_width(nl)
	nl.position.x = _name_x - (6.0 if name_w > 48.0 else 0.0)
	var g: TextureRect = %GenderIcon
	var gender := String(info.get("gender", ""))
	g.texture = gender_male if gender == "M" else (gender_female if gender == "F" else null)
	g.visible = g.texture != null
	# El sexo va justo detrás del nombre.
	g.position.x = nl.position.x + minf(name_w, nl.size.x) + 1.0
	set_status(String(info.get("status", "")))
	set_types(info.get("types", []))
	set_mechanic_icon(info.get("icon", null))
	set_tera(String(info.get("tera", "")))
	var exp_bar := get_node_or_null("%ExpFill") as TextureProgressBar
	if exp_bar != null:
		exp_bar.value = clampf(float(info.get("exp", 0.0)), 0.0, 1.0)
	_draw_hp(float(info.get("hp", 0)))
	if was_hidden and slide_in and is_inside_tree() and not Engine.is_editor_hint():
		var dir := 1.0 if _is_player() else -1.0
		position = _base_position + Vector2(slide_distance * dir, 0)
		_tween = create_tween()
		_tween.tween_property(self, "position", _base_position, slide_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _is_player() -> bool:
	return get_node_or_null("%ExpFill") != null


## Estado: icono de B2W2 (par, frz, slp, psn, brn, fnt) o nada.
func set_status(status: String) -> void:
	if not is_node_ready():
		return
	if not _info.is_empty():
		_info["status"] = status
	var key := STATUS_FROM_ABBR.get(status, status.to_lower()) as String
	if key == "tox":
		key = "psn"
	var icon: TextureRect = %StatusIcon
	icon.texture = status_icons.get(key, null)
	icon.visible = icon.texture != null


## Insignias de tipo (["Fire", "Flying"]); vacío las oculta.
func set_types(types: Array) -> void:
	var box := get_node_or_null("%TypeIcons")
	if box == null:
		return
	var rects := box.get_children()
	for i in rects.size():
		var r := rects[i] as TextureRect
		var idx := type_order.find(String(types[i])) if i < types.size() else -1
		if idx < 0 or type_icons == null:
			r.visible = false
			continue
		var at := AtlasTexture.new()
		at.atlas = type_icons
		at.region = Rect2(Vector2(0, idx * type_icon_size.y), type_icon_size)
		r.texture = at
		r.visible = true


func set_mechanic_icon(tex: Texture2D) -> void:
	var icon := get_node_or_null("%MechanicIcon") as TextureRect
	if icon != null:
		icon.texture = tex
		icon.visible = tex != null


func set_tera(type_name: String) -> void:
	var l := get_node_or_null("%TeraLabel") as Label
	if l != null:
		l.text = "TERA %s" % type_name.to_upper()
		l.visible = not type_name.is_empty()


## La barra baja (o sube) poco a poco hasta `hp`. Devuelve el Tween para esperarlo.
func animate_hp(hp: float, max_hp: float = -1.0) -> Tween:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	position = _base_position
	if max_hp > 0.0:
		_info["max"] = max_hp
	_info["hp"] = hp
	var mx := maxf(1.0, float(_info.get("max", 1)))
	var change := absf(hp - shown_hp) / mx
	if change <= 0.0 or not is_inside_tree():
		_draw_hp(hp)
		return null
	var t := clampf(change * hp_full_drain_time, hp_min_time, hp_max_time)
	_tween = create_tween()
	_tween.tween_method(_draw_hp, shown_hp, hp, t)
	return _tween


## Barra de experiencia de `from` a `to` (0..1). B2W2 (BtlvGauge_UpdateExp) la llena despacio;
## aquí tarda exp_fill_time por barra entera. Devuelve el Tween (null si no hay barra).
func animate_exp(from: float, to: float) -> Tween:
	var bar := get_node_or_null("%ExpFill") as TextureProgressBar
	if bar == null or not is_inside_tree():
		return null
	bar.value = from
	var tw := create_tween()
	tw.tween_property(bar, "value", to, maxf(0.15, absf(to - from) * exp_fill_time))
	return tw


## Nivel nuevo (subida de nivel) y, si se dan, los PS máximos.
func set_level(lv: int, hp: float = -1.0, max_hp: float = -1.0) -> void:
	(%LevelLabel as Label).text = str(lv)
	_info["level"] = lv
	if max_hp > 0.0:
		_info["max"] = max_hp
	if hp >= 0.0:
		_draw_hp(hp)


## Se va (al debilitarse). Devuelve el Tween.
func hide_box() -> Tween:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	if not is_inside_tree() or not visible:
		visible = false
		return null
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 0.0, hide_time)
	_tween.tween_callback(func() -> void:
		visible = false
		modulate.a = 1.0)
	return _tween


func _draw_hp(hp: float) -> void:
	shown_hp = hp
	var mx := maxf(1.0, float(_info.get("max", 1)))
	var ratio := clampf(hp / mx, 0.0, 1.0)
	var bar: TextureProgressBar = %HpFill
	# 48 px de barra: se redondea a píxeles enteros como en la DS (al menos 1 si quedan PS).
	var px := roundi(ratio * 48.0)
	if hp > 0.0 and px == 0:
		px = 1
	bar.value = px / 48.0
	bar.texture_progress = fill_green if ratio > 0.5 else (fill_yellow if ratio > 0.2 else fill_red)
	_draw_numbers(roundi(hp), int(mx))


## PS en números (solo el cuadro del jugador): actuales alineados a la derecha, máximos a la izquierda.
func _draw_numbers(hp: int, mx: int) -> void:
	var box := get_node_or_null("%HpDigits")
	if box == null or _digit_atlas.is_empty():
		return
	var cur := str(clampi(hp, 0, 999)).lpad(3, " ")
	var mxs := str(clampi(mx, 0, 999)).rpad(3, " ")
	var cells := box.get_children()
	for i in 3:
		_set_digit(cells[i], cur[i])
		_set_digit(cells[i + 3], mxs[i])


func _set_digit(rect: Node, ch: String) -> void:
	var r := rect as TextureRect
	r.texture = null if ch == " " else _digit_atlas[int(ch)]
