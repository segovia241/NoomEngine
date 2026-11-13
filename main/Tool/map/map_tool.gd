extends Control
class_name map_tool

@onready var maps_container: VBoxContainer = %MapsContainer
@onready var btn_create_map: Button = %BtnCreateMap
@onready var btn_delete_map: Button = %BtnDeleteMap
@onready var search_maps: LineEdit = %SearchMaps
@onready var detail_container: Control = %Control

var db_maps_data: db_maps = db_maps.new()
var buttons_maps: Array[option_map_button] = []
var current_map: map_entity

var regions: Array[region_entity] = []
var layouts: Array[layout_entity] = []
var groups: Array[group_map_entity] = []
var locations: Array[location_entity] = []

# Detail form
var name_input: LineEdit
var region_option: OptionButton
var layout_option: OptionButton
var group_option: OptionButton
var location_option: OptionButton
var preview_label: Label
var preview_rect: TextureRect
var form_root: VBoxContainer

var create_dialog: ConfirmationDialog
var create_name_input: LineEdit
var delete_dialog: ConfirmationDialog
var message_dialog: AcceptDialog


func _ready() -> void:
	btn_delete_map.show()
	search_maps.show()
	btn_create_map.pressed.connect(_on_create_pressed)
	btn_delete_map.pressed.connect(_on_delete_pressed)
	search_maps.text_changed.connect(_on_search_changed)

	_build_form()
	_build_dialogs()
	reload()


func reload() -> void:
	_load_maps()
	_load_references()
	_refresh_references_options()
	_render_maps()

	if current_map != null and db_maps_data.database_maps.has(current_map):
		_select_map(current_map)
	elif not db_maps_data.database_maps.is_empty():
		_select_map(db_maps_data.database_maps[0])
	else:
		_select_map(null)


# ---------------------------------------------------------------------------
# Carga de datos
# ---------------------------------------------------------------------------

func _load_maps() -> void:
	var resources: Array[Resource] = NovaProject.load_resources_from_folder(NovaProject.PATH_MAP)
	var maps: Array[map_entity] = []

	for resource: Resource in resources:
		if resource is map_entity:
			maps.append(resource)

	db_maps_data.database_maps = maps


func _load_references() -> void:
	regions = []
	layouts = []
	groups = []
	locations = []

	for r: Resource in NovaProject.load_resources_from_folder(NovaProject.PATH_REGION):
		if r is region_entity:
			regions.append(r)

	for r: Resource in NovaProject.load_resources_from_folder(NovaProject.PATH_LAYOUT):
		if r is layout_entity:
			layouts.append(r)

	for r: Resource in NovaProject.load_resources_from_folder(NovaProject.PATH_GROUP):
		if r is group_map_entity:
			groups.append(r)

	for r: Resource in NovaProject.load_resources_from_folder(NovaProject.PATH_LOCATION):
		if r is location_entity:
			locations.append(r)


# ---------------------------------------------------------------------------
# Lista
# ---------------------------------------------------------------------------

func _render_maps() -> void:
	var filter: String = search_maps.text.strip_edges().to_lower()
	var filtered: Array[map_entity] = []

	for m: map_entity in db_maps_data.database_maps:
		if filter.is_empty() or m.get_map_name().to_lower().contains(filter):
			filtered.append(m)

	buttons_maps = maps_container.build_map_options(filtered)

	for button: option_map_button in buttons_maps:
		button.map_selected.connect(_select_map)
		button.set_selected(button.map_data_ref == current_map)


func _on_search_changed(_text: String) -> void:
	_render_maps()


func _select_map(map_data: map_entity) -> void:
	current_map = map_data

	for button: option_map_button in buttons_maps:
		button.set_selected(button.map_data_ref == current_map)

	form_root.visible = current_map != null
	btn_delete_map.disabled = current_map == null

	if current_map == null:
		return

	name_input.text = current_map.get_map_name()
	_select_in_option(region_option, regions.find(current_map.get_region()))
	_select_in_option(layout_option, layouts.find(current_map.get_layout()))
	_select_in_option(group_option, groups.find(current_map.get_group()))
	_select_in_option(location_option, locations.find(current_map.get_location()))
	_update_preview()


