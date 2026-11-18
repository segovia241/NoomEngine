@tool
class_name RpgNamePlate
extends Control
## Placa del cartel del nombre del lugar (RpgMapNamePopup): una textura repetida (la de puntos
## oscuros de pokebw2) con el final derecho en diagonal.

@export var texture: Texture2D:
	set(v):
		texture = v
		queue_redraw()
## Píxeles que entra la diagonal del final.
@export var slant := 16.0:
	set(v):
		slant = v
		queue_redraw()
@export var tint := Color(1, 1, 1, 0.9):
	set(v):
		tint = v
		queue_redraw()


func _draw() -> void:
	var pts := PackedVector2Array([Vector2(0, 0), Vector2(size.x, 0), Vector2(maxf(0.0, size.x - slant), size.y), Vector2(0, size.y)])
	if texture == null:
		draw_colored_polygon(pts, Color(0.1, 0.1, 0.1, tint.a))
		return
	var tex_size := texture.get_size()
	var uvs := PackedVector2Array()
	for p in pts:
		uvs.append(p / tex_size)
	draw_colored_polygon(pts, tint, uvs, texture)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()
