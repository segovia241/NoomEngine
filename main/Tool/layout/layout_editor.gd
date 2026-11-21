extends Control

@onready var layouts_container: layouts_container_control = %LayoutsContainer
@onready var board_area: board_area_control = %BoardArea
@onready var layout_board: layout_board_control = %Layout_Board
@onready var zoom_container: Control = %ZoomContainer
@onready var selection_layer_container: SelectionLayer = %SelectionLayerContainer

@onready var layers_panel: Panel = $HBoxContainer/VBoxContainer/HBoxContainer/VBoxContainer/Panel2
@onready var tile_sets_panel: Panel = $HBoxContainer/VBoxContainer/HBoxContainer/VBoxContainer/Panel3
@onready var layers_title: Label = $HBoxContainer/VBoxContainer/HBoxContainer/VBoxContainer/Panel2/MarginContainer/VBoxContainer/Label
@onready var palette_panel: Panel = $HBoxContainer/VBoxContainer/Panel

const PLUS_ICON: Texture2D = preload("res://assets/graphics/ui/plus-solid.png")

var db_layouts_data: db_layouts = db_layouts.new()
var buttons_layouts: Array[button_layout_option] = []
var current_layout: layout_entity

# Barra de herramientas
var btn_save: Button
var btn_undo: Button
var btn_redo: Button
var tool_buttons: Dictionary = {}
var btn_random: Button
var btn_grid: Button
var btn_collision: Button
var collision_opacity: HSlider
var chk_auto_save: CheckBox
var chk_focus_layer: CheckBox
var zoom_label: Label
var cell_label: Label
var status_label: Label

# Tilesets
var tile_set_paths_list: Array[String] = []
var tile_set_option: OptionButton
var tile_palette: TilePalette
var shown_tile_set_index: int = -1

var import_file_dialog: FileDialog
var import_dialog: ConfirmationDialog
var import_name_input: LineEdit
var import_tile_x: SpinBox
var import_tile_y: SpinBox
var import_source_path: String = ""

# Capas
var layer_dialog: ConfirmationDialog
var layer_name_input: LineEdit
var layer_dialog_renaming: bool = false
var delete_layer_dialog: ConfirmationDialog
var message_dialog: AcceptDialog


func _ready() -> void:
	selection_layer_container.layer_move_requested.connect(layout_board.move_layer)
	selection_layer_container.layer_selected.connect(_on_layer_selected)
	selection_layer_container.layer_delete_requested.connect(_on_layer_delete_requested)
	selection_layer_container.layer_rename_requested.connect(_on_layer_rename_requested)

	# La tarjeta de tilesets desaparece: sus acciones viven en la paleta
	tile_sets_panel.queue_free()

	layout_board.status_message.connect(_set_status)
	layout_board.dirty_changed.connect(_on_dirty_changed)
	layout_board.history_changed.connect(_on_history_changed)
	layout_board.hover_changed.connect(_on_hover_changed)
	layout_board.tile_picked.connect(_on_tile_picked)
	layout_board.selected_layer_changed.connect(_on_board_layer_changed)
	layout_board.grid_size_changed.connect(_on_grid_size_changed)

	_build_board_toolbar()
	_build_tile_set_ui()
	_build_layer_ui()
	_build_dialogs()
	_refresh_tile_sets()
	_on_history_changed()
	_on_dirty_changed(false)
	_load_layouts()


func _process(_delta: float) -> void:
	if is_visible_in_tree():
		zoom_label.text = "Zoom: %d%%" % roundi(board_area.board_controls.get_zoom() * 100.0)


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey

	if key == null or not key.pressed or key.echo or not is_visible_in_tree():
		return

	if key.ctrl_pressed:
		match key.keycode:
			KEY_S:
				layout_board.save_current_layout()
			KEY_Z:
				if key.shift_pressed:
					layout_board.redo()
				else:
					layout_board.undo()
			KEY_Y:
				layout_board.redo()
			_:
				return

		get_viewport().set_input_as_handled()
		return

	match key.keycode:
		KEY_B:
			_set_tool(layout_board_control.Tool.BRUSH)
		KEY_E:
			_set_tool(layout_board_control.Tool.ERASER)
		KEY_R:
			_set_tool(layout_board_control.Tool.RECT)
		KEY_F:
			_set_tool(layout_board_control.Tool.FILL)
		KEY_I:
			_set_tool(layout_board_control.Tool.PICKER)
		KEY_H:
			btn_grid.button_pressed = not btn_grid.button_pressed
		_:
			return

	get_viewport().set_input_as_handled()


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


