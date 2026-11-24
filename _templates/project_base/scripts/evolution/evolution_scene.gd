class_name EvolutionScene
extends Control
## Escena de evolución (scenes/evolution/evolution_scene.tscn), con los recursos de Pokémon
## Black 2 / White 2 (pokebw2 res/graphics/evolution_demo: rayas del fondo, brillo, destellos,
## rayos y anillos; tools/rpg/build_evolution_assets.py) y la música de Essentials.
##
## Secuencia (B2W2 evolution_demo_view.c / Essentials PokemonEvolutionScene):
##   1. Aparece el Pokémon, grita y «¿Eh? ¡X está evolucionando!».
##   2. Se vuelve blanco (16 pasos, MCSS_StartFade a blanco).
##   3. Metamorfosis: las siluetas blancas de la forma vieja y la nueva se alternan cada vez más
##      rápido entre destellos, rayos y anillos, con el fondo de rayas moviéndose.
##      Con B (si can_cancel) se cancela, como en los juegos al subir de nivel.
##   4. Destello blanco, aparece la nueva forma, se le quita el blanco y grita.
##   5. «¡Enhorabuena! ¡Tu X ha evolucionado en Y!» y los movimientos que aprende.
##
## Todo se cambia en el inspector (colores, texturas, música, textos, tiempos) o en los nodos.
## Callbacks: las señales y `before_evolve` (func(pkmn, evo) -> bool, false la impide) y
## `custom_sequence` (func(scene) con await: sustituye la metamorfosis).
##
##   var scene := EvolutionScene.open_overlay(self, pkmn, evo)
##   var evolved: bool = await scene.finished

signal started(pkmn: PartyPokemon, evo: Evolution)
signal canceled(pkmn: PartyPokemon)
signal evolved(pkmn: PartyPokemon, from_species: String, into: String)
signal move_learned(pkmn: PartyPokemon, move_id: String)
signal finished(did_evolve: bool)

const DEFAULT_SCENE := "res://scenes/evolution/evolution_scene.tscn"

@export_group("Aspecto")
@export var background_color := Color(0.02, 0.05, 0.12)
@export var stripes_color := Color(0.3, 0.6, 1.0, 0.35)
@export var glow_color := Color(0.6, 0.85, 1.0, 0.9)
@export var particle_color := Color(1.0, 1.0, 1.0)
@export var sprite_scale := 2.0
@export var sparkle_texture: Texture2D
@export var ray_texture: Texture2D
@export var ring_texture: Texture2D

@export_group("Sonido")
@export var music: AudioStream
@export var start_jingle: AudioStream
@export var success_jingle: AudioStream
@export var play_cries := true

@export_group("Tiempos")
## Pasos de la metamorfosis (cambios entre las dos siluetas).
@export_range(2, 40) var morph_steps := 16
## Duración del primer y del último cambio (se acelera).
@export var morph_slow := 0.55
@export var morph_fast := 0.06
@export var whiten_time := 0.55
@export var message_time := 1.6

@export_group("Textos")
@export var text_evolving := "¿Eh? ¡%s está evolucionando!"
@export var text_evolved := "¡Enhorabuena! ¡Tu %s ha evolucionado en %s!"
@export var text_canceled := "¿Eh? %s ha dejado de evolucionar."
@export var text_learned := "¡%s ha aprendido %s!"
@export var text_shedinja := "¡%s se ha unido al equipo!"

## Puede cancelarse con B. -1 = según el flag evolution_cancel (solo evoluciones por nivel).
var can_cancel := false
## func(pkmn, evo) -> bool: false impide la evolución (se cancela).
var before_evolve: Callable
## func(scene) con await: sustituye la metamorfosis (paso 3).
var custom_sequence: Callable

var pkmn: PartyPokemon
var evo: Evolution
var ctx: Dictionary = {}
var result: Dictionary = {}
var _cancel_requested := false
var _prev := 0
var _a := false
var _particle_time := 0.0
var _spawning := false

@onready var _before: AnimatedSpeciesRect = %Before
@onready var _after: AnimatedSpeciesRect = %After
@onready var _msg: Label = %MessageLabel


## Abre la escena encima de `host` en su CanvasLayer (se borra al terminar).
static func open_overlay(host: Node, p: PartyPokemon, e: Evolution, context: Dictionary = {},
		cancelable: int = -1, scene_path: String = DEFAULT_SCENE) -> EvolutionScene:
	var layer := CanvasLayer.new()
	layer.layer = 60
	host.add_child(layer)
	var s: EvolutionScene = (load(scene_path) as PackedScene).instantiate()
	layer.add_child(s)
	s.finished.connect(func(_ok: bool) -> void: layer.queue_free())
	s.play.call_deferred(p, e, context, cancelable)
	return s


