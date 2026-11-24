@tool
class_name IntroStepStarter
extends NewGameIntroStep
## Elegir el Pokémon inicial, como el evento de B2W2 (aspertia_city.s, L_0538): «¡Ta-chán! Aquí dentro
## está el Pokémon que será tu compañero», fundido a negro, la caja con los tres (EleccionInicial,
## callPoke3Select), fundido desde blanco, «¡X eligió a Y!» con la fanfarria SEQ_ME_POKEGET y el mote.
## Los Pokémon, el nivel y el rival son de `config` (data/inicial/inicial.tres por defecto).

## La configuración (vacía = data/inicial/inicial.tres).
@export var config: ConfigInicial
## Lo que se dice antes de abrir la caja.
@export_multiline var lines: PackedStringArray = ["¡Ta-chán! Aquí dentro está el Pokémon que será tu compañero."]
## Fundidos a negro antes de la caja y desde blanco al volver (FadeOutBlackQ / FadeInWhiteQ).
@export_range(0, 600) var fade_frames := 16
## Escena de la caja (vacía = scenes/system/eleccion_inicial.tscn).
@export var scene: PackedScene


func run(intro: NewGameIntro) -> void:
	var cfg := config if config != null else ConfigInicial.cargar()
	for line in lines:
		await intro.say(intro.format_text(line))
	intro.clear_text()
	if fade_frames > 0:
		await intro.fade_screen(1.0, Color.BLACK, fade_frames)
	var capa := CanvasLayer.new()
	capa.layer = 40
	intro.add_child(capa)
	var e: EleccionInicial = (scene if scene != null else load(EleccionInicial.ESCENA) as PackedScene).instantiate()
	e.config = cfg
	capa.add_child(e)
	e.ejecutar()
	var i: int = await e.elegido
	capa.queue_free()
	intro.log_event("inicial %s" % cfg.especie(i))
	if fade_frames > 0:
		intro.fade_screen(1.0, Color.WHITE, 0)
		await intro.fade_screen(0.0, Color.WHITE, fade_frames)
	await EleccionInicial.recibir(intro, cfg, i, {
		"decir": func(t: String) -> void: await intro.say(t),
		"preguntar": func(t: String) -> bool:
			return await intro.ask(t, PackedStringArray(["Sí", "No"])) == 0,
	})
	intro.clear_text()


func describe() -> String:
	return "inicial"
