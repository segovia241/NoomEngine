@tool
class_name NewGameIntroStep
extends Resource
## Un paso de la presentación de nueva partida (NewGameIntro.steps). Cada tipo de paso es un
## script que hereda de este (IntroStepFade, IntroStepMessage, IntroStepPokemon...) y hace su parte
## en `run`, que es una corrutina: la secuencia espera a que acabe para empezar el siguiente, como
## los comandos de los guiones de B2W2 (src/ov294/intro_script.c, que intro_cmd.c ejecuta uno tras
## otro).
##
## Para un paso propio: crea un script que herede de NewGameIntroStep, sobrescribe `run` (y
## `describe` para el registro) y añádelo a la lista en el inspector de new_game_intro.tscn. O usa
## IntroStepScene con una escena tuya.

## Si es false, la secuencia se lo salta.
@export var enabled := true
## Nota libre para reconocerlo en la lista del inspector (no se enseña en el juego).
@export var note := ""


## Lo que hace el paso. `intro` da las herramientas: say(), wait_frames(), play_sound(),
## fade_screen(), professor, pokemon...
func run(_intro: NewGameIntro) -> void:
	pass


## Nombre corto para el registro de la secuencia (NewGameIntro.events) y las pruebas.
func describe() -> String:
	return "paso"
