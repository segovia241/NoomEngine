extends Control
class_name option_map_button


@onready var button_control: Button = $MarginContainer/Button
@onready var title_map: Label = $MarginContainer/Button/MarginContainer/HBoxContainer/MarginContainer/VBoxContainer/TitleMap
@onready var group: Label = $MarginContainer/Button/MarginContainer/HBoxContainer/MarginContainer/VBoxContainer/Group
@onready var location: Label = $MarginContainer/Button/MarginContainer/HBoxContainer/MarginContainer/VBoxContainer/Location
@onready var size_title: Label = $MarginContainer/Button/MarginContainer/HBoxContainer/MarginContainer/VBoxContainer/Size
@onready var texture_preview: TextureRect = $MarginContainer/Button/MarginContainer/HBoxContainer/TextureRect


var index_button: int
var map_data_ref: map_entity
signal map_selected(map_data: map_entity)


func _ready() -> void:
	button_control.toggle_mode = true
	button_control.pressed.connect(_on_button_pressed)


func _on_button_pressed() -> void:
	map_selected.emit(map_data_ref)


func set_selected(value: bool) -> void:
	button_control.set_pressed_no_signal(value)

func render_inf_map(map_data: map_entity, index_data: int) -> void:
	if map_data == null:
		return

	map_data_ref = map_data

	title_map.text = map_data.map_name

	if map_data.group != null:
		group.text = "Group: %s" % map_data.group.group_name
	else:
		group.text = "Group: None"

	texture_preview.texture = NovaProject.load_project_texture(map_data.preview_image_path)

	if map_data.location != null:
		location.text = "Location: %s" % map_data.location.get_location_name()
	else:
		location.text = "Location: None"

	if map_data.layout != null:
		var size_map := map_data.layout.size_map

		size_title.text = "Size: %d x %d" % [
			size_map.x,
			size_map.y
		]
	else:
		size_title.text = "Size: -"
	index_button = index_data