func _on_btn_create_layout_layout_created(layout: layout_entity) -> void:
	db_layouts_data.database_layouts.append(layout)

	var button: button_layout_option = layouts_container.add_layout(layout)

	buttons_layouts.append(button)
	button.layout_selected_main.connect(_layout_selected)

	_layout_selected(layout)


func render_layout(layout_data: layout_entity) -> void:
	if btn_collision != null:
		btn_collision.set_pressed_no_signal(false)
	layout_board.load_layout(layout_data)
	layout_board.scale = Vector2.ONE
	board_area.board_controls._update_zoom_container()
	_fit_to_view.call_deferred()


func _fit_to_view() -> void:
	board_area.board_controls.fit_to_view()


func _on_grid_size_changed() -> void:
	board_area.board_controls._update_zoom_container()


func _on_layout_board_layers_created(layers_data_created: Array[NovaLayerData]) -> void:
	selection_layer_container._render_layers(layers_data_created)
	selection_layer_container.set_selected_index(layout_board.selected_index)
	_sync_tile_set_with_layer()


func _on_layer_selected(index: int) -> void:
	layout_board.select_layer(index)


func _on_board_layer_changed(index: int) -> void:
	selection_layer_container.set_selected_index(index)
	_sync_tile_set_with_layer()


func _set_status(text: String) -> void:
	status_label.text = text


func _show_message(text: String) -> void:
	message_dialog.dialog_text = text
	message_dialog.popup_centered()


# ---------------------------------------------------------------------------
# Barra de herramientas del tablero
# ---------------------------------------------------------------------------

