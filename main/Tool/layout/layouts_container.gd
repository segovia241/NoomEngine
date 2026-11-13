extends ScrollContainer
class_name layouts_container_control
@export var layout_button_scene: PackedScene
@onready var container: VBoxContainer = $VBoxContainer


func set_layouts(data_layouts: Array[layout_entity]) -> Array[button_layout_option]:
	var buttons: Array[button_layout_option] = []

	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()

	for layout_data in data_layouts:
		var button: button_layout_option = layout_button_scene.instantiate()
		container.add_child(button)

		button.set_layout(layout_data)
		buttons.append(button)

	return buttons

func add_layout(layout_data: layout_entity) -> button_layout_option:
	var button: button_layout_option = layout_button_scene.instantiate()
	container.add_child(button)
	button.set_layout(layout_data)

	return button
