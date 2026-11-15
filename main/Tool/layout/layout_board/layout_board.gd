extends Control
class_name layout_board_control

enum Tool { BRUSH, ERASER, RECT, FILL, PICKER }

signal layers_created(layers_data_created: Array[NovaLayerData])
signal status_message(text: String)
signal dirty_changed(is_dirty: bool)
signal history_changed
signal hover_changed(cell: Vector2i, valid: bool)
signal tile_picked(tile_set_path: String, coords: Vector2i)
signal selected_layer_changed(index: int)
signal grid_size_changed

const DEFAULT_TILE_SIZE := Vector2i(16, 16)
const INVALID_LAYER_CHARS: Array[String] = [".", ":", "@", "/", "\"", "%", "\\"]
const EMPTY_STATE: Array = [-1, Vector2i(-1, -1), 0]
const MAX_HISTORY: int = 200
const DIMMED_ALPHA: float = 0.35
## Capa de permisos del RPG base (colisión x elevación, como Porymap); la lee RpgMap.
const PERMISSIONS_LAYER := "Permissions"
const PERMISSIONS_TILE_SET := "res://data/tilesets/permissions.tres"

@onready var container_node: Node2D = $SubViewportContainer/SubViewport/ContainerNode

var current_scene_path: String = ""
var scene_reader := LayoutSceneReader.new()

var tile_set_paths: Dictionary = {}
var tile_sets: Dictionary = {}
var layers_data: Array[NovaLayerData] = []
var layout_root: Node2D
var map_size: Vector2i = Vector2i.ZERO
var grid_tile_size: Vector2i = DEFAULT_TILE_SIZE

# Opciones de edición
var tool: Tool = Tool.BRUSH
var random_brush: bool = false
var auto_save: bool = true
var show_grid: bool = true
var focus_active_layer: bool = false
## Modo colisión: se pinta la capa de permisos, que se ve semitransparente sobre el mapa.
var collision_mode: bool = false
var collision_opacity: float = 0.5
var _selected_before_collision: int = -1

var selected_index: int = -1
var dirty: bool = false

# Pincel
var brush_tile_set_path: String = ""
var brush: Array = []  # { "offset": Vector2i, "coords": Vector2i }
var brush_size: Vector2i = Vector2i.ONE
var brush_texture: Texture2D
var brush_tile_size: Vector2i = DEFAULT_TILE_SIZE
var _brush_lookup: Dictionary = {}

# Puntero
var hover_cell: Vector2i = Vector2i(-1, -1)
var hover_valid: bool = false
var dragging: bool = false
var drag_erase: bool = false
var drag_start_cell: Vector2i = Vector2i.ZERO
var _last_cell: Vector2i = Vector2i.ZERO

# Historial
var _stroke: Dictionary = {}
var _undo_stack: Array[Array] = []
var _redo_stack: Array[Array] = []

var overlay: BoardOverlay


func _ready() -> void:
	add_to_group("nova_savable")

	# Píxeles nítidos al hacer zoom
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	overlay = BoardOverlay.new()
	overlay.board = self
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _exit_tree() -> void:
	save_if_dirty()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_if_dirty()


func _redraw_overlay() -> void:
	if overlay != null:
		overlay.queue_redraw()


# ---------------------------------------------------------------------------
# Carga
# ---------------------------------------------------------------------------

func load_layout(layout_data: layout_entity) -> void:
	clear_layout()
	current_scene_path = layout_data.get_scene_path()
	map_size = layout_data.get_size_map()

	var scene_data: Dictionary = scene_reader.read_scene(current_scene_path)

	tile_set_paths = scene_data["tile_set_paths"]
	layers_data = scene_data["layers_data"]

	_load_tile_sets()
	_create_layout()


func save_if_dirty() -> void:
	if dirty:
		save_current_layout()


func clear_layout() -> void:
	collision_mode = false
	_selected_before_collision = -1
	save_if_dirty()
	_set_dirty(false)

	tile_set_paths.clear()
	tile_sets.clear()
	layers_data.clear()
	selected_index = -1
	_stroke.clear()
	_undo_stack.clear()
	_redo_stack.clear()
	dragging = false
	hover_valid = false
	history_changed.emit()

	if layout_root != null:
		layout_root.queue_free()
		layout_root = null

	_redraw_overlay()