func _select_in_option(option: OptionButton, index: int) -> void:
	# El item 0 siempre es "None"
	option.select(index + 1 if index >= 0 else 0)


func _find_resource_by_option(option: OptionButton, array: Array) -> Resource:
	var index: int = option.selected - 1

	if index < 0 or index >= array.size():
		return null

	return array[index]


# ---------------------------------------------------------------------------
# Formulario de detalle (se construye por código)
# ---------------------------------------------------------------------------

func _build_form() -> void:
	form_root = VBoxContainer.new()
	form_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	form_root.add_theme_constant_override("separation", 12)
	detail_container.add_child(form_root)

	var title := Label.new()
	title.text = "Map properties"
	title.add_theme_font_size_override("font_size", 32)
	form_root.add_child(title)

	name_input = LineEdit.new()
	name_input.placeholder_text = "Map name"
	_add_row("Name", name_input)

	region_option = OptionButton.new()
	_add_row("Region", region_option)

	layout_option = OptionButton.new()
	_add_row("Layout", layout_option)

	group_option = OptionButton.new()
	_add_row("Group", group_option)

	location_option = OptionButton.new()
	_add_row("Location", location_option)

	var preview_row := HBoxContainer.new()
	preview_row.add_theme_constant_override("separation", 8)
	preview_label = Label.new()
	preview_label.text = "-"
	preview_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_label.clip_text = true
	var btn_preview := Button.new()
	btn_preview.text = "Choose preview..."
	btn_preview.pressed.connect(_on_choose_preview_pressed)
	preview_row.add_child(preview_label)
	preview_row.add_child(btn_preview)
	_add_row("Preview", preview_row)

	preview_rect = TextureRect.new()
	preview_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview_rect.custom_minimum_size = Vector2(0, 220)
	preview_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	form_root.add_child(preview_rect)

	var btn_save := Button.new()
	btn_save.text = "Save map"
	btn_save.custom_minimum_size = Vector2(0, 44)
	btn_save.pressed.connect(_on_save_pressed)
	form_root.add_child(btn_save)


func _add_row(label_text: String, control: Control) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)

	var label := Label.new()
	label.text = label_text
	label.custom_minimum_size = Vector2(110, 0)
	row.add_child(label)

	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(control)
	form_root.add_child(row)


func _refresh_references_options() -> void:
	_fill_option(region_option, regions, func(r: region_entity) -> String: return r.get_region_name())
	_fill_option(layout_option, layouts, func(l: layout_entity) -> String: return l.get_layout_name())
	_fill_option(group_option, groups, func(g: group_map_entity) -> String: return g.get_group_name())
	_fill_option(location_option, locations, func(l: location_entity) -> String: return l.get_location_name())


func _fill_option(option: OptionButton, items: Array, namer: Callable) -> void:
	option.clear()
	option.add_item("None")

	for item in items:
		option.add_item(namer.call(item))


func _update_preview() -> void:
	if current_map == null:
		return

	var path: String = current_map.get_preview_image_path()
	preview_label.text = path if not path.is_empty() else "-"
	preview_rect.texture = NovaProject.load_project_texture(path)


# ---------------------------------------------------------------------------
# Acciones
# ---------------------------------------------------------------------------

func _on_save_pressed() -> void:
	if current_map == null:
		return

	var new_name: String = name_input.text.strip_edges()

	if new_name.is_empty():
		_show_message("El nombre del mapa no puede estar vacío.")
		return

	current_map.set_map_name(new_name)
	current_map.set_region(_find_resource_by_option(region_option, regions) as region_entity)
	current_map.set_layout(_find_resource_by_option(layout_option, layouts) as layout_entity)
	current_map.set_group(_find_resource_by_option(group_option, groups) as group_map_entity)
	current_map.set_location(_find_resource_by_option(location_option, locations) as location_entity)

	if current_map.resource_path.is_empty():
		_show_message("El mapa no tiene resource_path.")
		return

	var error: Error = ResourceSaver.save(current_map, current_map.resource_path)

	if error != OK:
		_show_message("Error guardando mapa: %s" % error_string(error))
		return

	_render_maps()


