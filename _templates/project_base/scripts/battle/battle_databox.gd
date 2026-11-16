class_name BattleDataBox
extends PanelContainer
## Cuadro de datos de un Pokémon en combate (nombre, nivel, estado y PS). Escena plantilla:
## scenes/battle/battle_databox.tscn. La escena de combate tiene uno por lado (FoeDataBox y
## PlayerDataBox): se mueven y se cambian sus estilos en el editor, o se sustituyen por
## cualquier escena con setup(info).

## Colores de la barra de PS (más de la mitad, más de un 20 %, menos).
@export var hp_high := Color(0.3, 0.8, 0.4)
@export var hp_mid := Color(0.95, 0.8, 0.2)
@export var hp_low := Color(0.9, 0.3, 0.25)
## Ver los PS en números ("PS 35/60") o en porcentaje ("58%").
@export var show_hp_numbers := false
@export var hp_format := "PS %d/%d"
@export var name_format := "%s  Nv.%d  %s"
## Segundos que tarda la barra en vaciarse entera (B2W2/Emerald: ~1 px por fotograma en 48 px).
@export var hp_full_drain_time := 0.8
## Tiempo mínimo y máximo de un cambio de PS (Essentials: HP_BAR_CHANGE_TIME = 1 s).
@export var hp_min_time := 0.25
@export var hp_max_time := 1.0
## Al debilitarse, el cuadro se desvanece en este tiempo.
@export var hide_time := 0.25

@onready var _name: Label = %NameLabel
@onready var _bar: ProgressBar = %HpBar
@onready var _hp: Label = %HpLabel
var _fill: StyleBoxFlat
var _info: Dictionary = {}
## PS que se ven ahora (cambia durante animate_hp).
var shown_hp := 0.0
var _tween: Tween


## info: {name, level, status ("PAR"...), hp, max}. Vacío = se oculta.
func setup(info: Dictionary) -> void:
	if not is_node_ready():
		await ready
	if _tween != null and _tween.is_valid():
		_tween.kill()
	visible = not info.is_empty()
	modulate.a = 1.0
	_info = info.duplicate()
	if info.is_empty():
		return
	_name.text = name_format % [info.get("name", "?"), int(info.get("level", 1)), info.get("status", "")]
	set_mechanic_icon(info.get("icon", null))
	set_tera(info.get("tera", ""))
	_draw_hp(float(info.get("hp", 0)))


## Cambia el nombre/estado sin tocar la barra.
func set_status(status: String) -> void:
	if _info.is_empty():
		return
	_info["status"] = status
	_name.text = name_format % [_info.get("name", "?"), int(_info.get("level", 1)), status]


## La barra baja (o sube) poco a poco hasta `hp`. Devuelve el Tween para esperarlo.
func animate_hp(hp: float, max_hp: float = -1.0) -> Tween:
	if _tween != null and _tween.is_valid():
		_tween.kill()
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


## Icono de mecánica junto al nombre (Mega, Primigenia...); null lo quita.
func set_mechanic_icon(tex: Texture2D) -> void:
	var icon: TextureRect = %MechanicIcon
	icon.texture = tex
	icon.visible = tex != null


## Tipo Tera junto al nombre ("" lo quita).
func set_tera(type_name: String) -> void:
	var l: Label = %TeraLabel
	l.text = "TERA %s" % type_name.to_upper()
	l.visible = not type_name.is_empty()


## Se desvanece (al debilitarse). Devuelve el Tween.
func hide_box() -> Tween:
	if not is_inside_tree() or not visible:
		visible = false
		return null
	if _tween != null and _tween.is_valid():
		_tween.kill()
	# En _tween: si llega otro Pokémon (setup) antes de acabar, se cancela.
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
	_bar.value = ratio
	if _fill == null:
		var base := _bar.get_theme_stylebox("fill")
		_fill = (base.duplicate() if base is StyleBoxFlat else StyleBoxFlat.new()) as StyleBoxFlat
		_bar.add_theme_stylebox_override("fill", _fill)
	_fill.bg_color = hp_high if ratio > 0.5 else (hp_mid if ratio > 0.2 else hp_low)
	_hp.text = (hp_format % [roundi(hp), int(mx)]) if show_hp_numbers else ("%d%%" % roundi(ratio * 100.0))
