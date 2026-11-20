@tool
class_name IntroStepMusic
extends NewGameIntroStep
## Música de la presentación (INTRO_CMD_BGM_PLAY + INTRO_CMD_BGM_FADE_IN / _FADE_OUT de B2W2). En
## B2W2 suena SEQ_BGM_STARTING2 (la del profesor) subiendo en 90 fotogramas tras el primer fundido,
## y al acabar baja en 60. Aquí la música es la que pongas (un RpgMusicTrack: data/music/*.tres o
## uno tuyo con tu .ogg); suena con RpgMusic, así que sigue al cambiar de escena si el mapa tiene la
## misma.

@export_enum("Poner (subiendo)", "Bajar hasta parar", "Parar de golpe") var action := 0
## La música (solo para «Poner»). Vacía = no cambia.
@export var track: RpgMusicTrack
## Fotogramas que tarda en subir o bajar (60 por segundo).
@export_range(0, 600) var fade_frames := 90
## Esperar a que acabe de subir o bajar (en B2W2 no se espera).
@export var wait := false


func run(intro: NewGameIntro) -> void:
	match action:
		0:
			intro.play_music(track, fade_frames)
		1:
			intro.fade_out_music(fade_frames)
		_:
			intro.fade_out_music(0)
	if wait:
		await intro.wait_frames(fade_frames)


func describe() -> String:
	return ["música", "bajar música", "parar música"][clampi(action, 0, 2)]