func _on_choose_preview_pressed() -> void:
	if current_map == null:
		return

	var file_dialog := FileDialog.new()
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog.use_native_dialog = true
	file_dialog.title = "Seleccionar preview"
	file_dialog.current_dir = NovaProject.path_project
	file_dialog.add_filter("*.png, *.jpg, *.jpeg, *.webp", "Imágenes")
	add_child(file_dialog)

	file_dialog.file_selected.connect(
		func(path: String) -> void:
			var resource_path: String = NovaProject.to_resource_path(path)

			if resource_path.is_empty():
				_show_message("La imagen debe estar dentro de la carpeta del proyecto.")
			else:
				current_map.set_preview_image_path(resource_path)
				_update_preview()

			file_dialog.queue_free()
	)
	file_dialog.canceled.connect(file_dialog.queue_free)
	file_dialog.popup_centered()


func _on_create_pressed() -> void:
	create_name_input.text = "MAP_NAME"
	create_dialog.popup_centered()


func _on_create_confirmed() -> void:
	var map_name: String = create_name_input.text.strip_edges()

	if map_name.is_empty():
		_show_message("El nombre del mapa no puede estar vacío.")
		return

	for character: String in ["\\", "/", ":", "*", "?", "\"", "<", ">", "|"]:
		if character in map_name:
			_show_message("El nombre contiene caracteres no permitidos:\n\\ / : * ? \" < > |")
			return

	if map_name == "." or map_name == "..":
		_show_message("El nombre del mapa no es válido.")
		return

	if NovaProject.map_exists(map_name):
		_show_message("Ya existe un mapa con el nombre '%s'." % map_name)
		return

	DirAccess.make_dir_recursive_absolute(NovaProject.get_path_map())

	var path: String = NovaProject.get_path_map().path_join(map_name + ".tres")
	var new_map: map_entity = map_entity.new()
	new_map.set_map_name(map_name)
	new_map.resource_path = path

	var error: Error = ResourceSaver.save(new_map, path)

	if error != OK:
		_show_message("Error creando mapa: %s" % error_string(error))
		return

	db_maps_data.database_maps.append(new_map)
	current_map = new_map
	search_maps.text = ""
	_render_maps()
	_select_map(new_map)


func _on_delete_pressed() -> void:
	if current_map == null:
		return

	delete_dialog.dialog_text = "¿Eliminar el mapa '%s'?\nEsta acción no se puede deshacer." % current_map.get_map_name()
	delete_dialog.popup_centered()


func _on_delete_confirmed() -> void:
	if current_map == null:
		return

	var path: String = current_map.resource_path

	if not path.is_empty() and FileAccess.file_exists(path):
		var error: Error = DirAccess.remove_absolute(path)

		if error != OK:
			_show_message("Error eliminando mapa: %s" % error_string(error))
			return

	db_maps_data.database_maps.erase(current_map)
	current_map = null
	reload()


func _build_dialogs() -> void:
	create_dialog = ConfirmationDialog.new()
	create_dialog.title = "Nuevo mapa"
	create_dialog.ok_button_text = "Crear"
	create_name_input = LineEdit.new()
	create_dialog.add_child(create_name_input)
	create_dialog.confirmed.connect(_on_create_confirmed)
	add_child(create_dialog)

	delete_dialog = ConfirmationDialog.new()
	delete_dialog.title = "Eliminar mapa"
	delete_dialog.confirmed.connect(_on_delete_confirmed)
	add_child(delete_dialog)

	message_dialog = AcceptDialog.new()
	add_child(message_dialog)


func _show_message(text: String) -> void:
	message_dialog.dialog_text = text
	message_dialog.popup_centered()
