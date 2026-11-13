extends Control
class_name BoardOverlay

## Dibuja sobre el mapa: cuadrícula, límites y vista previa de lo que se va a
## pintar (pincel fantasma, rectángulo, relleno, borrador, cuentagotas).
## Trabaja en píxeles del mapa; el escalado lo aplica el board padre.

const MAX_GHOST_CELLS: int = 2500

var board: layout_board_control

const COLOR_GRID := Color(1, 1, 1, 0.14)
const COLOR_BOUNDS := Color(1, 1, 1, 0.55)
const COLOR_PAINT := Color(1.0, 0.85, 0.2, 1.0)
const COLOR_ERASE := Color(1.0, 0.3, 0.3, 1.0)
const COLOR_FILL := Color(0.3, 0.9, 1.0, 1.0)
const COLOR_PICK := Color(1, 1, 1, 1)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _draw() -> void:
	if board == null or board.layout_root == null:
		return

	var t: Vector2 = Vector2(board.grid_tile_size)
	var map_pixels: Vector2 = Vector2(board.map_size) * t

	if board.show_grid:
		for x in range(1, board.map_size.x):
			draw_line(Vector2(x * t.x, 0), Vector2(x * t.x, map_pixels.y), COLOR_GRID)

		for y in range(1, board.map_size.y):
			draw_line(Vector2(0, y * t.y), Vector2(map_pixels.x, y * t.y), COLOR_GRID)

	draw_rect(Rect2(Vector2.ZERO, map_pixels), COLOR_BOUNDS, false)

	if not board.hover_valid and not board.dragging:
		return

	match board.tool:
		layout_board_control.Tool.BRUSH:
			_draw_brush_preview(t)

		layout_board_control.Tool.ERASER:
			_outline_cell(board.hover_cell, t, COLOR_ERASE)

		layout_board_control.Tool.RECT:
			_draw_rect_preview(t)

		layout_board_control.Tool.FILL:
			_outline_cell(board.hover_cell, t, COLOR_FILL)

		layout_board_control.Tool.PICKER:
			_outline_cell(board.hover_cell, t, COLOR_PICK)


func _outline_cell(cell: Vector2i, t: Vector2, color: Color) -> void:
	draw_rect(Rect2(Vector2(cell) * t, t), color, false, -1.0)


func _draw_tile(cell: Vector2i, coords: Vector2i, t: Vector2, alpha: float) -> void:
	if board.brush_texture == null or coords.x < 0:
		return

	if cell.x < 0 or cell.y < 0 or cell.x >= board.map_size.x or cell.y >= board.map_size.y:
		return

	var source := Rect2(Vector2(coords * board.brush_tile_size), Vector2(board.brush_tile_size))
	draw_texture_rect_region(
		board.brush_texture,
		Rect2(Vector2(cell) * t, t),
		source,
		Color(1, 1, 1, alpha)
	)


func _draw_brush_preview(t: Vector2) -> void:
	if not board.hover_valid:
		return

	var erase_preview: bool = board.dragging and board.drag_erase

	if erase_preview:
		_outline_cell(board.hover_cell, t, COLOR_ERASE)
		return

	if board.brush.is_empty():
		_outline_cell(board.hover_cell, t, COLOR_PAINT)
		return

	# Modo aleatorio: se muestra una sola celda con el primer tile
	if board.random_brush and board.brush.size() > 1:
		_draw_tile(board.hover_cell, board.pattern_coords(Vector2i.ZERO, true), t, 0.6)
		_outline_cell(board.hover_cell, t, COLOR_PAINT)
		return

	for tile: Dictionary in board.brush:
		_draw_tile(board.hover_cell + (tile["offset"] as Vector2i), tile["coords"] as Vector2i, t, 0.6)

	var footprint := Rect2(Vector2(board.hover_cell) * t, Vector2(board.brush_size) * t)
	draw_rect(footprint, COLOR_PAINT, false, -1.0)


func _draw_rect_preview(t: Vector2) -> void:
	if not board.dragging:
		_outline_cell(board.hover_cell, t, COLOR_PAINT)
		return

	var rect: Rect2i = board.get_drag_rect()
	var color: Color = COLOR_ERASE if board.drag_erase else COLOR_PAINT

	if not board.drag_erase and not board.brush.is_empty() \
	and rect.size.x * rect.size.y <= MAX_GHOST_CELLS:
		for y in rect.size.y:
			for x in rect.size.x:
				var offset := Vector2i(x, y)
				_draw_tile(rect.position + offset, board.pattern_coords(offset, true), t, 0.6)

	draw_rect(Rect2(Vector2(rect.position) * t, Vector2(rect.size) * t), color, false, -1.0)
