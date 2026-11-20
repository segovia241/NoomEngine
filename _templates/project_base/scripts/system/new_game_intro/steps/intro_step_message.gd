@tool
class_name IntroStepMessage
extends NewGameIntroStep
## El profesor habla (INTRO_CMD_TALK de B2W2): cada línea se escribe letra a letra con la velocidad
## de texto de las opciones; mantener A, B o el dedo en la pantalla la escribe de golpe, y A, B o un
## toque pasa a la siguiente (IntroMsg_UpdatePrint). Mientras se escribe, el sprite del profesor
## cambia de fotograma cada 6 (NewGameIntro.professor_talk_frame) como en IntroCmd_Talk.
##
## En las líneas, {nombre} es el nombre del jugador (también vale %s).

@export_multiline var lines: PackedStringArray = []
## Mover la boca del profesor mientras se escribe.
@export var talk := true
## Esperar a A / toque al final de la última línea (si es false, se queda escrita y sigue).
@export var wait_last := true
## Quitar la caja al acabar (INTRO_CMD_CLEAR_MESSAGE).
@export var clear_after := false


func run(intro: NewGameIntro) -> void:
	for i in lines.size():
		var text := intro.format_text(lines[i])
		if i == lines.size() - 1 and not wait_last:
			await intro.show_text(text, talk)
		else:
			await intro.say(text, talk)
	if clear_after:
		intro.clear_text()


func describe() -> String:
	return "mensaje"