func _load_tile_sets() -> void:
	for tile_set_id: String in tile_set_paths:
		var tile_set: TileSet = TileSetCache.get_tile_set(tile_set_paths[tile_set_id])

		if tile_set != null:
			tile_sets[tile_set_id] = tile_set


func _create_layout() -> void:
	layout_root = Node2D.new()
	layout_root.name = "LayoutPreview"
	container_node.add_child(layout_root)

	grid_tile_size = DEFAULT_TILE_SIZE
	var grid_found: bool = false

	for layer_data: NovaLayerData in layers_data:
		var layer := TileMapLayer.new()
		layer_data.tile_map_layer = layer
		layer.name = layer_data.name_layer

		if tile_sets.has(layer_data.tile_set_id):
			layer.tile_set = tile_sets[layer_data.tile_set_id]

			if not grid_found:
				grid_tile_size = layer.tile_set.tile_size
				grid_found = true

		layout_root.add_child(layer)
		layer.owner = layout_root

		if not layer_data.tile_map_data.is_empty():
			layer.tile_map_data = layer_data.tile_map_data

	selected_index = 0 if not layers_data.is_empty() else -1
	refresh_size()
	layers_created.emit(layers_data)
	_apply_layer_focus()


## Ajusta el tamaño en píxeles del board según el tamaño del mapa y del tile.
func refresh_size() -> void:
	var pixel_size := Vector2(map_size * grid_tile_size)
	custom_minimum_size = pixel_size
	size = pixel_size
	_redraw_overlay()


func _update_grid_size() -> void:
	for layer_data: NovaLayerData in layers_data:
		if layer_data.tile_map_layer != null and layer_data.tile_map_layer.tile_set != null:
			var new_size: Vector2i = layer_data.tile_map_layer.tile_set.tile_size

			if new_size != grid_tile_size:
				grid_tile_size = new_size
				refresh_size()
				grid_size_changed.emit()

			return


# ---------------------------------------------------------------------------
# Capas
# ---------------------------------------------------------------------------

func select_layer(index: int) -> void:
	if index < 0 or index >= layers_data.size():
		return

	selected_index = index
	_apply_layer_focus()
	selected_layer_changed.emit(index)


func get_selected_layer() -> NovaLayerData:
	if selected_index < 0 or selected_index >= layers_data.size():
		return null

	return layers_data[selected_index]


func set_focus_active_layer(value: bool) -> void:
	focus_active_layer = value
	_apply_layer_focus()


func _apply_layer_focus() -> void:
	for i in layers_data.size():
		var layer: TileMapLayer = layers_data[i].tile_map_layer

		if layer == null:
			continue

		if layers_data[i].name_layer == PERMISSIONS_LAYER:
			# Encima de todo; solo se ve en modo colisión.
			layer.z_index = 100
			layer.modulate.a = collision_opacity if collision_mode else 0.0
			continue

		var dim: bool = focus_active_layer and i != selected_index and not collision_mode
		layer.modulate.a = DIMMED_ALPHA if dim else 1.0


func find_layer(layer_name: String) -> int:
	for i in layers_data.size():
		if layers_data[i].name_layer == layer_name:
			return i
	return -1


## Activa o desactiva el modo colisión. Al activarlo crea la capa de permisos si falta y la
## selecciona; al desactivarlo vuelve a la capa que estaba activa. Devuelve "" o el error.
func set_collision_mode(on: bool) -> String:
	if layout_root == null:
		return "Selecciona un layout primero."

	var index: int = find_layer(PERMISSIONS_LAYER)

	if on:
		if not FileAccess.file_exists(NovaProject.to_absolute_path(PERMISSIONS_TILE_SET)):
			return "Falta %s en el proyecto." % PERMISSIONS_TILE_SET

		_selected_before_collision = selected_index

		if index < 0:
			var error_text: String = add_layer(PERMISSIONS_LAYER)

			if not error_text.is_empty():
				return error_text

			index = find_layer(PERMISSIONS_LAYER)
			selected_index = index
			apply_tile_set_to_selected(PERMISSIONS_TILE_SET)

		collision_mode = true
		select_layer(index)
	else:
		collision_mode = false

		if _selected_before_collision >= 0 and _selected_before_collision < layers_data.size() \
				and _selected_before_collision != index:
			select_layer(_selected_before_collision)

	_apply_layer_focus()
	return ""


