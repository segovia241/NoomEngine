@tool
class_name IntroStepScene
extends NewGameIntroStep
## Una escena tuya como paso (para sustituir cualquiera de los de la plantilla: tu propia elección
## de personaje, una cinemática, un mapa del mundo...). Se instancia dentro de la presentación
## (encima del escenario y debajo de la caja de texto) y:
##   - si tiene el método `method` (por defecto `run_intro_step(intro)`), se espera a que acabe;
##   - si no, si tiene la señal `finished_signal`, se espera a que la emita;
##   - si no tiene ninguno de los dos, sigue al momento.
## Desde ella puedes usar las herramientas de NewGameIntro (intro.say(), intro.ask(), intro.professor...).

@export var scene: PackedScene
@export var method := &"run_intro_step"
@export var finished_signal := &"finished"
## Borrarla al acabar.
@export var free_after := true
## Ponerla encima de la caja de texto (p. ej. si tapa toda la pantalla).
@export var above_text := false


func run(intro: NewGameIntro) -> void:
	if scene == null:
		return
	var node := scene.instantiate()
	intro.add_step_node(node, above_text)
	intro.log_event("escena %s" % scene.resource_path.get_file())
	if node.has_method(method):
		await node.call(method, intro)
	elif node.has_signal(finished_signal):
		await Signal(node, finished_signal)
	if free_after and is_instance_valid(node):
		node.queue_free()


func describe() -> String:
	return "escena"
