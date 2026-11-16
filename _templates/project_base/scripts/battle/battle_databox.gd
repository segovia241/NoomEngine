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

@onready var _name: Label = %NameLabel
@onready var _bar: ProgressBar = %HpBar
@onready var _hp: Label = %HpLabel
var _fill: StyleBoxFlat


## info: {name, level, status ("PAR"...), hp, max}. Vacío = se oculta.
func setup(info: Dictionary) -> void:
	if not is_node_ready():
		await ready
	visible = not info.is_empty()
	if info.is_empty():
		return
	_name.text = name_format % [info.get("name", "?"), int(info.get("level", 1)), info.get("status", "")]
	var mx := maxf(1.0, float(info.get("max", 1)))
	var ratio := clampf(float(info.get("hp", 0)) / mx, 0.0, 1.0)
	_bar.value = ratio
	if _fill == null:
		var base := _bar.get_theme_stylebox("fill")
		_fill = (base.duplicate() if base is StyleBoxFlat else StyleBoxFlat.new()) as StyleBoxFlat
		_bar.add_theme_stylebox_override("fill", _fill)
	_fill.bg_color = hp_high if ratio > 0.5 else (hp_mid if ratio > 0.2 else hp_low)
	_hp.text = (hp_format % [int(info.get("hp", 0)), int(mx)]) if show_hp_numbers else ("%d%%" % roundi(ratio * 100.0))