func _ready() -> void:
	RpgInput.ensure_actions()
	(%Background as ColorRect).color = background_color
	(%Stripes as TextureRect).modulate = stripes_color
	(%Glow as TextureRect).modulate = Color(glow_color, 0.0)
	for r in [_before, _after]:
		r.material = BattleAnimPlayer.material_for(0)
		r.display_scale = sprite_scale
	_after.visible = false
	(%Flash as ColorRect).color = Color(1, 1, 1, 0)
	# Abierta sola (F6 o la pestaña Escenas de Nova): demostración con Eevee y la Piedra Fuego.
	if get_parent() == get_tree().root:
		_demo.call_deferred()


func _demo() -> void:
	var p := PartyPokemon.create("eevee", 25)
	var e := Evolutions.item_target(p, &"firestone")
	if e == null:
		return
	play(p, e, {}, 1)
	await finished
	get_tree().quit()


## Juega la evolución entera. cancelable: 1 sí, 0 no, -1 según el flag evolution_cancel.
func play(p: PartyPokemon, e: Evolution, context: Dictionary = {}, cancelable: int = -1) -> void:
	pkmn = p
	evo = e
	ctx = context
	can_cancel = (GameFlags.is_on("evolution_cancel") and e.method in Evolutions.LEVEL_METHODS) if cancelable < 0 else cancelable == 1
	_set_sprite(_before, p.species, p.shiny)
	_set_sprite(_after, e.into, p.shiny)
	_prev = RpgInput.read_held()
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.4)
	await tw.finished
	started.emit(p, e)
	_play_music(start_jingle)
	_cry(p.species)
	await _say(text_evolving % p.display_name())
	if before_evolve.is_valid() and not before_evolve.call(p, e):
		await _finish_canceled()
		return
	_play_music(music)
	await _whiten(_before, 1.0)
	if custom_sequence.is_valid():
		await custom_sequence.call(self)
	else:
		await _morph()
	if _cancel_requested:
		await _finish_canceled()
		return
	await _reveal()


## Pone la especie (animada si hay hoja, SpeciesSprites) centrada en %SpriteSpot.
func _set_sprite(r: AnimatedSpeciesRect, species: String, shiny := false) -> void:
	r.set_species(species, false, shiny)
	if r.texture == null:
		r.set_sheet(_placeholder())
	r.pivot_offset = r.size / 2.0
	r.position = %SpriteSpot.position - r.size / 2.0
	r.set_meta("base_scale", r.scale)


func _full(r: AnimatedSpeciesRect) -> Vector2:
	return r.get_meta("base_scale", Vector2.ONE * sprite_scale)


static var _ph: Texture2D
func _placeholder() -> Texture2D:
	if _ph == null:
		var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
		for y in 64:
			for x in 64:
				var d := Vector2(x - 32, (y - 36) * 1.2).length()
				img.set_pixel(x, y, Color(0.2, 0.25, 0.35, 1.0) if d < 26 else Color(0, 0, 0, 0))
		_ph = ImageTexture.create_from_image(img)
	return _ph


func _whiten(r: TextureRect, to: float, t: float = -1.0) -> void:
	var mat := r.material as ShaderMaterial
	var from: float = (mat.get_shader_parameter("flash_color") as Vector4).w if mat.get_shader_parameter("flash_color") is Vector4 else 0.0
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void: mat.set_shader_parameter("flash_color", Vector4(1, 1, 1, k)), from, to,
		whiten_time if t < 0.0 else t)
	await tw.finished


## Paso 3: las dos siluetas se alternan cada vez más rápido, con partículas.
func _morph() -> void:
	var glow := %Glow as TextureRect
	var gt := create_tween()
	gt.tween_property(glow, "modulate:a", glow_color.a, 0.6)
	_after.visible = true
	(_after.material as ShaderMaterial).set_shader_parameter("flash_color", Vector4(1, 1, 1, 1))
	_after.scale = Vector2.ZERO
	_spawning = true
	for i in morph_steps:
		if _cancel_requested:
			break
		var k := float(i) / maxf(1.0, morph_steps - 1.0)
		var d := lerpf(morph_slow, morph_fast, pow(k, 0.6))
		var show_after := i % 2 == 0
		var tw := create_tween().set_parallel()
		tw.tween_property(_before, "scale", _full(_before) * (0.0 if show_after else 1.0), d)
		tw.tween_property(_after, "scale", _full(_after) * (1.0 if show_after else 0.0), d)
		await tw.finished
	# Al terminar (o cancelar), se queda la forma vieja grande y la nueva escondida.
	if _cancel_requested:
		var back := create_tween().set_parallel()
		back.tween_property(_before, "scale", _full(_before), 0.25)
		back.tween_property(_after, "scale", Vector2.ZERO, 0.25)
		await back.finished
	_spawning = false
	var go := create_tween()
	go.tween_property(glow, "modulate:a", 0.0, 0.4)


