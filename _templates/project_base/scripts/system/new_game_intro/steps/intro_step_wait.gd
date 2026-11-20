@tool
class_name IntroStepWait
extends NewGameIntroStep
## Espera (INTRO_CMD_WAIT de B2W2: tras el primer fundido espera 90 fotogramas con la música
## subiendo antes de que hable el profesor).

@export_range(0, 6000) var frames := 90


func run(intro: NewGameIntro) -> void:
	await intro.wait_frames(frames)


func describe() -> String:
	return "esperar"
