extends Node2D
## Pantalla de título por defecto de un proyecto Nova (basada en la intro de
## La Base de Sky / Essentials):
##   1. Splashes que aparecen y desaparecen (se saltan con Aceptar).
##   2. Fondo del título + "Pulsa Enter" parpadeando y música de título.
##   3. Al pulsar Aceptar: fundido de salida y se emite `start_pressed`
##      (y se cambia a `next_scene` si está asignada: el menú de inicio, StartMenu).
## Al empezar aplica los ajustes del jugador (GameSettings: volúmenes, idioma...).

signal start_pressed

## Imágenes de splash, en orden.
@export var splash_textures: Array[Texture2D] = []
## Segundos que se muestra cada splash.
@export var seconds_per_splash: float = 2.0
## Duración de los fundidos (8 ticks a 20 ticks/s en Essentials).
@export var fade_time: float = 0.4
## Duración de un ciclo completo de parpadeo de "Pulsa Enter".
@export var flash_period: float = 2.0
## Escena a la que ir tras pulsar Aceptar (vacío = quedarse aquí).
@export_file("*.tscn") var next_scene: String = ""

enum State { SPLASH, TITLE, LEAVING }

var state: State = State.SPLASH
var skip_requested: bool = false

@onready var splash: Sprite2D = $Splash
@onready var title: Sprite2D = $Title
@onready var press_start: Sprite2D = $Title/PressStart
@onready var music: AudioStreamPlayer = $Music

var flash_tween: Tween


func _ready() -> void:
	GameSettings.ensure()
	# Mientras se ve el título, el simulador de combate se compila y carga sus datos en otro hilo:
	# si no, el primer mapa (sus clases lo arrastran) y el primer combate se paran unos segundos.
	BattleWarmup.start()
	splash.modulate.a = 0.0
	title.modulate.a = 0.0
	if music.stream is AudioStreamOggVorbis:
		(music.stream as AudioStreamOggVorbis).loop = true
	_run_intro()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_accept") or event.is_echo():
		return
	get_viewport().set_input_as_handled()
	match state:
		State.SPLASH:
			skip_requested = true
		State.TITLE:
			_leave_title()


func _run_intro() -> void:
	for texture in splash_textures:
		if texture == null:
			continue
		skip_requested = false
		splash.texture = texture
		await _fade(splash, 1.0)
		var elapsed: float = 0.0
		while elapsed < seconds_per_splash and not skip_requested:
			await get_tree().process_frame
			elapsed += get_process_delta_time()
		await _fade(splash, 0.0)
	_open_title()


func _open_title() -> void:
	press_start.modulate.a = 1.0
	await _fade(title, 1.0)
	state = State.TITLE
	music.play()
	_start_flashing()


func _start_flashing() -> void:
	# Igual que Essentials: se apaga en el 20%-60% del ciclo y vuelve en el 60%-100%.
	flash_tween = create_tween().set_loops()
	flash_tween.tween_interval(flash_period * 0.2)
	flash_tween.tween_property(press_start, "modulate:a", 0.0, flash_period * 0.4)
	flash_tween.tween_property(press_start, "modulate:a", 1.0, flash_period * 0.4)


func _leave_title() -> void:
	state = State.LEAVING
	if flash_tween != null:
		flash_tween.kill()
	var music_tween := create_tween()
	music_tween.tween_property(music, "volume_db", -40.0, 1.0)
	await _fade(title, 0.0)
	await music_tween.finished
	music.stop()
	start_pressed.emit()
	if not next_scene.is_empty():
		get_tree().change_scene_to_file(next_scene)


func _fade(node: CanvasItem, alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(node, "modulate:a", alpha, fade_time)
	await tween.finished