func _build_board_toolbar() -> void:
	var margin: Control = board_area.get_parent()

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)

	var barra := NovaBarraHerramientas.new()
	column.add_child(barra)
	var toolbar := barra.fila

	board_area.reparent(column)

	var status_bar := HBoxContainer.new()
	status_bar.add_theme_constant_override("separation", 24)
	column.add_child(status_bar)

	cell_label = Label.new()
	cell_label.text = "Cell: -"
	cell_label.custom_minimum_size = Vector2(130, 0)
	cell_label.theme_type_variation = NovaEstilo.TEXTO_SECUNDARIO
	status_bar.add_child(cell_label)

	zoom_label = Label.new()
	zoom_label.text = "Zoom: 100%"
	zoom_label.custom_minimum_size = Vector2(110, 0)
	zoom_label.theme_type_variation = NovaEstilo.TEXTO_SECUNDARIO
	status_bar.add_child(zoom_label)

	status_label = Label.new()
	status_label.theme_type_variation = NovaEstilo.TEXTO_ESTADO
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.clip_text = true
	status_bar.add_child(status_label)

	# Guardar (único botón de guardado) + historial
	btn_save = _make_button("Save", "Guardar todos los cambios del layout (Ctrl+S)", toolbar)
	btn_save.pressed.connect(layout_board.save_current_layout)

	btn_undo = _make_button("Undo", "Deshacer (Ctrl+Z)", toolbar)
	btn_undo.pressed.connect(layout_board.undo)

	btn_redo = _make_button("Redo", "Rehacer (Ctrl+Y / Ctrl+Shift+Z)", toolbar)
	btn_redo.pressed.connect(layout_board.redo)

	toolbar.add_child(VSeparator.new())

	# Herramientas
	var group := ButtonGroup.new()
	_add_tool_button(toolbar, group, "Brush", "Pincel (B): click pinta, click derecho borra", layout_board_control.Tool.BRUSH)
	_add_tool_button(toolbar, group, "Eraser", "Borrador (E)", layout_board_control.Tool.ERASER)
	_add_tool_button(toolbar, group, "Rect", "Rectángulo (R): arrastra para rellenar un área, click derecho borra", layout_board_control.Tool.RECT)
	_add_tool_button(toolbar, group, "Fill", "Relleno (F): rellena la zona conectada, click derecho la vacía", layout_board_control.Tool.FILL)
	_add_tool_button(toolbar, group, "Picker", "Cuentagotas (I): toma el tile de una celda", layout_board_control.Tool.PICKER)

	btn_random = _make_button("Random", "Si eliges varios tiles, usa uno al azar en cada celda", toolbar)
	btn_random.toggle_mode = true
	btn_random.toggled.connect(layout_board.set_random_brush)

	toolbar.add_child(VSeparator.new())

	# Vista
	btn_grid = _make_button("Grid", "Mostrar/ocultar cuadrícula (H)", toolbar)
	btn_grid.toggle_mode = true
	btn_grid.button_pressed = true
	btn_grid.toggled.connect(layout_board.set_show_grid)

	var btn_fit := _make_button("Fit", "Ajustar el mapa a la vista", toolbar)
	btn_fit.pressed.connect(board_area.board_controls.fit_to_view)

	var btn_100 := _make_button("100%", "Zoom 100%", toolbar)
	btn_100.pressed.connect(board_area.board_controls.set_zoom.bind(1.0))

	toolbar.add_child(VSeparator.new())

	# Colisiones (capa de permisos del RPG base, como en Porymap)
	btn_collision = _make_button("Collision", "Pintar colisión y elevación (capa Permissions): columna izquierda pasable, derecha bloqueado; cada fila es una elevación", toolbar)
	btn_collision.toggle_mode = true
	btn_collision.toggled.connect(_on_collision_toggled)

	collision_opacity = HSlider.new()
	collision_opacity.min_value = 0.1
	collision_opacity.max_value = 1.0
	collision_opacity.step = 0.05
	collision_opacity.value = layout_board.collision_opacity
	collision_opacity.custom_minimum_size = Vector2(80, 0)
	collision_opacity.tooltip_text = "Opacidad de la capa de colisión"
	collision_opacity.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	collision_opacity.value_changed.connect(layout_board.set_collision_opacity)
	toolbar.add_child(collision_opacity)

	toolbar.add_child(VSeparator.new())

	chk_auto_save = CheckBox.new()
	chk_auto_save.text = "Auto-save"
	chk_auto_save.tooltip_text = "Guarda automáticamente tras cada cambio"
	chk_auto_save.button_pressed = layout_board.auto_save
	chk_auto_save.toggled.connect(_on_auto_save_toggled)
	toolbar.add_child(chk_auto_save)


func _make_button(text: String, tooltip: String, parent: Control) -> Button:
	var button := Button.new()
	button.text = text
	button.tooltip_text = tooltip
	button.focus_mode = Control.FOCUS_NONE
	parent.add_child(button)
	return button


func _add_tool_button(parent: Control, group: ButtonGroup, text: String, tooltip: String, tool_id: int) -> void:
	var button := _make_button(text, tooltip, parent)
	button.toggle_mode = true
	button.button_group = group
	button.button_pressed = tool_id == layout_board_control.Tool.BRUSH
	button.pressed.connect(_set_tool.bind(tool_id))
	tool_buttons[tool_id] = button


func _set_tool(tool_id: int) -> void:
	layout_board.set_tool(tool_id as layout_board_control.Tool)
	(tool_buttons[tool_id] as Button).set_pressed_no_signal(true)


func _on_auto_save_toggled(value: bool) -> void:
	layout_board.auto_save = value

	if value:
		layout_board.save_if_dirty()


func _on_dirty_changed(is_dirty: bool) -> void:
	btn_save.text = "Save *" if is_dirty else "Save"
	btn_save.disabled = layout_board.layout_root == null and not is_dirty


