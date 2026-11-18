class_name RpgFishing
extends RpgTask
## Pescar con la caña: el evento de Pokémon Black 2 / White 2 (pokebw2 src/ov033/event_fishing.c,
## EventFieldFishing_Callback), con la animación de pesca de pokeemerald (la hoja fishing.png de
## Brendan: 4 fotogramas por dirección; sacar la caña, picada, guardarla).
##   1. El jugador saca la caña (SEQ_SE_FLD_19) y a los 15 fotogramas lanza el sedal. Ya se sabe si
##      picará (BtlSetup_CreateFishing: el % de la tasa de pesca; en agua que burbujea, siempre).
##   2. Si va a picar, espera 30-119 fotogramas; pulsar A antes: «¡Has tirado demasiado pronto!».
##   3. Pica: «!» sobre el jugador y 30 fotogramas para pulsar A. A tiempo: «¡Has pescado un
##      Pokémon!» y combate; tarde: «¡Has tirado demasiado tarde!».
##   4. Si no va a picar, a los 120 fotogramas: «Ni siquiera pican...».
## Al acabar sin combate, guarda la caña y el jugador vuelve a su sitio.

const SHEET := "res://graphics/characters/brendan/fishing.png"
const EXCLAMATION := "res://graphics/field_effects/emotion_exclamation.png"
const SOUND_CAST := "res://audio/sfx/field/fishing_cast.ogg"
## Primer fotograma de la hoja por dirección (sAnim_TakeOutRod*: oeste 0, norte 4, sur 8; este = oeste volteado).
const FIRST_FRAME := {RpgConst.DIR_SOUTH: 8, RpgConst.DIR_NORTH: 4, RpgConst.DIR_WEST: 0, RpgConst.DIR_EAST: 0}

## Textos (claves de res://translations/nova.csv).
const TEXT_LANDED := "FISHING_LANDED"
const TEXT_NO_BITE := "FISHING_NO_BITE"
const TEXT_TOO_EARLY := "FISHING_TOO_EARLY"
const TEXT_TOO_LATE := "FISHING_TOO_LATE"

enum Step { START, TAKE_OUT, CAST, WAIT_BITE, WAIT_HOOK, NO_BITE, MESSAGE, PUT_AWAY, BATTLE }

var map: RpgMap
var rippling := false
var encounter: Dictionary = {}
var step := Step.START
var timer := 0
var result_text := ""
var _sprite: Sprite2D
var _bubble: Sprite2D
var _dir := RpgConst.DIR_SOUTH
var _anim := 0


func _init(m: RpgMap, on_rippling: bool) -> void:
	map = m
	rippling = on_rippling
	keeps_controls = true


func run() -> void:
	var p := map.player
	var a_pressed := (map.new_keys & RpgInput.A) != 0
	match step:
		Step.START:
			_dir = p.facing_direction
			for o in map.objects:
				if o != p:
					o.freeze()
			p.player_freeze()
			p.invisible = true
			_sprite = Sprite2D.new()
			_sprite.texture = load(SHEET) if ResourceLoader.exists(SHEET) else null
			_sprite.hframes = 12
			_sprite.centered = false
			_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_sprite.flip_h = _dir == RpgConst.DIR_EAST
			_sprite.z_as_relative = false
			_sprite.z_index = RpgMap.sprite_z(2, 0)
			_sprite.position = Vector2(p.current_coords * RpgMap.TILE) + Vector2(-8, -16)
			map.add_child(_sprite)
			_play(SOUND_CAST)
			encounter = map.encounters.fishing_encounter(rippling) if map.encounters != null else {}
			_anim = 0
			step = Step.TAKE_OUT
		Step.TAKE_OUT:
			# sAnim_TakeOutRod: 4 fotogramas de 4.
			_frame(mini(_anim / 4, 3))
			_anim += 1
			if _anim >= 16:
				timer = 0
				step = Step.CAST
		Step.CAST:
			timer += 1
			if timer >= 15:
				timer = 0
				if encounter.is_empty():
					step = Step.NO_BITE
				else:
					_anim = randi() % 90 + 30
					step = Step.WAIT_BITE
		Step.WAIT_BITE:
			timer += 1
			if a_pressed:
				_finish(TEXT_TOO_EARLY)
			elif timer >= _anim:
				timer = 0
				_show_bite()
				step = Step.WAIT_HOOK
		Step.WAIT_HOOK:
			timer += 1
			# sAnim_HookedPokemon: fotogramas 2 y 3 de 6.
			_frame(2 + (timer / 6) % 2)
			if a_pressed:
				_hide_bite()
				map.show_message(map.tr(TEXT_LANDED))
				step = Step.BATTLE
			elif timer >= 30:
				_hide_bite()
				_finish(TEXT_TOO_LATE)
		Step.NO_BITE:
			timer += 1
			if a_pressed:
				_finish(TEXT_TOO_EARLY)
			elif timer >= 120:
				_finish(TEXT_NO_BITE)
		Step.MESSAGE:
			if not map.message_box.is_open():
				_anim = 0
				step = Step.PUT_AWAY
		Step.PUT_AWAY:
			# sAnim_PutAwayRod: 3, 2, 1, 0.
			_frame(3 - mini(_anim / 5, 3))
			_anim += 1
			if _anim >= 20:
				_cleanup()
				done = true
				map.release_controls()
		Step.BATTLE:
			if not map.message_box.is_open():
				_cleanup()
				done = true
				map.begin_wild_encounter(encounter)


func _frame(i: int) -> void:
	if _sprite != null:
		_sprite.frame = FIRST_FRAME.get(_dir, 8) + i


func _finish(text: String) -> void:
	result_text = text
	encounter = {}
	if map.encounters != null and rippling:
		map.encounters.clear_spot()
	map.show_message(map.tr(text))
	step = Step.MESSAGE


func _show_bite() -> void:
	if not ResourceLoader.exists(EXCLAMATION):
		return
	_bubble = Sprite2D.new()
	_bubble.texture = load(EXCLAMATION)
	_bubble.centered = false
	_bubble.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bubble.z_as_relative = false
	_bubble.z_index = RpgMap.sprite_z(1, 0)
	_bubble.position = Vector2(map.player.current_coords * RpgMap.TILE) + Vector2(0, -28)
	map.add_child(_bubble)


func _hide_bite() -> void:
	if _bubble != null and is_instance_valid(_bubble):
		_bubble.queue_free()
	_bubble = null


func _cleanup() -> void:
	_hide_bite()
	if _sprite != null and is_instance_valid(_sprite):
		_sprite.queue_free()
	map.player.invisible = false


func _play(path: String) -> void:
	if not ResourceLoader.exists(path):
		return
	var a := AudioStreamPlayer.new()
	a.bus = &"SFX"
	a.stream = load(path)
	map.add_child(a)
	a.play()
	a.finished.connect(a.queue_free)