func set_collision_opacity(value: float) -> void:
	collision_opacity = clampf(value, 0.0, 1.0)
	_apply_layer_focus()


func _validate_layer_name(layer_name: String, ignore: NovaLayerData = null) -> String:
	if layer_name.is_empty():
		return "El nombre de la capa no puede estar vacío."

	for character in INVALID_LAYER_CHARS:
		if character in layer_name:
			return "El nombre no puede contener: . : @ / \\ \" %"

	for existing: NovaLayerData in layers_data:
		if existing != ignore and existing.name_layer == layer_name:
			return "Ya existe una capa llamada '%s'." % layer_name

	return ""


## Crea una capa nueva. Devuelve "" si todo va bien o el mensaje de error.
func add_layer(layer_name: String) -> String:
	layer_name = layer_name.strip_edges()

	if layout_root == null:
		return "Selecciona un layout primero."

	var error_text: String = _validate_layer_name(layer_name)

	if not error_text.is_empty():
		return error_text

	var data := NovaLayerData.new()
	data.name_layer = layer_name
	data.index = layers_data.size()

	var layer := TileMapLayer.new()
	layer.name = layer_name
	data.tile_map_layer = layer

	if not layers_data.is_empty():
		layer.tile_set = layers_data[0].tile_map_layer.tile_set
		data.tile_set_path = layers_data[0].tile_set_path

	layout_root.add_child(layer)
	layer.owner = layout_root

	layers_data.append(data)
	selected_index = data.index
	layers_created.emit(layers_data)
	_apply_layer_focus()
	_commit()
	return ""


func rename_selected_layer(new_name: String) -> String:
	var layer_data := get_selected_layer()

	if layer_data == null:
		return "Selecciona una capa primero."

	new_name = new_name.strip_edges()
	var error_text: String = _validate_layer_name(new_name, layer_data)

	if not error_text.is_empty():
		return error_text

	layer_data.name_layer = new_name
	layer_data.tile_map_layer.name = new_name
	layers_created.emit(layers_data)
	_commit()
	return ""


func delete_selected_layer() -> void:
	var layer_data := get_selected_layer()

	if layer_data == null:
		return

	layers_data.remove_at(selected_index)
	layer_data.tile_map_layer.queue_free()

	for i in layers_data.size():
		layers_data[i].index = i

	_undo_stack.clear()
	_redo_stack.clear()
	_stroke.clear()
	history_changed.emit()

	selected_index = mini(selected_index, layers_data.size() - 1)
	layers_created.emit(layers_data)
	_apply_layer_focus()
	_commit()


## Mueve una capa `direction` posiciones (-1 sube en la lista, +1 baja).
func move_layer(index: int, direction: int) -> bool:
	var target: int = index + direction

	if index < 0 or index >= layers_data.size():
		return false

	if target < 0 or target >= layers_data.size():
		return false

	var moved: NovaLayerData = layers_data[index]
	layers_data.remove_at(index)
	layers_data.insert(target, moved)

	for i in layers_data.size():
		layers_data[i].index = i

		if layers_data[i].tile_map_layer != null and layout_root != null:
			layout_root.move_child(layers_data[i].tile_map_layer, i)

	if selected_index == index:
		selected_index = target
	elif selected_index == target:
		selected_index = index

	layers_created.emit(layers_data)
	_apply_layer_focus()
	_commit()
	return true


## Asigna el TileSet (ruta res://) a la capa seleccionada.
func apply_tile_set_to_selected(tile_set_path: String) -> void:
	var layer_data := get_selected_layer()

	if layer_data == null or tile_set_path.is_empty():
		return

	var tile_set: TileSet = TileSetCache.get_tile_set(tile_set_path)

	if tile_set == null:
		status_message.emit("No se pudo cargar el tileset.")
		return

	layer_data.tile_set_path = tile_set_path
	layer_data.tile_map_layer.tile_set = tile_set
	_update_grid_size()
	_commit()


# ---------------------------------------------------------------------------
# Herramientas / pincel
# ---------------------------------------------------------------------------

func set_tool(new_tool: Tool) -> void:
	tool = new_tool
	dragging = false
	_stroke.clear()
	_redraw_overlay()


func set_random_brush(value: bool) -> void:
	random_brush = value
	_redraw_overlay()


func set_show_grid(value: bool) -> void:
	show_grid = value
	_redraw_overlay()


