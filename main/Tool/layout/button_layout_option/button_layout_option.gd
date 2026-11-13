extends Control
class_name button_layout_option
@export var layout_object:layout_entity = layout_entity.new()
signal layout_selected_main(layout_object:layout_entity)
@onready var preview_map: TextureRect = %PreviewMap
@onready var layout_name: Label = %LayoutName
@onready var layout_size: Label = %LayoutSize
@onready var main_button_layout: Button = $MainButtonLayout

func set_layout(layout_data: layout_entity) -> void:
	# Preview map
	var texture_preview: TextureRect = TextureRect.new()
	layout_object = layout_data
	preview_map = texture_preview
	layout_name.text = layout_object.layout_name
	layout_name.tooltip_text = layout_object.layout_name
	layout_size.text = "Size: " + str(layout_object.get_map_width()) + " x " + str(layout_object.get_map_height())

	# preview_map.texture = NovaProject.load_project_texture(layout_object.tex)

func _on_pressed() -> void:
	if(layout_object is layout_entity):
		layout_selected_main.emit(layout_object)
	pass
