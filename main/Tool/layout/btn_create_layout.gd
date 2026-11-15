extends Button

signal layout_created(layout: layout_entity)

@onready var confirmation_dialog: ConfirmationDialog = $ConfirmationDialog
@onready var accept_dialog: AcceptDialog = $AcceptDialog
@onready var txt_layout_name: LineEdit = %TxtLayoutName
@onready var dimension_x: SpinBox = %DimensionX
@onready var dimension_y: SpinBox = %DimensionY


func _on_btn_create_layout_pressed(layout_name: String) -> void:
	var path: String = NovaProject.get_path_layout() \
		.path_join(layout_name + ".tres")

	_create_or_replace_layout(path)

func _create_or_replace_layout(path: String) -> void:
	var file_name: String = path.get_file().get_basename()
	var scene_path: String = create_layout_scene(file_name)

	if scene_path.is_empty():
		return

	var new_layout: layout_entity = layout_entity.new()

	new_layout.set_layout_name(file_name)
	new_layout.set_size_map(Vector2i(
		int(dimension_x.value),
		int(dimension_y.value)
	))
	new_layout.set_scene_path(NovaProject.to_resource_path(scene_path)) 

	var error: Error = ResourceSaver.save(new_layout, path)

	if error != OK:
		return

	layout_created.emit(new_layout)

func resource_exists(file_name: String) -> bool:
	return NovaProject.layout_exists(file_name) \
		or NovaProject.layout_scene_folder_exists(file_name)

func open_confirmation_dialog() -> void:
	txt_layout_name.text = "LAYOUT_NAME"
	dimension_x.value = 20
	dimension_y.value = 20
	confirmation_dialog.popup_centered()


func _on_confirmation_dialog_confirmed() -> void:
	var layout_name: String = txt_layout_name.text.strip_edges()

	if layout_name.is_empty():
		accept_dialog.dialog_text = "El nombre del layout no puede estar vacío."
		accept_dialog.popup_centered()
		return

	var invalid_chars := ["\\", "/", ":", "*", "?", "\"", "<", ">", "|"]

	for character in invalid_chars:
		if character in layout_name:
			accept_dialog.dialog_text = "El nombre del layout contiene caracteres no permitidos:\n\\ / : * ? \" < > |"
			accept_dialog.popup_centered()
			return

	if layout_name == "." or layout_name == "..":
		accept_dialog.dialog_text = "El nombre del layout no es válido."
		accept_dialog.popup_centered()
		return

	if resource_exists(layout_name):
		accept_dialog.dialog_text = "Ya existe un layout con el nombre '%s'.\nPor favor, utiliza otro nombre." % layout_name
		accept_dialog.popup_centered()
		return

	_on_btn_create_layout_pressed(layout_name)






#--------------------------------------------------
func create_layout_scene(layout_name: String) -> String:
	var folder_path: String = NovaProject.get_path_layout_scene() \
		.path_join(layout_name)

	var error: Error = DirAccess.make_dir_recursive_absolute(folder_path)

	if error != OK:
		return ""

	var scene_path: String = folder_path.path_join(layout_name + ".tscn")

	# La raíz es un RpgMap (addons/nova_rpg): el layout ya es un mapa jugable con el
	# movimiento y las colisiones del RPG base. Mismo script (y UID) en Nova y en el proyecto.
	var root: Node2D = RpgMap.new()
	root.name = layout_name

	var packed_scene: PackedScene = PackedScene.new()
	error = packed_scene.pack(root)

	if error == OK:
		error = ResourceSaver.save(packed_scene, scene_path)

	root.free()

	if error != OK:
		return ""

	return scene_path