func _on_history_changed() -> void:
	btn_undo.disabled = not layout_board.can_undo()
	btn_redo.disabled = not layout_board.can_redo()


func _on_hover_changed(cell: Vector2i, valid: bool) -> void:
	cell_label.text = "Cell: %d, %d" % [cell.x, cell.y] if valid else "Cell: -"


func _on_tile_picked(tile_set_path: String, coords: Vector2i) -> void:
	var index: int = tile_set_paths_list.find(tile_set_path)

	if index < 0:
		return

	_show_tile_set(index)
	tile_palette.select_cell(coords)
	_set_tool(layout_board_control.Tool.BRUSH)


# ---------------------------------------------------------------------------
# Tilesets: importar atlas PNG -> TileSet, paleta
# ---------------------------------------------------------------------------

func _wrap_panel(panel: Panel) -> VBoxContainer:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 12)

	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	margin.add_child(box)
	return box


func _build_tile_set_ui() -> void:
	var palette_box := _wrap_panel(palette_panel)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	palette_box.add_child(header)

	var palette_title := Label.new()
	palette_title.text = "Tileset"
	palette_title.tooltip_text = "Click o arrastra sobre la paleta para elegir uno o varios tiles"
	header.add_child(palette_title)

	# Cambiar el tileset aquí también cambia el de la capa activa
	tile_set_option = OptionButton.new()
	tile_set_option.custom_minimum_size = Vector2(240, 0)
	tile_set_option.tooltip_text = "Tileset de la capa activa"
	tile_set_option.item_selected.connect(_on_tile_set_option_changed)
	header.add_child(tile_set_option)

	var btn_import := _make_button("Import atlas (PNG)...", "Crea un TileSet a partir de un atlas PNG", header)
	btn_import.pressed.connect(_on_import_pressed)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)

	var zoom_text := Label.new()
	zoom_text.text = "Zoom"
	header.add_child(zoom_text)

	var zoom_slider := HSlider.new()
	zoom_slider.min_value = 1.0
	zoom_slider.max_value = 4.0
	zoom_slider.step = 0.5
	zoom_slider.value = 2.0
	zoom_slider.custom_minimum_size = Vector2(160, 0)
	header.add_child(zoom_slider)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	palette_box.add_child(scroll)

	tile_palette = TilePalette.new()
	tile_palette.selection_changed.connect(_on_palette_selection_changed)
	scroll.add_child(tile_palette)
	zoom_slider.value_changed.connect(tile_palette.set_zoom)


func _build_dialogs() -> void:
	import_file_dialog = FileDialog.new()
	import_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	import_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	import_file_dialog.use_native_dialog = true
	import_file_dialog.title = "Seleccionar atlas"
	import_file_dialog.add_filter("*.png", "PNG")
	import_file_dialog.file_selected.connect(_on_import_file_selected)
	add_child(import_file_dialog)

	import_dialog = ConfirmationDialog.new()
	import_dialog.title = "Nuevo tileset"
	import_dialog.ok_button_text = "Crear tileset"

	var form := VBoxContainer.new()
	import_dialog.add_child(form)

	import_name_input = LineEdit.new()
	form.add_child(_labeled("Nombre", import_name_input))

	import_tile_x = SpinBox.new()
	import_tile_x.min_value = 1
	import_tile_x.max_value = 512
	import_tile_x.value = 16
	form.add_child(_labeled("Tile ancho", import_tile_x))

	import_tile_y = SpinBox.new()
	import_tile_y.min_value = 1
	import_tile_y.max_value = 512
	import_tile_y.value = 16
	form.add_child(_labeled("Tile alto", import_tile_y))

	import_dialog.confirmed.connect(_on_import_confirmed)
	add_child(import_dialog)

	layer_dialog = ConfirmationDialog.new()
	layer_name_input = LineEdit.new()
	layer_dialog.add_child(layer_name_input)
	layer_dialog.confirmed.connect(_on_layer_dialog_confirmed)
	add_child(layer_dialog)

	delete_layer_dialog = ConfirmationDialog.new()
	delete_layer_dialog.title = "Eliminar capa"
	delete_layer_dialog.ok_button_text = "Eliminar"
	delete_layer_dialog.confirmed.connect(layout_board.delete_selected_layer)
	add_child(delete_layer_dialog)

	message_dialog = AcceptDialog.new()
	add_child(message_dialog)


