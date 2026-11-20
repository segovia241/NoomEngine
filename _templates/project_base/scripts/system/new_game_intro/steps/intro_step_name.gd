@tool
class_name IntroStepName
extends NewGameIntroStep
## El nombre (sScriptAskName y sScriptPlayerNamed de B2W2): el profesor lo pide, fundido a negro
## (48 fotogramas), pantalla de escribir nombres (NameInputScreen), fundido desde negro con el
## profesor otra vez en el centro y «¿Te llamas X?» Sí / No; con «No», otra vez a escribirlo.
## Escribe PlayerData.current.player_name.

## Lo que dice antes de abrir la pantalla.
@export_multiline var lines: PackedStringArray = ["Y lo más importante: ¿cómo te llamas?"]
## El título de la pantalla de escribir.
@export var question := "¿Cómo te llamas?"
@export_range(1, 16) var max_length := 10
## Nombre si se acepta sin escribir nada (vacío = NewGameIntro.default_name).
@export var default_name := ""
## Pregunta tras escribirlo ({nombre} o %s = lo escrito). Vacía = no pregunta.
@export var confirm_question := "Así que te llamas {nombre}, ¿verdad?"
## Fotogramas de los fundidos a negro antes y después de la pantalla (0 = sin fundido).
@export_range(0, 600) var fade_frames := 48
## Cerrar la elección de chico o chica que siga abierta (B2W2 vuelve con el profesor solo).
@export var close_gender_select := true
## Volver a poner al profesor en su sitio antes del fundido de vuelta.
@export var show_professor := true


func run(intro: NewGameIntro) -> void:
	for line in lines:
		await intro.say(intro.format_text(line))
	var fallback := default_name if not default_name.is_empty() else intro.default_name
	while true:
		intro.clear_text()
		if fade_frames > 0:
			await intro.fade_screen(1.0, Color.BLACK, fade_frames)
		if close_gender_select and intro.gender_select != null and intro.gender_select.visible:
			await intro.gender_select.close()
		var typed := await intro.ask_name(question, max_length, fallback)
		PlayerData.current.player_name = typed
		intro.log_event("nombre %s" % typed)
		if show_professor:
			intro.reset_professor()
		if fade_frames > 0:
			await intro.fade_screen(0.0, Color.BLACK, fade_frames)
		if confirm_question.is_empty():
			break
		var ok := await intro.ask(intro.format_text(confirm_question), PackedStringArray(["Sí", "No"]))
		if ok == 0:
			break


func describe() -> String:
	return "nombre"
