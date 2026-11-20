@tool
class_name IntroStepGender
extends NewGameIntroStep
## Chico o chica (sScriptGender de B2W2): se abre la elección (GenderSelect, el modelo de dos
## cuadros con SEQ_SE_OPEN2), el profesor pregunta, se elige con ←/→ y A (o tocando), «¿Eres un
## chico?» Sí / No, y con «No» el modelo vuelve a los dos (INTRO_CMD_MODEL_BACK) y se elige otra
## vez. Escribe PlayerData.current.appearance (0 chico, 1 chica). Usa NewGameIntro.choose_appearance().

@export var question := "¿Eres chico o chica?"
## [chico, chica]. «No» vuelve a la elección.
@export var confirm_questions: PackedStringArray = [
	"Entonces, eres un chico, ¿verdad?",
	"Entonces, eres una chica, ¿verdad?",
]
## Preguntar si es correcto.
@export var confirm := true
## La pantalla de la elección. Vacía = lista «Chico / Chica».
@export var scene: PackedScene = preload("res://scenes/system/gender_select.tscn")
## Cerrar la elección al acabar (si no, se cierra en el paso del nombre, como en B2W2, que la tapa
## con el fundido a negro).
@export var close_after := false


func run(intro: NewGameIntro) -> void:
	intro.gender_question = question
	intro.gender_confirm_questions = confirm_questions
	intro.confirm_gender = confirm
	intro.gender_select_scene = scene
	var appearance := await intro.choose_appearance()
	PlayerData.current.appearance = appearance
	intro.log_event("aspecto %d" % appearance)
	if close_after and intro.gender_select != null:
		await intro.gender_select.close()


func describe() -> String:
	return "elegir aspecto"