func _reveal() -> void:
	var flash := %Flash as ColorRect
	var tw := create_tween()
	tw.tween_property(flash, "color:a", 1.0, 0.25)
	await tw.finished
	_before.visible = false
	_after.visible = true
	_after.scale = _full(_after)
	var from_species := pkmn.species
	var from_name := pkmn.display_name()
	result = Evolutions.evolve(pkmn, evo, ctx)
	tw = create_tween()
	tw.tween_property(flash, "color:a", 0.0, 0.5)
	await tw.finished
	await _whiten(_after, 0.0, 0.6)
	_stop_music()
	_cry(pkmn.species)
	_play_music(success_jingle)
	evolved.emit(pkmn, from_species, pkmn.species)
	var into_name := BattleDex.get_species(pkmn.species).name if BattleDex.get_species(pkmn.species) else pkmn.species
	await _say(text_evolved % [from_name, into_name], true)
	for mv in result.get("learned", []):
		move_learned.emit(pkmn, mv)
		await _say(text_learned % [pkmn.display_name(), ItemEffects.move_name(mv)], true)
	# Con cuatro movimientos: olvidar uno (la ficha en modo olvidar) o desistir (AprenderMovimiento).
	for mv in result.get("aprender", []):
		if await AprenderMovimiento.aprender(self, pkmn, String(mv), {
				"decir": func(t: String) -> void: await _say(t, true),
				"preguntar": func(t: String) -> bool:
					_msg.text = t
					return await AprenderMovimiento.si_no(self),
				}):
			move_learned.emit(pkmn, mv)
	var shed: PartyPokemon = result.get("shedinja", null)
	if shed != null:
		var party: Variant = ctx.get("party_data", PlayerData.current)
		if party is PlayerData and (party as PlayerData).add_to_party(shed):
			await _say(text_shedinja % shed.display_name(), true)
	await _close(true)


func _finish_canceled() -> void:
	_stop_music()
	await _whiten(_before, 0.0, 0.4)
	_cry(pkmn.species)
	canceled.emit(pkmn)
	await _say(text_canceled % pkmn.display_name(), true)
	await _close(false)


func _close(did: bool) -> void:
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.4)
	await tw.finished
	_stop_music()
	finished.emit(did)


## Mensaje: espera message_time o A (wait_a: hasta pulsar A, con un máximo).
func _say(text: String, wait_a: bool = false) -> void:
	_msg.text = text
	_a = false
	var t := 0.0
	var limit := message_time * (2.5 if wait_a else 1.0)
	while t < limit and not (_a and t > 0.2):
		await get_tree().process_frame
		t += get_process_delta_time()


func _process(delta: float) -> void:
	var held := RpgInput.read_held()
	var keys := held & ~_prev
	_prev = held
	if keys & RpgInput.A:
		_a = true
	if keys & RpgInput.B and can_cancel and _spawning:
		_cancel_requested = true
	# Fondo de rayas en movimiento (más rápido durante la metamorfosis).
	var st := %Stripes as TextureRect
	st.position.y += delta * (60.0 if _spawning else 14.0)
	if st.position.y >= 0.0:
		st.position.y -= 64.0
	if _spawning:
		_particle_time += delta
		while _particle_time > 0.07:
			_particle_time -= 0.07
			_spawn_particle()


## Destellos que salen del centro, rayos que giran y anillos que se abren.
func _spawn_particle() -> void:
	var layer := %Particles as Control
	var center: Vector2 = %SpriteSpot.position
	var r := TextureRect.new()
	var kind := randi() % 6
	r.texture = ring_texture if kind == 0 else (ray_texture if kind == 1 else sparkle_texture)
	if r.texture == null:
		return
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.modulate = particle_color
	var size := r.texture.get_size()
	r.size = size
	r.pivot_offset = size / 2.0
	r.position = center - size / 2.0
	layer.add_child(r)
	var tw := create_tween().set_parallel()
	if kind == 0:
		r.scale = Vector2.ONE * 0.2
		tw.tween_property(r, "scale", Vector2.ONE * 4.0, 0.7)
		tw.tween_property(r, "modulate:a", 0.0, 0.7)
	elif kind == 1:
		r.rotation = randf() * TAU
		r.scale = Vector2(1.5, 2.5)
		tw.tween_property(r, "rotation", r.rotation + 1.2, 0.6)
		tw.tween_property(r, "modulate:a", 0.0, 0.6)
	else:
		var dir := Vector2.RIGHT.rotated(randf() * TAU)
		r.scale = Vector2.ONE * randf_range(0.25, 0.6)
		tw.tween_property(r, "position", r.position + dir * randf_range(90, 170), 0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(r, "modulate:a", 0.0, 0.8)
	tw.chain().tween_callback(r.queue_free)


func _cry(species: String) -> void:
	if not play_cries:
		return
	var s := BattleStageView.species_cry(species)
	if s != null:
		(%Cry as AudioStreamPlayer).stream = s
		(%Cry as AudioStreamPlayer).play()


func _play_music(stream: AudioStream) -> void:
	if stream == null:
		return
	var m := %Music as AudioStreamPlayer
	if "loop" in stream:
		stream.set("loop", stream == music)
	m.stream = stream
	m.play()


func _stop_music() -> void:
	(%Music as AudioStreamPlayer).stop()