func set_brush(tile_set_path: String, tiles: Array, texture: Texture2D = null, texture_tile_size: Vector2i = DEFAULT_TILE_SIZE) -> void:
	brush_tile_set_path = tile_set_path
	brush = tiles
	brush_texture = texture
	brush_tile_size = texture_tile_size

	brush_size = Vector2i.ONE
	_brush_lookup.clear()

	for tile: Dictionary in tiles:
		var offset: Vector2i = tile["offset"]
		_brush_lookup[offset] = tile["coords"]
		brush_size.x = maxi(brush_size.x, offset.x + 1)
		brush_size.y = maxi(brush_size.y, offset.y + 1)

	_redraw_overlay()


## Tile del patrón del pincel para un desplazamiento (se repite en bucle).
## `preview` evita aleatoriedad para que la vista previa no parpadee.
func pattern_coords(offset: Vector2i, preview: bool = false) -> Vector2i:
	if brush.is_empty():
		return Vector2i(-1, -1)

	if random_brush and brush.size() > 1:
		var picked: Dictionary = brush[0] if preview else brush.pick_random()
		return picked["coords"]

	var wrapped := Vector2i(posmod(offset.x, brush_size.x), posmod(offset.y, brush_size.y))
	return _brush_lookup.get(wrapped, brush[0]["coords"])


func get_drag_rect() -> Rect2i:
	var a: Vector2i = drag_start_cell
	var b: Vector2i = hover_cell
	var top_left := Vector2i(maxi(0, mini(a.x, b.x)), maxi(0, mini(a.y, b.y)))
	var bottom_right := Vector2i(
		mini(map_size.x - 1, maxi(a.x, b.x)),
		mini(map_size.y - 1, maxi(a.y, b.y))
	)

	return Rect2i(top_left, bottom_right - top_left + Vector2i.ONE)


# ---------------------------------------------------------------------------
# Entrada del puntero (posiciones locales del board, en píxeles del mapa)
# ---------------------------------------------------------------------------

func _to_cell(local_position: Vector2) -> Vector2i:
	return Vector2i(
		floori(local_position.x / grid_tile_size.x),
		floori(local_position.y / grid_tile_size.y)
	)


func update_hover(local_position: Vector2) -> void:
	if layout_root == null:
		return

	hover_cell = _to_cell(local_position)
	hover_valid = _in_bounds(hover_cell)
	hover_changed.emit(hover_cell, hover_valid)
	_redraw_overlay()


func clear_hover() -> void:
	hover_valid = false
	hover_changed.emit(hover_cell, false)
	_redraw_overlay()


func pointer_pressed(local_position: Vector2, erase: bool) -> void:
	update_hover(local_position)

	if not hover_valid:
		return

	var layer_data := _editable_layer()

	if layer_data == null:
		return

	drag_erase = erase or tool == Tool.ERASER
	drag_start_cell = hover_cell
	_last_cell = hover_cell

	match tool:
		Tool.BRUSH, Tool.ERASER:
			if not drag_erase and not _prepare_brush(layer_data):
				return

			dragging = true
			_apply_at(layer_data, hover_cell, drag_erase)

		Tool.RECT:
			if not drag_erase and not _prepare_brush(layer_data):
				return

			dragging = true

		Tool.FILL:
			if not drag_erase and not _prepare_brush(layer_data):
				return

			_flood_fill(layer_data, hover_cell, drag_erase)
			_end_stroke()

		Tool.PICKER:
			_pick_tile(hover_cell)

	_redraw_overlay()


func pointer_moved(local_position: Vector2) -> void:
	update_hover(local_position)

	if not dragging:
		return

	if tool == Tool.BRUSH or tool == Tool.ERASER:
		var layer_data := _editable_layer()

		if layer_data == null:
			return

		for cell in _line_cells(_last_cell, hover_cell):
			_apply_at(layer_data, cell, drag_erase)

		_last_cell = hover_cell


func pointer_released(local_position: Vector2) -> void:
	if not dragging:
		return

	update_hover(local_position)
	dragging = false

	if tool == Tool.RECT:
		var layer_data := _editable_layer()

		if layer_data != null:
			_fill_rect(layer_data, get_drag_rect(), drag_erase)

	_end_stroke()
	_redraw_overlay()


func cancel_pointer() -> void:
	dragging = false
	_end_stroke()
	_redraw_overlay()


