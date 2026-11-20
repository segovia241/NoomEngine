@tool
class_name IntroStepSound
extends NewGameIntroStep
## Un sonido suelto (INTRO_CMD_SE_PLAY de B2W2).

@export var sound: AudioStream
## Bus de audio (SFX, Cries, Music...).
@export var bus: StringName = &"SFX"
## Esperar a que acabe.
@export var wait := false


func run(intro: NewGameIntro) -> void:
	var p := intro.play_sound(sound, bus)
	if wait:
		await intro.wait_sound(p)


func describe() -> String:
	return "sonido"
