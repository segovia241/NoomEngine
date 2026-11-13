extends Control
class_name tool_region

@onready var list_region_control: ItemList = %ListRegionControl
@onready var region_name_input: LineEdit = %RegionNameInput
@onready var region_name_display_input: LineEdit = %RegionNameDisplayInput
@onready var region_description_input: LineEdit = %RegionDescriptionInput
@onready var item_location_list: ItemList = %ItemLocationList
@onready var item_group_list: ItemList = %ItemGroupList

var database_region: db_region = db_region.new()


func _ready() -> void:
	_load_regions()

	_render_regions()

	if list_region_control.get_item_count() > 0:
		list_region_control.select(0)
		_render_selected_region(0)


func _load_regions() -> void:
	var resources: Array[Resource] = NovaProject.load_resources_from_folder(NovaProject.PATH_REGION)
	var regions: Array[region_entity] = []

	for resource: Resource in resources:
		if resource is region_entity:
			regions.append(resource)

	database_region.database_region = regions


func _render_regions() -> void:
	list_region_control.clear()

	for region: region_entity in database_region.database_region:
		list_region_control.add_item(region.get_region_name())


func _render_selected_region(index: int) -> void:
	if index < 0 or index >= database_region.database_region.size():
		return

	var region_selected: region_entity = database_region.database_region[index]

	region_name_input.text = region_selected.get_region_name()
	region_name_display_input.text = region_selected.get_region_display_name()
	region_description_input.text = region_selected.get_region_description()

	item_location_list.clear()
	item_group_list.clear()

	# Renderizar locations
	var locations: Array[location_entity] = region_selected.get_locations()

	for location: location_entity in locations:
		if location == null:
			continue

		item_location_list.add_item(location.get_location_name())

	var groups: Array[group_map_entity] = region_selected.get_groups()

	for group: group_map_entity in groups:
		if group == null:
			continue

		item_group_list.add_item(group.get_group_name())

func _save_selected_region() -> void:
	var selected_items: PackedInt32Array = list_region_control.get_selected_items()

	if selected_items.is_empty():
		return

	var index: int = selected_items[0]

	if index < 0 or index >= database_region.database_region.size():
		return

	var region_selected: region_entity = database_region.database_region[index]

	region_selected.set_region_name(region_name_input.text)
	region_selected.set_region_display_name(region_name_display_input.text)
	region_selected.set_region_description(region_description_input.text)

	var resource_path: String = region_selected.resource_path

	if resource_path.is_empty():
		push_error("La región no tiene resource_path")
		return

	var error: Error = ResourceSaver.save(region_selected, resource_path)

	if error != OK:
		push_error("Error guardando región: " + str(error))
		return

	list_region_control.set_item_text(
		index,
		region_selected.get_region_name()
	)

	print("Región guardada en: ", resource_path)


func _on_btn_create_region_pressed() -> void:
	var file_dialog := FileDialog.new()

	file_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog.use_native_dialog = true
	file_dialog.title = "Guardar nueva región"

	file_dialog.current_dir = NovaProject.get_path_region()
	file_dialog.current_file = "REGION_NAME.tres"

	file_dialog.add_filter(
		"*.tres",
		"Godot Resource"
	)

	add_child(file_dialog)

	file_dialog.file_selected.connect(
		func(path: String) -> void:
			_create_or_replace_region(path)

			if is_instance_valid(file_dialog):
				file_dialog.queue_free()
	)

	file_dialog.canceled.connect(
		func() -> void:
			if is_instance_valid(file_dialog):
				file_dialog.queue_free()
	)

	file_dialog.popup_centered()


func _create_or_replace_region(path: String) -> void:
	var new_region: region_entity = region_entity.new()

	var file_name: String = path.get_file().get_basename()

	new_region.set_region_name(file_name)
	new_region.set_region_display_name("New Region")
	new_region.set_region_description("")
	new_region.resource_path = path
	var error: Error = ResourceSaver.save(new_region, path)

	if error != OK:
		push_error(
			"Error creando región: "
			+ str(error)
			+ " | "
			+ path
		)
		return

	var region_index: int = _find_region_by_path(path)

	if region_index >= 0:
		database_region.database_region[region_index] = new_region
	else:
		database_region.database_region.append(new_region)
		region_index = database_region.database_region.size() - 1

	_render_regions()

	list_region_control.select(region_index)
	_render_selected_region(region_index)

	print("Región creada/reemplazada en: ", path)


func _find_region_by_path(path: String) -> int:
	for i: int in range(database_region.database_region.size()):
		var region: region_entity = database_region.database_region[i]

		if region.resource_path == path:
			return i

	return -1


func _on_list_region_control_item_selected(index: int) -> void:
	_render_selected_region(index)


func _on_btn_save_region_pressed() -> void:
	_save_selected_region()

func _add_location(location: location_entity) -> void:
	if location == null:
		return

	var selected_items: PackedInt32Array = list_region_control.get_selected_items()

	if selected_items.is_empty():
		return

	var index: int = selected_items[0]
	var region_selected: region_entity = database_region.database_region[index]

	region_selected.add_location(location)

	var error: Error = ResourceSaver.save(
		region_selected,
		region_selected.resource_path
	)

	if error != OK:
		push_error("Error guardando location: " + str(error))
		return

	_render_selected_region(index)


func _add_group(group: group_map_entity) -> void:
	if group == null:
		return

	var selected_items: PackedInt32Array = list_region_control.get_selected_items()

	if selected_items.is_empty():
		return

	var index: int = selected_items[0]
	var region_selected: region_entity = database_region.database_region[index]

	region_selected.add_group(group)

	var error: Error = ResourceSaver.save(
		region_selected,
		region_selected.resource_path
	)

	if error != OK:
		push_error("Error guardando group: " + str(error))
		return

	_render_selected_region(index)
