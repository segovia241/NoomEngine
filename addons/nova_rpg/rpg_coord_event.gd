@tool
class_name RpgCoordEvent
extends Node2D
## Un disparador de casillas: al pisar una de sus casillas, corre un script .pks del mapa. Son las
## coord_events de pokeemerald (TryStartCoordEventScript) y los «triggers» de las zonas de B2W2
## (res/field/events/<zona>.json de pokebw2: script, var, value y un rectángulo de casillas).
##
## Se coloca en la escena del mapa (en cualquier nodo) sobre su primera casilla; `size` lo agranda.
## Salta cuando el jugador acaba un paso dentro, si:
##   - tiene `script_label` (una etiqueta del script_file del mapa, o "res://otro.pks:Etiqueta");
##   - `trigger_var` está vacía o vale `trigger_value` (como pokeemerald y B2W2: el script cambia la
##     var para no repetirse);
##   - `done_flag` está vacío o sin poner (el script lo pone: así salta una sola vez).
## En el editor se ve como un recuadro verde con su etiqueta.

## Etiqueta del script que corre.
@export var script_label := ""
## Casillas que ocupa (ancho, alto), desde la del nodo.
@export var size := Vector2i(1, 1)
## Var que hace falta (vacía = siempre) y el valor que debe tener.
@export var trigger_var := ""
@export var trigger_value := 0
## Si este flag está puesto, no salta.
@export var done_flag := ""


## La primera casilla (de su posición en el mapa).
func tile() -> Vector2i:
	return Vector2i(floori((position.x + 0.01) / RpgMap.TILE), floori((position.y + 0.01) / RpgMap.TILE))


func set_tile(t: Vector2i) -> void:
	position = Vector2(t * RpgMap.TILE)


func covers(t: Vector2i) -> bool:
	return Rect2i(tile(), Vector2i(maxi(1, size.x), maxi(1, size.y))).has_point(t)


## ¿Saltaría ahora? (con script, la var en su valor y el flag sin poner)
func can_trigger() -> bool:
	if script_label.is_empty():
		return false
	if not done_flag.is_empty() and NovaScript.get_flag(done_flag):
		return false
	if not trigger_var.is_empty() and NovaScript.get_var(trigger_var) != trigger_value:
		return false
	return true


func _ready() -> void:
	if Engine.is_editor_hint():
		queue_redraw()


func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	var c := Color(0.2, 0.9, 0.4)
	var r := Rect2(Vector2.ZERO, Vector2(maxi(1, size.x), maxi(1, size.y)) * RpgMap.TILE)
	draw_rect(r, Color(c, 0.2))
	draw_rect(r, c, false, 1.0)
	draw_string(ThemeDB.fallback_font, Vector2(0, -2), script_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 6, c)