## Devuelve la capa seleccionada si se puede editar; si no, avisa.
func _editable_layer() -> NovaLayerData:
	var layer_data := get_selected_layer()

	if layer_data == null:
		status_message.emit("Crea o selecciona una capa para pintar.")
		return null

	if layer_data.locked:
		status_message.emit("La capa '%s' está bloqueada." % layer_data.name_layer)
		return null

	if not layer_data.tile_map_layer.visible:
		status_message.emit("La capa '%s' está oculta." % layer_data.name_layer)
		return null

	return layer_data


func _prepare_brush(layer_data: NovaLayerData) -> bool:
	if brush.is_empty() or brush_tile_set_path.is_empty():
		status_message.emit("Importa o selecciona un tileset y elige un tile.")
		return false

	if layer_data.tile_set_path.is_empty():
		apply_tile_set_to_selected(brush_tile_set_path)
	elif layer_data.tile_set_path != brush_tile_set_path:
		status_message.emit("Esta capa usa otro tileset. Cámbialo con el selector de la paleta.")
		return false

	return true


func _in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < map_size.x and cell.y < map_size.y


func _line_cells(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var delta := Vector2i(absi(to.x - from.x), absi(to.y - from.y))
	var step := Vector2i(1 if from.x < to.x else -1, 1 if from.y < to.y else -1)
	var error: int = delta.x - delta.y
	var current: Vector2i = from

	while true:
		cells.append(current)

		if current == to:
			break

		var doubled: int = error * 2

		if doubled > -delta.y:
			error -= delta.y
			current.x += step.x

		if doubled < delta.x:
			error += delta.x
			current.y += step.y

	return cells


# ---------------------------------------------------------------------------
# Edición de celdas con historial
# ---------------------------------------------------------------------------

func _get_state(layer: TileMapLayer, cell: Vector2i) -> Array:
	var source_id: int = layer.get_cell_source_id(cell)

	if source_id < 0:
		return EMPTY_STATE.duplicate()

	return [source_id, layer.get_cell_atlas_coords(cell), layer.get_cell_alternative_tile(cell)]


func _apply_state(layer: TileMapLayer, cell: Vector2i, state: Array) -> void:
	if int(state[0]) < 0:
		layer.erase_cell(cell)
	else:
		layer.set_cell(cell, state[0], state[1], state[2])


func _set_tracked(layer_data: NovaLayerData, cell: Vector2i, new_state: Array) -> void:
	if not _in_bounds(cell):
		return

	var layer: TileMapLayer = layer_data.tile_map_layer
	var old_state: Array = _get_state(layer, cell)

	if old_state == new_state:
		return

	var key: String = "%d|%d|%d" % [layer_data.get_instance_id(), cell.x, cell.y]

	if _stroke.has(key):
		_stroke[key]["new"] = new_state
	else:
		_stroke[key] = {"layer": layer_data, "cell": cell, "old": old_state, "new": new_state}

	_apply_state(layer, cell, new_state)


func _tile_state(coords: Vector2i) -> Array:
	return [0, coords, 0] if coords.x >= 0 else EMPTY_STATE.duplicate()


## Pinta o borra con el pincel centrado en la esquina `cell` (stamp).
func _apply_at(layer_data: NovaLayerData, cell: Vector2i, erase: bool) -> void:
	if erase:
		_set_tracked(layer_data, cell, EMPTY_STATE.duplicate())
		return

	if random_brush and brush.size() > 1:
		_set_tracked(layer_data, cell, _tile_state(pattern_coords(Vector2i.ZERO)))
		return

	for tile: Dictionary in brush:
		_set_tracked(layer_data, cell + (tile["offset"] as Vector2i), _tile_state(tile["coords"]))


func _fill_rect(layer_data: NovaLayerData, rect: Rect2i, erase: bool) -> void:
	for y in rect.size.y:
		for x in rect.size.x:
			var offset := Vector2i(x, y)
			var state: Array = EMPTY_STATE.duplicate() if erase else _tile_state(pattern_coords(offset))
			_set_tracked(layer_data, rect.position + offset, state)


func _flood_fill(layer_data: NovaLayerData, start: Vector2i, erase: bool) -> void:
	if not _in_bounds(start):
		return

	var layer: TileMapLayer = layer_data.tile_map_layer
	var target_state: Array = _get_state(layer, start)
	var visited: Dictionary = {start: true}
	var queue: Array[Vector2i] = [start]
	var index: int = 0

	while index < queue.size():
		var current: Vector2i = queue[index]
		index += 1

		for direction in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var neighbor: Vector2i = current + direction

			if visited.has(neighbor) or not _in_bounds(neighbor):
				continue

			visited[neighbor] = true

			if _get_state(layer, neighbor) == target_state:
				queue.append(neighbor)

	for cell in queue:
		var state: Array = EMPTY_STATE.duplicate() if erase else _tile_state(pattern_coords(cell - start))
		_set_tracked(layer_data, cell, state)


## Cuentagotas: toma el tile de la capa activa (o de la primera capa con tile).
func _pick_tile(cell: Vector2i) -> void:
	var order: Array[int] = []

	if selected_index >= 0:
		order.append(selected_index)

	for i in range(layers_data.size() - 1, -1, -1):
		if i != selected_index:
			order.append(i)

	for i in order:
		var layer_data: NovaLayerData = layers_data[i]
		var layer: TileMapLayer = layer_data.tile_map_layer

		if layer.get_cell_source_id(cell) < 0 or layer_data.tile_set_path.is_empty():
			continue

		if i != selected_index:
			select_layer(i)

		tile_picked.emit(layer_data.tile_set_path, layer.get_cell_atlas_coords(cell))
		return

	status_message.emit("No hay ningún tile en esa celda.")


func _end_stroke() -> void:
	if _stroke.is_empty():
		return

	_undo_stack.append(_stroke.values())
	_stroke = {}

	if _undo_stack.size() > MAX_HISTORY:
		_undo_stack.pop_front()

	_redo_stack.clear()
	history_changed.emit()
	_commit()


func can_undo() -> bool:
	return not _undo_stack.is_empty()


func can_redo() -> bool:
	return not _redo_stack.is_empty()


func undo() -> void:
	if _undo_stack.is_empty():
		return

	var changes: Array = _undo_stack.pop_back()

	for change: Dictionary in changes:
		_apply_state((change["layer"] as NovaLayerData).tile_map_layer, change["cell"], change["old"])

	_redo_stack.append(changes)
	history_changed.emit()
	_commit()


func redo() -> void:
	if _redo_stack.is_empty():
		return

	var changes: Array = _redo_stack.pop_back()

	for change: Dictionary in changes:
		_apply_state((change["layer"] as NovaLayerData).tile_map_layer, change["cell"], change["new"])

	_undo_stack.append(changes)
	history_changed.emit()
	_commit()


# ---------------------------------------------------------------------------
# Estado de guardado
# ---------------------------------------------------------------------------

func _set_dirty(value: bool) -> void:
	if dirty == value:
		return

	dirty = value
	dirty_changed.emit(dirty)


## Marca cambios y, si el autoguardado está activo, guarda al momento.
func _commit() -> void:
	_set_dirty(true)

	if auto_save:
		save_current_layout()


# ---------------------------------------------------------------------------
# Guardado: actualiza el .tscn conservando los nodos que no son TileMapLayer
# ---------------------------------------------------------------------------

func save_current_layout() -> void:
	if layout_root == null or current_scene_path.is_empty():
		return

	var path_absolute: String = NovaProject.to_absolute_path(current_scene_path)

	if not FileAccess.file_exists(path_absolute):
		status_message.emit("Escena no encontrada: " + path_absolute)
		return

	var file := FileAccess.open(path_absolute, FileAccess.READ)

	if file == null:
		return

	var lines: Array[String] = []

	while not file.eof_reached():
		lines.append(file.get_line())

	file.close()

	# Separar cabecera y bloques [node ...]
	var header: Array[String] = []
	var blocks: Array[Dictionary] = []

	for line in lines:
		if line.begins_with("[node"):
			blocks.append({
				"name": scene_reader._get_attribute(line, "name"),
				"is_layer": 'type="TileMapLayer"' in line,
				"lines": [line]
			})
		elif blocks.is_empty():
			header.append(line)
		else:
			blocks[blocks.size() - 1]["lines"].append(line)

	header = _ensure_tile_set_resources(header)
	var tile_set_ids: Dictionary = _read_tile_set_ids(header)

	var existing_layers: Dictionary = {}

	for block in blocks:
		if block["is_layer"]:
			existing_layers[block["name"]] = block

	# Bloques de capas en el orden actual
	var layer_blocks: Array[Array] = []

	for layer_data: NovaLayerData in layers_data:
		layer_blocks.append(
			_build_layer_block(layer_data, existing_layers.get(layer_data.saved_name) if not layer_data.saved_name.is_empty() else null, tile_set_ids)
		)

	var output: Array[String] = header.duplicate()
	var next_layer: int = 0

	for block in blocks:
		if block["is_layer"]:
			# Las capas eliminadas dejan de existir; las demás ocupan los slots
			if next_layer < layer_blocks.size():
				output.append_array(layer_blocks[next_layer])
				next_layer += 1
		else:
			output.append_array(block["lines"])

	while next_layer < layer_blocks.size():
		output.append_array(layer_blocks[next_layer])
		next_layer += 1

	while not output.is_empty() and output[output.size() - 1].strip_edges().is_empty():
		output.remove_at(output.size() - 1)

	file = FileAccess.open(path_absolute, FileAccess.WRITE)

	if file == null:
		return

	file.store_string("\n".join(output) + "\n")
	file.close()

	for layer_data: NovaLayerData in layers_data:
		layer_data.saved_name = layer_data.name_layer

	_set_dirty(false)
	status_message.emit("Layout guardado.")


## Añade a la cabecera un ext_resource TileSet por cada tileset usado que falte.
func _ensure_tile_set_resources(header: Array[String]) -> Array[String]:
	var known: Dictionary = _read_tile_set_ids(header)
	var used_ids: Dictionary = {}

	for line in header:
		if line.begins_with("[ext_resource"):
			used_ids[scene_reader._get_attribute(line, "id")] = true

	var new_lines: Array[String] = []

	for layer_data: NovaLayerData in layers_data:
		var path: String = layer_data.tile_set_path

		if path.is_empty() or known.has(path):
			continue

		var counter: int = 1
		var id: String = "tileset_%d" % counter

		while used_ids.has(id):
			counter += 1
			id = "tileset_%d" % counter

		used_ids[id] = true
		known[path] = id
		new_lines.append('[ext_resource type="TileSet" path="%s" id="%s"]' % [path, id])

	if new_lines.is_empty():
		return header

	var insert_at: int = 1

	for i in header.size():
		if header[i].begins_with("[ext_resource"):
			insert_at = i + 1

	var result: Array[String] = header.duplicate()

	if insert_at == 1:
		new_lines.insert(0, "")

	for i in new_lines.size():
		result.insert(insert_at + i, new_lines[i])

	return result


## ruta -> id de los ext_resource TileSet de la cabecera.
func _read_tile_set_ids(header: Array[String]) -> Dictionary:
	var result: Dictionary = {}

	for line in header:
		if line.begins_with("[ext_resource") and 'type="TileSet"' in line:
			result[scene_reader._get_attribute(line, "path")] = scene_reader._get_attribute(line, "id")

	return result


func _build_layer_block(layer_data: NovaLayerData, existing: Variant, tile_set_ids: Dictionary) -> Array:
	var layer: TileMapLayer = layer_data.tile_map_layer
	var node_line: String = '[node name="%s" type="TileMapLayer" parent="."]' % layer_data.name_layer
	var rest: Array = []

	if existing != null:
		var old_lines: Array = existing["lines"]
		node_line = old_lines[0]

		if layer_data.saved_name != layer_data.name_layer:
			node_line = node_line.replace(
				'name="%s"' % layer_data.saved_name,
				'name="%s"' % layer_data.name_layer
			)

		for i in range(1, old_lines.size()):
			var old_line: String = old_lines[i]

			if old_line.begins_with("tile_set = ") or old_line.begins_with("tile_map_data = "):
				continue

			rest.append(old_line)

	var block: Array = [node_line]

	if not layer_data.tile_set_path.is_empty() and tile_set_ids.has(layer_data.tile_set_path):
		block.append('tile_set = ExtResource("%s")' % tile_set_ids[layer_data.tile_set_path])

	var data: PackedByteArray = layer.tile_map_data if layer != null else layer_data.tile_map_data

	if not data.is_empty():
		block.append("tile_map_data = " + _packed_byte_array_to_text(data))

	block.append_array(rest)

	if block[block.size() - 1] != "":
		block.append("")

	return block


func _packed_byte_array_to_text(data: PackedByteArray) -> String:
	return 'PackedByteArray("' + Marshalls.raw_to_base64(data) + '")'
