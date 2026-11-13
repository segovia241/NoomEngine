extends Button
signal location_created(location: location_entity)

func _on_btn_create_location_pressed() -> void:
	var file_dialog := FileDialog.new()

	file_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog.use_native_dialog = true
	file_dialog.title = "Guardar nueva location"

	file_dialog.current_dir = NovaProject.get_path_location()
	file_dialog.current_file = "LOCATION_NAME.tres"

	file_dialog.add_filter(
		"*.tres",
		"Godot Resource"
	)

	add_child(file_dialog)

	file_dialog.file_selected.connect(
		func(path: String) -> void:
			_create_or_replace_location(path)

			if is_instance_valid(file_dialog):
				file_dialog.queue_free()
	)

	file_dialog.canceled.connect(
		func() -> void:
			if is_instance_valid(file_dialog):
				file_dialog.queue_free()
	)

	file_dialog.popup_centered()

func _create_or_replace_location(path: String) -> void:
	var new_location: location_entity = location_entity.new()

	var file_name: String = path.get_file().get_basename()

	new_location.set_location_name(file_name)
	new_location.resource_path = path

	var error: Error = ResourceSaver.save(new_location, path)

	if error != OK:
		push_error(
			"Error creando ubicación: "
			+ str(error)
			+ " | "
			+ path
		)
		return

	print("Ubicación creada/reemplazada en: ", path)
	location_created.emit(new_location)
