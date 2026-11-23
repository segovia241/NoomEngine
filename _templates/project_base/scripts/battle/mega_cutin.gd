@tool
class_name MegaCutin
extends Control
## Presentación del entrenador antes de la megaevolución: una franja con su retrato entra desde la
## izquierda mientras la caja de mensajes dice su frase (BattleScene, `mega_call_texts`); al acabar la
## frase se va y empieza la transición (MegaEvolutionEffect). Escena: scenes/battle/mega_cutin.tscn
## (la franja `Banda`, su fondo y el `Retrato` se mueven y se cambian en el editor).

## Retrato del entrenador. De momento uno provisional de 64×64
## (graphics/ui/battle/mega_entrenador_provisional.png) hasta que haya sprites hechos para esto.
@export var trainer_texture: Texture2D:
	set(v):
		trainer_texture = v
		_refrescar()
## Solo la mitad de arriba del sprite (para usar el sprite entero del entrenador).
@export var upper_half := false:
	set(v):
		upper_half = v
		_refrescar()
@export var slide_time := 0.32
@export var hide_time := 0.25

@onready var _banda: Control = $Banda
@onready var _retrato: TextureRect = $Banda/Retrato


func _ready() -> void:
	_refrescar()


func _refrescar() -> void:
	if not is_node_ready():
		return
	var tex := trainer_texture
	if tex != null and upper_half:
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(0, 0, tex.get_width(), tex.get_height() / 2.0)
		tex = at
	_retrato.texture = tex


## Entra desde la izquierda.
func show_in() -> void:
	visible = true
	var x := _banda.position.x
	_banda.position.x = x - _banda.size.x
	modulate.a = 1.0
	var tw := create_tween()
	tw.tween_property(_banda, "position:x", x, slide_time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await tw.finished


## Se va (sigue hacia la derecha y se desvanece) y se borra.
func hide_out() -> void:
	var tw := create_tween().set_parallel()
	tw.tween_property(_banda, "position:x", _banda.position.x + 80.0, hide_time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(self, "modulate:a", 0.0, hide_time)
	await tw.finished
	visible = false
	queue_free()
