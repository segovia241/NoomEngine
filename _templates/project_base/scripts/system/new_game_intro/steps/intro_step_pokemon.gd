@tool
class_name IntroStepPokemon
extends NewGameIntroStep
## El profesor saca a su Pokémon de la Poké Ball, con los tiempos de sScriptPokemon de B2W2
## (src/ov294/intro_script.c) contados desde que empieza a lanzar:
##   1. el profesor pone la pose de lanzar (animación 2 de su sprite);
##   2. a los 52 fotogramas, SEQ_SE_NAGERU (`sound_throw`): la Ball sale volando hacia el sitio
##      del Pokémon, girando (la Ball y su vuelo son los del combate de la plantilla);
##   3. a los 60 más, SEQ_SE_KON (`sound_land`): la Ball toca el suelo;
##   4. a los 26 más, a la vez (runNext): SEQ_SE_BOWA2 (`sound_burst`), el Pokémon se hace
##      visible, partículas en la Ball (aquí el destello de BallBurst del combate) y destello
##      blanco de toda la pantalla que se va en 112 fotogramas (FADE de -16 a 0, slowness 6);
##   5. IntroCmd_PokemonAppear: 3 fotogramas, el Pokémon cae a su sitio (11 fotogramas), suena
##      SEQ_SE_TOUJOU_INTRO (`sound_appear`), cuando acaba se anima y da su grito, y se espera
##      al grito;
##   6. luego repite su animación cada 200 a 280 fotogramas (IntroMcss_Update).
## «Retirar» lo desvanece (INTRO_CMD_FADE_SPRITE, 16 fotogramas) antes de la elección.

@export_enum("Sacar de la Ball", "Retirar (desvanecer)") var action := 0
## Especie (id de res://graphics/pokemon/animated/<id>/ o de los sprites de Essentials). El grito
## es res://audio/cries/<id>.ogg salvo que pongas otro en `cry`.
@export var species := "eevee"
@export var shiny := false
## La Ball (id de graphics/battle/ball_<id>.png y de data/battle/ball_burst.json).
@export var ball: StringName = &"pokeball"
## Dónde se pone, en píxeles de la pantalla de 640×360 desde el centro de abajo del profesor (su
## sitio sin mover). B2W2 lo pone a la izquierda y el profesor se aparta a la derecha.
@export var offset := Vector2(-150, 0)
## Mirar hacia el otro lado (en B2W2 los Pokémon de la presentación se ven volteados).
@export var flip := true
## Grito propio (vacío = el de la especie).
@export var cry: AudioStream

@export_group("Tiempos (fotogramas a 60 por segundo)")
@export var windup_frames := 52
@export var flight_frames := 60
@export var open_frames := 26
@export var flash_frames := 112
## Blanco del destello (1 = pantalla blanca entera, como B2W2).
@export_range(0.0, 1.0) var flash_strength := 1.0
@export var flash_color := Color.WHITE
@export var drop_pixels := 24.0
@export var drop_frames := 11
## Esperar a que acabe el grito antes del paso siguiente.
@export var wait_cry := true
## Repetir su animación de vez en cuando (si no, se queda animándose siempre).
@export var idle_replay := true
## Fotogramas del fundido de «Retirar».
@export var fade_frames := 16

@export_group("Gráficos y sonidos")
## Enseñar la Ball volando (en B2W2 va en la animación del profesor).
@export var show_ball := true
## Fotograma del profesor mientras lanza (-1 = no cambia).
@export var professor_throw_frame := -1
## Destello al abrirse (BallBurst del combate).
@export var burst := true
@export var sound_throw: AudioStream = preload("res://audio/sfx/ui/intro_throw.ogg")
@export var sound_land: AudioStream = preload("res://audio/sfx/ui/intro_land.ogg")
@export var sound_burst: AudioStream = preload("res://audio/sfx/ui/intro_burst.ogg")
@export var sound_appear: AudioStream = preload("res://audio/sfx/ui/intro_appear.ogg")


func run(intro: NewGameIntro) -> void:
	if action == 1:
		if intro.pokemon != null:
			await intro.fade_node(intro.pokemon, false, fade_frames)
			intro.pokemon_idle = false
		return
	var home := intro.professor_position + offset
	var mon := intro.setup_pokemon(species, shiny)
	mon.visible = false
	mon.flip_h = flip
	mon.playing = false
	mon.frame = 0
	mon.position = home
	var prof := intro.professor
	var prof_frame := prof.frame
	if professor_throw_frame >= 0 and professor_throw_frame < prof.hframes * prof.vframes:
		prof.frame = professor_throw_frame
	await intro.wait_frames(windup_frames)
	intro.play_sound(sound_throw)
	var land := home + Vector2(0, -8)
	var ball_sprite: Sprite2D = null
	if show_ball:
		ball_sprite = _make_ball(intro)
		var from := prof.position + Vector2(-24, -prof.get_rect().size.y * prof.scale.y * 0.6)
		var peak := minf(from.y, land.y) - 90.0
		var frames := ball_sprite.hframes
		await intro.animate_frames(flight_frames, func(t: float) -> void:
			# Arco de parábola por la cima (como createBallTrajectory del combate) y una vuelta de la hoja.
			var y := (1 - t) * (1 - t) * from.y + 2 * (1 - t) * t * peak + t * t * land.y
			ball_sprite.position = Vector2(lerpf(from.x, land.x, t), y)
			ball_sprite.frame = int(frames * t * 2) % frames
			ball_sprite.rotation = -TAU * 2.0 * t)
		ball_sprite.rotation = 0.0
		ball_sprite.frame = 0
	else:
		await intro.wait_frames(flight_frames)
	intro.play_sound(sound_land)
	if ball_sprite != null:
		# Un botecito al tocar el suelo.
		await intro.animate_frames(mini(open_frames, 12), func(t: float) -> void:
			ball_sprite.position.y = land.y - sin(t * PI) * 10.0)
		await intro.wait_frames(maxi(0, open_frames - 12))
	else:
		await intro.wait_frames(open_frames)
	prof.frame = prof_frame
	# Todo a la vez: sonido, Pokémon, destello de la Ball y destello blanco.
	intro.play_sound(sound_burst)
	if ball_sprite != null:
		ball_sprite.queue_free()
	mon.position = home + Vector2(0, -drop_pixels)
	mon.modulate.a = 1.0
	mon.visible = true
	if burst:
		BallBurst.play(intro.world, land, BallBurst.resolve(ball), 2)
		intro.log_event("destello de la Ball")
	await intro.flash(flash_color, flash_strength, flash_frames)
	await intro.wait_frames(3)
	await intro.animate_frames(drop_frames, func(t: float) -> void:
		mon.position.y = home.y - drop_pixels * (1.0 - t))
	var p := intro.play_sound(sound_appear)
	await intro.wait_sound(p)
	mon.playing = true
	var c := intro.play_cry(species, cry)
	if wait_cry:
		await intro.wait_sound(c)
	intro.pokemon_idle = idle_replay


func _make_ball(intro: NewGameIntro) -> Sprite2D:
	var id := BallBurst.resolve(ball)
	var s := Sprite2D.new()
	s.name = "IntroBall"
	s.texture = BallBurst.texture(id)
	s.hframes = BallBurst.frame_count(s.texture)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.z_index = 2
	intro.world.add_child(s)
	return s


func describe() -> String:
	return "sacar Pokémon" if action == 0 else "retirar Pokémon"
