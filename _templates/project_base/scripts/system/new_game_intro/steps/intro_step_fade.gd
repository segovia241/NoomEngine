@tool
class_name IntroStepFade
extends NewGameIntroStep
## Fundido de toda la pantalla (INTRO_CMD_FADE de B2W2, que es GFL_FadeSet: el brillo de las dos
## pantallas sube o baja de 1 en 1 cada `slowness` + 1 fotogramas). En B2W2:
##   - al empezar: desde negro, 16 pasos con slowness 2 = 48 fotogramas;
##   - antes y después de escribir el nombre: a negro y desde negro, 48 fotogramas;
##   - el destello de la Ball: desde blanco, slowness 6 = 112 fotogramas;
##   - al acabar: a negro en 112 fotogramas.

## Aparecer = la pantalla se ve desde el color; Fundir = la pantalla se va al color.
@export_enum("Aparecer desde el color", "Fundir al color") var mode := 0
@export var color := Color.BLACK
## Fotogramas de la DS (60 por segundo).
@export_range(0, 600) var frames := 48


func run(intro: NewGameIntro) -> void:
	var to := 0.0 if mode == 0 else 1.0
	await intro.fade_screen(to, color, frames)


func describe() -> String:
	return "fundido %s %s" % ["desde" if mode == 0 else "a", "blanco" if color.v > 0.5 else "negro"]
