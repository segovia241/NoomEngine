@tool
class_name IntroStepProfessor
extends NewGameIntroStep
## El sprite del profesor (NewGameIntro.professor_texture). En B2W2:
##   - Aparecer / Desvanecer: INTRO_CMD_FADE_SPRITE, la transparencia de 31 a 0 de 2 en 2 = 16
##     fotogramas (antes de la elección de chico o chica se va; tras el nombre vuelve).
##   - Mover: INTRO_CMD_MOVE_SPRITE_X, 0,2 unidades por fotograma hasta 8 = 40 fotogramas, para
##     dejar sitio al Pokémon; y de vuelta al centro.
##   - Poner / Quitar: INTRO_CMD_ADD_SPRITE / SET_SPRITE_VISIBLE, sin efecto.

@export_enum("Aparecer (fundido)", "Desvanecer", "Mover", "Poner sin efecto", "Quitar sin efecto") var action := 0
## Fotogramas del fundido o del movimiento.
@export_range(0, 600) var frames := 16
## Para «Mover»: a cuántos píxeles (de la pantalla de 640×360) de su sitio. 0 = vuelve al sitio.
@export var offset_x := 0.0


func run(intro: NewGameIntro) -> void:
	var p := intro.professor
	match action:
		0:
			await intro.fade_node(p, true, frames)
		1:
			await intro.fade_node(p, false, frames)
		2:
			await intro.move_node_x(p, intro.professor_position.x + offset_x, frames)
		3:
			p.position = intro.professor_position
			p.modulate.a = 1.0
			p.visible = true
		_:
			p.visible = false


func describe() -> String:
	return ["profesor aparece", "profesor se va", "profesor se mueve", "profesor", "sin profesor"][clampi(action, 0, 4)]
