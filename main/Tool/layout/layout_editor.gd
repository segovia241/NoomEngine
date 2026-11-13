extends Control

@onready var layouts_container: layouts_container_control = %LayoutsContainer
@onready var board_area: board_area_control = %BoardArea
@onready var layout_board: layout_board_control = %Layout_Board
@onready var zoom_container: Control = %ZoomContainer
@onready var selection_layer_container: SelectionLayer = %SelectionLayerContainer

var db_layouts_data: db_layouts = db_layouts.new()
var buttons_layouts: Array[button_layout_option] = []
var current_layout: layout_entity


func _ready() -> void:
	_load_layouts()


func _load_layouts() -> void:
	var resources: Array[Resource] = NovaProject.load_resources_from_folder(
		NovaProject.PATH_LAYOUT
	)

	var layouts: Array[layout_entity] = []

	for resource: Resource in resources:
		if resource is layout_entity:
			layouts.append(resource)

	db_layouts_data.database_layouts = layouts

	buttons_layouts = layouts_container.set_layouts(
		db_layouts_data.database_layouts
	)

	for button in buttons_layouts:
		button.layout_selected_main.connect(_layout_selected)


func _layout_selected(layout_selected: layout_entity) -> void:
	for button: button_layout_option in buttons_layouts:
		button.main_button_layout.button_pressed = (
			button.layout_object == layout_selected
		)

	if layout_selected == current_layout:
		return

	current_layout = layout_selected
	_select_layout_to_edit(layout_selected)


func _select_layout_to_edit(layout_data: layout_entity) -> void:
	render_layout(layout_data)
	
	print(
		"Layout seleccionado para editar: ",
		layout_data.layout_name
	)


func _on_btn_create_layout_layout_created(layout: layout_entity) -> void:
	db_layouts_data.database_layouts.append(layout)

	var button: button_layout_option = layouts_container.add_layout(layout)

	buttons_layouts.append(button)
	button.layout_selected_main.connect(_layout_selected)

	_layout_selected(layout)


func render_layout(layout_data: layout_entity) -> void:
	layout_board.load_layout(layout_data)
	_setup_layout_size(layout_data)
	board_area.board_controls._update_zoom_container()


func _setup_layout_size(layout_data: layout_entity) -> void:
	var tile_size := Vector2i(16, 16)
	var map_size: Vector2i = layout_data.get_size_map()

	var pixel_size := Vector2(
		map_size.x * tile_size.x,
		map_size.y * tile_size.y
	)

	layout_board.custom_minimum_size = pixel_size
	layout_board.size = pixel_size
	layout_board.scale = Vector2.ONE


func _on_layout_board_layers_created(layers_data_created: Array[NovaLayerData]) -> void:
	selection_layer_container._render_layers(layers_data_created)
	pass # Replace with function body.