func _labeled(text: String, control: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = text
	label.custom_minimum_size = Vector2(110, 0)
	row.add_child(label)
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(control)
	return row


func _on_collision_toggled(on: bool) -> void:
	var error_text: String = layout_board.set_collision_mode(on)

	if not error_text.is_empty():
		btn_collision.set_pressed_no_signal(false)
		_show_message(error_text)
		return

	if on:
		_refresh_tile_sets(layout_board_control.PERMISSIONS_TILE_SET)
		_set_status("Modo colisión: elige pasable/bloqueado y elevación en la paleta.")
	else:
		_sync_tile_set_with_layer()
		_set_status("")


func _refresh_tile_sets(select_path: String = "", apply_to_layer: bool = false) -> void:
	tile_set_paths_list = TilesetImporter.list_tile_sets()
	tile_set_option.clear()

	for path in tile_set_paths_list:
		tile_set_option.add_item(path.get_file().get_basename())

	if tile_set_paths_list.is_empty():
		tile_palette.set_atlas(null, Vector2i(16, 16))
		return

	_show_tile_set(maxi(0, tile_set_paths_list.find(select_path)), true)

	if apply_to_layer:
		_apply_option_to_layer()


## Muestra un tileset en el selector y la paleta sin tocar la capa.
func _show_tile_set(index: int, force: bool = false) -> void:
	if index < 0 or index >= tile_set_paths_list.size():
		return

	tile_set_option.select(index)

	if index == shown_tile_set_index and not force:
		return

	shown_tile_set_index = index

	var tile_set: TileSet = TileSetCache.get_tile_set(tile_set_paths_list[index])
	var atlas := tile_set.get_source(0) as TileSetAtlasSource if tile_set != null else null

	if atlas == null:
		tile_palette.set_atlas(null, Vector2i(16, 16))
		_set_status("No se pudo cargar el tileset.")
		return

	tile_palette.set_atlas(atlas.texture, atlas.texture_region_size)


## El usuario cambió el selector: se actualiza el tileset de la capa activa.
func _on_tile_set_option_changed(index: int) -> void:
	_show_tile_set(index)
	_apply_option_to_layer()


func _apply_option_to_layer() -> void:
	var index: int = tile_set_option.selected

	if index < 0 or index >= tile_set_paths_list.size():
		return

	if layout_board.get_selected_layer() == null:
		return

	layout_board.apply_tile_set_to_selected(tile_set_paths_list[index])


## Al cambiar de capa activa, el selector muestra el tileset que lleva.
func _sync_tile_set_with_layer() -> void:
	var layer_data := layout_board.get_selected_layer()

	if layer_data == null or layer_data.tile_set_path.is_empty():
		return

	var index: int = tile_set_paths_list.find(layer_data.tile_set_path)

	if index >= 0:
		_show_tile_set(index)


func _on_palette_selection_changed(tiles: Array) -> void:
	var index: int = tile_set_option.selected

	if index < 0 or index >= tile_set_paths_list.size():
		return

	layout_board.set_brush(
		tile_set_paths_list[index],
		tiles,
		tile_palette.texture,
		tile_palette.tile_size
	)

	# Elegir un tile en la paleta vuelve a una herramienta de dibujo
	if layout_board.tool == layout_board_control.Tool.ERASER or layout_board.tool == layout_board_control.Tool.PICKER:
		_set_tool(layout_board_control.Tool.BRUSH)


func _on_import_pressed() -> void:
	if NovaProject.path_project.is_empty():
		_show_message("No hay un proyecto abierto.")
		return

	import_file_dialog.current_dir = NovaProject.path_project
	import_file_dialog.popup_centered(Vector2i(900, 600))


func _on_import_file_selected(path: String) -> void:
	import_source_path = path
	import_name_input.text = path.get_file().get_basename()

	var image := Image.load_from_file(path)
	var size_text: String = "" if image == null else " (%d x %d px)" % [image.get_width(), image.get_height()]
	import_dialog.title = "Nuevo tileset" + size_text
	import_dialog.popup_centered(Vector2i(420, 180))


func _on_import_confirmed() -> void:
	var tile_set_name: String = import_name_input.text.strip_edges()

	if tile_set_name.is_empty() or "/" in tile_set_name or "\\" in tile_set_name:
		_show_message("Nombre de tileset no válido.")
		return

	if TilesetImporter.tile_set_exists(tile_set_name):
		_show_message("Ya existe un tileset llamado '%s'." % tile_set_name)
		return

	var result: String = TilesetImporter.import_atlas(
		import_source_path,
		tile_set_name,
		Vector2i(int(import_tile_x.value), int(import_tile_y.value))
	)

	if result.is_empty():
		_show_message(
			TilesetImporter.last_error if not TilesetImporter.last_error.is_empty()
			else "No se pudo crear el tileset. Revisa el tamaño del tile y el PNG."
		)
		return

	_refresh_tile_sets(result, true)
	_set_status("Tileset '%s' creado." % tile_set_name)


# ---------------------------------------------------------------------------
# Capas
# ---------------------------------------------------------------------------

func _build_layer_ui() -> void:
	var layers_box: VBoxContainer = selection_layer_container.get_parent() as VBoxContainer

	# Encabezado de la tarjeta: título a la izquierda y "+" a la derecha
	var header := HBoxContainer.new()
	layers_box.add_child(header)
	layers_box.move_child(header, 0)

	layers_title.reparent(header)
	layers_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var btn_add := Button.new()
	btn_add.icon = PLUS_ICON
	btn_add.expand_icon = true
	btn_add.theme_type_variation = NovaEstilo.BOTON_ICONO
	btn_add.custom_minimum_size = Vector2(36, 36)
	btn_add.tooltip_text = "Nueva capa"
	btn_add.focus_mode = Control.FOCUS_NONE
	btn_add.pressed.connect(_on_add_layer_pressed)
	header.add_child(btn_add)

	chk_focus_layer = CheckBox.new()
	chk_focus_layer.text = "Focus active layer"
	chk_focus_layer.tooltip_text = "Atenúa las demás capas"
	chk_focus_layer.toggled.connect(layout_board.set_focus_active_layer)
	layers_box.add_child(chk_focus_layer)


func _on_add_layer_pressed() -> void:
	layer_dialog_renaming = false
	layer_dialog.title = "Nueva capa"
	layer_name_input.text = "Layer%d" % (layout_board.layers_data.size() + 1)
	layer_dialog.popup_centered(Vector2i(320, 100))


func _on_layer_rename_requested(index: int) -> void:
	layout_board.select_layer(index)
	_on_rename_layer_pressed()


func _on_layer_delete_requested(index: int) -> void:
	layout_board.select_layer(index)
	_on_delete_layer_pressed()


func _on_rename_layer_pressed() -> void:
	var layer_data := layout_board.get_selected_layer()

	if layer_data == null:
		_set_status("Selecciona una capa primero.")
		return

	layer_dialog_renaming = true
	layer_dialog.title = "Renombrar capa"
	layer_name_input.text = layer_data.name_layer
	layer_dialog.popup_centered(Vector2i(320, 100))


func _on_layer_dialog_confirmed() -> void:
	var error_text: String

	if layer_dialog_renaming:
		error_text = layout_board.rename_selected_layer(layer_name_input.text)
	else:
		error_text = layout_board.add_layer(layer_name_input.text)

	if not error_text.is_empty():
		_show_message(error_text)


func _on_delete_layer_pressed() -> void:
	var layer_data := layout_board.get_selected_layer()

	if layer_data == null:
		_set_status("Selecciona una capa primero.")
		return

	delete_layer_dialog.dialog_text = "¿Eliminar la capa '%s' y todos sus tiles?" % layer_data.name_layer
	delete_layer_dialog.popup_centered()
