class_name MenuDialog
extends Control
## Aviso con dos respuestas (scenes/system/common/menu_dialog.tscn), como los de B2W2: el de
## empezar una partida nueva habiendo una guardada («A: Empezar la aventura / B: Volver al
## menú») y el de las Opciones («¿Guardar los cambios?»). A acepta y B cancela.
##
##   var ok: bool = await MenuDialog.ask(self, "TITULO", "TEXTO", "A: Sí", "B: No")
##
## Los textos pueden ser claves de res://translations/nova.csv.

signal closed(accepted: bool)

const DEFAULT_SCENE := "res://scenes/system/common/menu_dialog.tscn"

@export var title := ""
@export_multiline var message := ""
@export var accept_text := "DIALOG_ACCEPT"
@export var cancel_text := "DIALOG_CANCEL"
@export var sound_accept: AudioStream
@export var sound_cancel: AudioStream

var _done := false


## Abre el aviso encima de `host` y espera la respuesta (true = A).
static func ask(host: Node, dialog_title: String, dialog_message: String, accept := "DIALOG_ACCEPT",
		cancel := "DIALOG_CANCEL", scene_path: String = DEFAULT_SCENE) -> bool:
	var d: MenuDialog = (load(scene_path) as PackedScene).instantiate()
	d.title = dialog_title
	d.message = dialog_message
	d.accept_text = accept
	d.cancel_text = cancel
	host.add_child(d)
	return await d.closed


func _ready() -> void:
	RpgInput.ensure_actions()
	_refresh()


func _refresh() -> void:
	(%Title as Label).text = tr(title)
	(%Message as Label).text = tr(message)
	(%Accept as Label).text = tr(accept_text)
	(%Cancel as Label).text = tr(cancel_text)


func _unhandled_input(event: InputEvent) -> void:
	if _done or event.is_echo():
		return
	if event.is_action_pressed(&"nova_a") or event.is_action_pressed(&"nova_start"):
		_answer(true)
	elif event.is_action_pressed(&"nova_b"):
		_answer(false)


func _answer(accepted: bool) -> void:
	get_viewport().set_input_as_handled()
	_done = true
	var sfx := get_node_or_null("%Sfx") as AudioStreamPlayer
	var stream := sound_accept if accepted else sound_cancel
	if sfx != null and stream != null:
		sfx.stream = stream
		sfx.play()
		# El sonido sigue aunque el aviso se cierre.
		sfx.reparent(get_tree().root)
		sfx.finished.connect(sfx.queue_free)
	hide()
	queue_free()
	closed.emit(accepted)
