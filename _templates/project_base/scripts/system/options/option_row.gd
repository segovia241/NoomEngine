class_name OptionRow
extends Control
## Una fila de las Opciones (scenes/system/options/option_row.tscn), con la fila de B2W2
## (pokebw2 res/graphics/config_panel; tools/rpg/build_start_menu_assets.py): el nombre en la
## parte gris y los valores en la oscura, con el elegido en un marco cian como los de
## config_panel.c. En las barras (volúmenes), la barra y el número.
##   %Frame    TextureRect de la fila (frame_normal / frame_cursor)
##   %Name     Label del nombre
##   %Choices  HBoxContainer donde se ponen los valores
##   %Slider   Control de la barra, con %Fill (ColorRect que se estira) y %Amount (Label)

@export var frame_normal: Texture2D
@export var frame_cursor: Texture2D
## Color del valor elegido y de los demás.
@export var chosen_color := Color(1, 1, 1)
@export var other_color := Color(0.55, 0.6, 0.6)
## Marco del valor elegido (como los de config_panel.c).
@export var chosen_border := Color8(98, 180, 180)
@export var chosen_fill := Color8(24, 48, 48)
@export var choice_font_size := 16

var entry: OptionEntry
var current: Variant
var selected := false
var _choice_labels: Array[Label] = []


func setup(option: OptionEntry, v: Variant) -> void:
	entry = option
	for c in %Choices.get_children():
		c.queue_free()
	_choice_labels.clear()
	var slider := entry.kind == OptionEntry.Kind.SLIDER
	%Choices.visible = not slider
	%Slider.visible = slider
	%Amount.visible = slider
	if not slider:
		for i in entry.choice_count():
			var panel := PanelContainer.new()
			var label := Label.new()
			label.add_theme_font_size_override("font_size", choice_font_size)
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			panel.add_child(label)
			%Choices.add_child(panel)
			_choice_labels.append(label)
	refresh()
	set_value(v)
	set_selected(selected)


## Vuelve a escribir los textos (al cambiar de idioma).
func refresh() -> void:
	if entry == null:
		return
	(%Name as Label).text = tr(entry.label)
	for i in _choice_labels.size():
		_choice_labels[i].text = tr(entry.choices[i])


func set_value(v: Variant) -> void:
	current = v
	if entry.kind == OptionEntry.Kind.SLIDER:
		var t := inverse_lerp(float(entry.min_value), float(entry.max_value), float(v)) if entry.max_value != entry.min_value else 0.0
		(%Fill as Control).anchor_right = clampf(t, 0.0, 1.0)
		(%Amount as Label).text = "%d%s" % [int(v), entry.suffix]
		return
	var chosen := entry.index_of(v)
	for i in _choice_labels.size():
		var on := i == chosen
		var label := _choice_labels[i]
		label.add_theme_color_override("font_color", chosen_color if on else other_color)
		var box := StyleBoxFlat.new()
		box.bg_color = chosen_fill if on else Color(0, 0, 0, 0)
		box.border_color = chosen_border if on else Color(0, 0, 0, 0)
		box.set_border_width_all(2)
		box.set_corner_radius_all(4)
		box.content_margin_left = 8
		box.content_margin_right = 8
		box.content_margin_top = 1
		box.content_margin_bottom = 1
		(label.get_parent() as PanelContainer).add_theme_stylebox_override("panel", box)


func set_selected(on: bool) -> void:
	selected = on
	if frame_normal != null:
		(%Frame as TextureRect).texture = frame_cursor if on and frame_cursor != null else frame_normal
