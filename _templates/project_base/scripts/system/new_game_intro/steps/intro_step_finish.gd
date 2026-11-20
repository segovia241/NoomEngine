@tool
class_name IntroStepFinish
extends NewGameIntroStep
## Fin de la presentación (sScriptFinish de B2W2): la música baja en 60 fotogramas a la vez que la
## pantalla se funde a negro en 112, y se entra al juego (en B2W2, GAME_ENTRYPOINT_OPENING; aquí
## NewGameIntro.next_scene o la de este paso).

@export_range(0, 600) var music_fade_frames := 60
@export_range(0, 600) var fade_frames := 112
@export var color := Color.BLACK
## Escena a la que ir (vacía = NewGameIntro.next_scene).
@export_file("*.tscn") var next_scene := ""


func run(intro: NewGameIntro) -> void:
	intro.clear_text()
	if music_fade_frames >= 0:
		intro.fade_out_music(music_fade_frames)
	await intro.fade_screen(1.0, color, fade_frames)
	intro.finish(next_scene)


func describe() -> String:
	return "fin"
