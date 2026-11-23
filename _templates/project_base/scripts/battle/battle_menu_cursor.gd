@tool
class_name BattleMenuCursor
extends Control
## El cursor de teclas de la pantalla táctil del combate de B2W2: cuatro esquinas alrededor del botón
## elegido (BtlvInput_CreateCursorActors / BtlvInput_UpdateKeyCursorActors de btlv_input.c; OBJ 424,
## celdas 425, animación 426). Cada esquina va y viene hacia dentro: 2, 1 y 0 píxeles hacia fuera,
## 12 fotogramas cada uno (la animación 426 de la DS).

## La esquina de arriba a la izquierda (las otras, volteadas).
@export var corner: Texture2D:
	set(v):
		corner = v
		_refrescar()
## Fotogramas (a 60) de cada paso de la animación y lo que se separa cada paso.
@export var step_frames := 12
@export var steps: PackedInt32Array = [2, 1, 0]

var area := Rect2(0, 0, 64, 32)
var _t := 0.0

@onready var _esquinas: Array[TextureRect] = [$ArribaIzquierda, $ArribaDerecha, $AbajoIzquierda, $AbajoDerecha]


func _ready() -> void:
	_refrescar()


## Pone el cursor alrededor de r (en coordenadas del padre del cursor).
func point_to(r: Rect2) -> void:
	area = r
	_colocar()


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or not is_visible_in_tree():
		return
	_t += delta
	_colocar()


func _paso() -> int:
	if steps.is_empty():
		return 0
	return steps[int(_t * 60.0 / maxi(1, step_frames)) % steps.size()]


func _colocar() -> void:
	if not is_node_ready():
		return
	var d := float(_paso())
	var l := area.position.x
	var t := area.position.y
	var r := area.end.x
	var b := area.end.y
	# Celdas de 425: arriba a la izquierda en (+1, 0); las otras, 16 hacia dentro.
	_esquinas[0].position = Vector2(l + 1 - d, t - d)
	_esquinas[1].position = Vector2(r - 16 + d, t - d)
	_esquinas[2].position = Vector2(l + 1 - d, b - 16 + d)
	_esquinas[3].position = Vector2(r - 16 + d, b - 16 + d)


func _refrescar() -> void:
	if not is_node_ready():
		return
	for i in _esquinas.size():
		var e := _esquinas[i]
		e.texture = corner
		e.flip_h = i == 1 or i == 3
		e.flip_v = i == 2 or i == 3
	_colocar()
