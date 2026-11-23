class_name RpgFieldEffects
extends Node2D
## Efectos de campo del RPG base, port de pokeemerald/src/field_effect_helpers.c:
##   - sombra al saltar (FldEff_Shadow / UpdateShadowFieldEffect)
##   - polvo y salpicaduras al aterrizar (FldEff_Dust, FldEff_JumpSmallSplash/BigSplash,
##     FldEff_JumpTallGrass/LongGrass; UpdateJumpImpactEffect)
##   - el Pokémon de Surf con su balanceo (FldEff_SurfBlob / UpdateSurfBlobFieldEffect)
##   - los globos de emoción («!», «?», nota, «...», corazón) de B2W2 (fldeff_emotion_bubble.c)
## Los gráficos son los de pokeemerald (y los globos, de B2W2), en res://graphics/field_effects/.

const BOB_NONE := 0
const BOB_PLAYER_AND_MON := 1
const BOB_JUST_MON := 2
const GRAPHICS_DIR := "res://graphics/field_effects/"

## sAnim_* de field_effect_objects.h: [fotograma, duración] (+ hflip)
const ANIM_DUST := [[[0, 8, false], [1, 8, false], [2, 8, false], [RpgSprite.ANIM_END]]]
const ANIM_SMALL_SPLASH := [[[0, 4, false], [1, 4, false], [2, 4, false], [RpgSprite.ANIM_END]]]
const ANIM_FOUR_8 := [[[0, 8, false], [1, 8, false], [2, 8, false], [3, 8, false], [RpgSprite.ANIM_END]]]
const ANIM_LONG_GRASS := [[[0, 4, false], [1, 4, false], [2, 8, false], [3, 8, false], [4, 8, false], [5, 8, false], [RpgSprite.ANIM_END]]]
const ANIM_STILL := [[[0, 1, false], [RpgSprite.ANIM_END]]]
const ANIM_SURF_BLOB := [
	[[0, 1, false], [RpgSprite.ANIM_JUMP, 0]], [[1, 1, false], [RpgSprite.ANIM_JUMP, 0]],
	[[2, 1, false], [RpgSprite.ANIM_JUMP, 0]], [[2, 1, true], [RpgSprite.ANIM_JUMP, 0]],
]
## sShadowEffectTemplateIds / gShadowVerticalOffsets por RpgObjectGraphics.ShadowSize
const SHADOW_FILES := ["shadow_small.png", "shadow_medium.png", "shadow_large.png", "shadow_extra_large.png"]
const SHADOW_SIZES := [Vector2i(8, 8), Vector2i(16, 8), Vector2i(32, 8), Vector2i(64, 32)]
const SHADOW_VERTICAL_OFFSETS := [4, 4, 4, 16]

## Globos de emoción (EMOTION_BUBBLE_* de pokebw2; el corazón es de pokeemerald).
const EMOTION_EXCLAMATION := 0
const EMOTION_QUESTION := 1
const EMOTION_NOTE := 2
const EMOTION_ELLIPSIS := 3
const EMOTION_HEART := 4
const EMOTION_NAMES := ["exclamation", "question", "note", "ellipsis", "heart"]
## FldeffEmotionBubble_PlaySe: SEQ_SE_FLD_07, SYS_62, SYS_63; el «...» y el corazón no suenan. Un
## RpgMap.sound_effects["emote_<nombre>"] manda sobre el archivo.
const EMOTION_SOUNDS := ["res://audio/sfx/field/emote_exclamation.ogg", "res://audio/sfx/field/emote_question.ogg",
	"res://audio/sfx/field/emote_note.ogg", "", ""]
## FldeffEmotionBubble_StepAnimation (a 30 fps): sube con velocidad 6 que baja de 2 en 2 hasta volver
## a 0 (alturas 6, 10, 12, 12, 10, 6, 0) y se queda 30 fotogramas. Aquí, a 60 por segundo, cada
## altura dura 2 fotogramas y la espera 60.
const EMOTION_HOP := [6, 10, 12, 12, 10, 6, 0]
const EMOTION_WAIT := 60
## Altura del globo sobre los pies del personaje (VecFx32 offset = {0, 22, 0}): su centro queda
## 6 px por encima de la cabeza de un sprite de 32.
const EMOTION_ABOVE_HEAD := 6
## Efectos de sonido de playse sin RpgMap.sound_effects: <nombre>.ogg en esta carpeta.
const SE_DIR := "res://audio/sfx/field/"
## La máquina del Centro Pokémon (pokecenter_heal): nombre de su nodo en el mapa, la fanfarria
## (SEQ_ME_ASA, 0x514) y el sonido de cada Ball (SEQ_SE_BOWA1, 0x568); tools/rpg/build_pokecenter_sounds.py.
const HEAL_MACHINE_NODE := "MaquinaCuracion"
const HEAL_FANFARE := "res://audio/me/heal.ogg"
const HEAL_BALL_SE := "res://audio/sfx/field/pokecenter_ball.ogg"
const HEAL_MAX_BALLS := 6
const HEAL_BALL_INTERVAL := 15
const HEAL_ANIM_DELAY := 10
## Sin fanfarria, lo que dura la animación (fotogramas); y el parpadeo de las Balls.
const HEAL_MIN_FRAMES := 60
const HEAL_BLINK_FRAMES := 8
## POKECEN_HEAL_MONSBALL_POSITIONS (x, z del 3D de B2W2 en px) respecto a la máquina.
const HEAL_BALL_OFFSETS: Array[Vector2] = [Vector2(-4, -3), Vector2(4, -3), Vector2(9, 4), Vector2(4, 8), Vector2(-4, 8), Vector2(-9, 4)]


class Effect:
	extends RefCounted
	var kind: StringName
	var sprite := RpgSprite.new()   # x, y = centro del sprite (como en el GBA)
	var node: Sprite2D
	var frame_size: Vector2i
	var owner: ObjectEvent
	var subpriority: int = 0
	var bob_state: int = BOB_NONE
	var velocity: int = -1
	var timer: int = 0
	var interval_idx: int = 0
	var prev := Vector2i(-1, -1)
	var y_offset: int = 0
	var alive: bool = true


var map: RpgMap
var effects: Array[Effect] = []
var _textures: Dictionary = {}
var _audio: AudioStreamPlayer
## Las Balls que hay ahora en la máquina del Centro (pokecenter_heal).
var heal_balls: Array[Sprite2D] = []


func _init(m: RpgMap = null) -> void:
	map = m
	name = "FieldEffects"


func _texture(file: String) -> Texture2D:
	if not _textures.has(file):
		var path := GRAPHICS_DIR + file
		_textures[file] = load(path) if ResourceLoader.exists(path) else null
	return _textures[file]


func _create(kind: StringName, file: String, frame_size: Vector2i, anims: Array, center: Vector2i, subpriority: int) -> Effect:
	var e := Effect.new()
	e.kind = kind
	e.frame_size = frame_size
	e.sprite.anims = anims
	e.sprite.x = center.x
	e.sprite.y = center.y
	e.subpriority = subpriority
	e.node = Sprite2D.new()
	e.node.texture = _texture(file)
	e.node.centered = true
	e.node.region_enabled = true
	e.node.z_as_relative = false
	e.node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(e.node)
	effects.append(e)
	_sync(e)
	return e


func stop(e: Effect) -> void:
	if e == null or not e.alive:
		return
	e.alive = false
	effects.erase(e)
	if is_instance_valid(e.node):
		e.node.queue_free()


## Un fotograma: callbacks de los sprites de efecto + animación (AnimateSprites).
func update() -> void:
	for e in effects.duplicate():
		match e.kind:
			&"shadow":
				_update_shadow(e)
			&"surf_blob":
				_update_surf_blob(e)
			&"emotion":
				_update_emotion(e)
			_:
				# UpdateJumpImpactEffect: se destruye al terminar la animación
				if e.sprite.anim_ended:
					stop(e)
					continue
		if e.alive:
			e.sprite.animate()
			_sync(e)


func _sync(e: Effect) -> void:
	if not is_instance_valid(e.node):
		return
	e.node.position = Vector2(e.sprite.x + e.sprite.x2, e.sprite.y + e.sprite.y2)
	var cols := 1
	if e.node.texture != null:
		cols = maxi(1, int(e.node.texture.get_width()) / e.frame_size.x)
	var f := e.sprite.image_value
	e.node.region_rect = Rect2(Vector2((f % cols) * e.frame_size.x, (f / cols) * e.frame_size.y), e.frame_size)
	e.node.flip_h = e.sprite.h_flip
	e.node.visible = not e.sprite.invisible
	e.node.z_index = RpgMap.sprite_z(e.sprite.priority, e.subpriority)


# --- Sombra -----------------------------------------------------------------

## FldEff_Shadow
func start_shadow(obj: ObjectEvent) -> Effect:
	var size: int = obj.graphics.shadow_size if obj.graphics != null else 1
	var e := _create(&"shadow", SHADOW_FILES[size], SHADOW_SIZES[size], ANIM_STILL, Vector2i.ZERO, 148)
	e.owner = obj
	var h: int = obj.graphics.frame_size.y if obj.graphics != null else 32
	e.y_offset = (h >> 1) - SHADOW_VERTICAL_OFFSETS[size]
	_update_shadow(e)
	return e


## UpdateShadowFieldEffect
func _update_shadow(e: Effect) -> void:
	var o := e.owner
	var MB := RpgMetatileBehavior
	var center := _object_center(o)
	e.sprite.priority = o.sprite.priority
	e.sprite.x = center.x
	e.sprite.y = center.y + e.y_offset
	if not o.active or not o.has_shadow or MB.MetatileBehavior_IsPokeGrass(o.current_metatile_behavior) \
			or MB.MetatileBehavior_IsSurfableWaterOrUnderwater(o.current_metatile_behavior) \
			or MB.MetatileBehavior_IsSurfableWaterOrUnderwater(o.previous_metatile_behavior) \
			or MB.MetatileBehavior_IsReflective(o.current_metatile_behavior) \
			or MB.MetatileBehavior_IsReflective(o.previous_metatile_behavior):
		stop(e)


## Centro del sprite del objeto en el GBA (sin x2/y2): x + 8, y + 16 - alto/2.
static func _object_center(o: ObjectEvent) -> Vector2i:
	var h: int = o.graphics.frame_size.y if o.graphics != null else 32
	return Vector2i(o.sprite.x + 8, o.sprite.y + 16 - h / 2)


# --- Aterrizajes --------------------------------------------------------------

func on_begin_step(_o: ObjectEvent) -> void:
	pass


## GetGroundEffectFlags_JumpLanding + DoFlaggedGroundEffects
func on_finish_step(o: ObjectEvent) -> void:
	if not o.landing_jump or o.disable_jump_landing_ground_effect:
		return
	var b := o.current_metatile_behavior
	var MB := RpgMetatileBehavior
	var tile := Vector2i(o.current_coords.x * 16, o.current_coords.y * 16)
	var e: Effect
	if MB.MetatileBehavior_IsTallGrass(b):
		e = _create(&"impact", "jump_tall_grass.png", Vector2i(16, 8), ANIM_FOUR_8, tile + Vector2i(8, 12), 0)
	elif MB.MetatileBehavior_IsLongGrass(b):
		e = _create(&"impact", "jump_long_grass.png", Vector2i(16, 16), ANIM_LONG_GRASS, tile + Vector2i(8, 8), 0)
	elif MB.MetatileBehavior_IsPuddle(b) or MB.MetatileBehavior_IsShallowFlowingWater(b):
		e = _create(&"impact", "jump_small_splash.png", Vector2i(16, 8), ANIM_SMALL_SPLASH, tile + Vector2i(8, 12), 0)
	elif MB.MetatileBehavior_IsSurfableWaterOrUnderwater(b):
		e = _create(&"impact", "jump_big_splash.png", Vector2i(16, 16), ANIM_FOUR_8, tile + Vector2i(8, 8), 0)
	else:
		e = _create(&"impact", "ground_impact_dust.png", Vector2i(16, 8), ANIM_DUST, tile + Vector2i(8, 12), 0)
	e.sprite.priority = o.sprite.priority


# --- Surf ---------------------------------------------------------------------

## FldEff_SurfBlob
func start_surf_blob(player: ObjectEvent, tile: Vector2i) -> Effect:
	var e := _create(&"surf_blob", "surf_blob.png", Vector2i(32, 32), ANIM_SURF_BLOB, tile * 16 + Vector2i(8, 8), 150)
	e.owner = player
	e.velocity = -1
	e.prev = Vector2i(-1, -1)
	return e


## UpdateSurfBlobFieldEffect
func _update_surf_blob(e: Effect) -> void:
	var p := e.owner
	# SynchronizeSurfAnim
	var anims := [0, 0, 1, 2, 3, 0, 0, 1, 1]
	e.sprite.start_anim_if_different(anims[p.movement_direction])
	# SynchronizeSurfPosition
	var x := p.current_coords.x
	var y := p.current_coords.y
	if e.sprite.y2 == 0 and (x != e.prev.x or y != e.prev.y):
		e.interval_idx = 0
		e.prev = Vector2i(x, y)
		for d in range(RpgConst.DIR_SOUTH, RpgConst.DIR_EAST + 1):
			var n := e.prev + ObjectEvent.dir_vector(d)
			if map.get_elevation_at(n.x, n.y) == RpgConst.ELEVATION_DEFAULT:
				e.interval_idx += 1
				break
	# UpdateBobbingEffect
	if e.bob_state != BOB_NONE:
		e.timer = (e.timer + 1) & 0xFFFF
		if (e.timer & [3, 7][e.interval_idx]) == 0:
			e.sprite.y2 += e.velocity
		if (e.timer & 15) == 0:
			e.velocity = -e.velocity
		if e.bob_state != BOB_JUST_MON:
			p.sprite.y2 = e.sprite.y2
			var c := _object_center(p)
			e.sprite.x = c.x
			e.sprite.y = c.y + 8
	e.sprite.priority = p.sprite.priority


# --- Globos de emoción (fldeff_emotion_bubble.c de pokebw2) -------------------

## FldeffEmotionBubble_StartHeld: un globo (EMOTION_*) sobre la cabeza de `o`, con su sonido. Da un
## saltito, se queda un momento y se va solo (`alive` pasa a false); también si `o` desaparece.
func start_emotion_bubble(o: ObjectEvent, kind: int, play_sound := true) -> Effect:
	kind = clampi(kind, 0, EMOTION_NAMES.size() - 1)
	var file := "emotion_bubble_%s.png" % EMOTION_NAMES[kind]
	if _texture(file) == null and kind == EMOTION_EXCLAMATION:
		file = "emotion_exclamation.png"   # el de pokeemerald (la pesca), si faltan los de B2W2
	var e := _create(&"emotion", file, Vector2i(16, 16), ANIM_STILL, Vector2i.ZERO, 0)
	e.owner = o
	e.sprite.priority = 0
	_place_emotion(e)
	if play_sound:
		play_emotion_sound(kind)
	return e


## Los globos de emoción en marcha (de un objeto, o de todos con null).
func emotion_bubbles(o: ObjectEvent = null) -> Array[Effect]:
	var out: Array[Effect] = []
	for e in effects:
		if e.kind == &"emotion" and (o == null or e.owner == o):
			out.append(e)
	return out


func play_emotion_sound(kind: int) -> void:
	var se := StringName("emote_" + EMOTION_NAMES[clampi(kind, 0, EMOTION_NAMES.size() - 1)])
	if map != null and map.sound_effects.has(se):
		play_se(se)
		return
	var path: String = EMOTION_SOUNDS[clampi(kind, 0, EMOTION_SOUNDS.size() - 1)]
	if path.is_empty() or not ResourceLoader.exists(path):
		return
	var a := AudioStreamPlayer.new()
	a.bus = &"SFX"
	a.stream = load(path)
	add_child(a)
	a.finished.connect(a.queue_free)
	a.play()


func _update_emotion(e: Effect) -> void:
	if e.owner == null or not is_instance_valid(e.owner) or not e.owner.is_inside_tree():
		stop(e)
		return
	e.timer += 1
	if e.timer >= EMOTION_HOP.size() * 2 + EMOTION_WAIT:
		stop(e)
		return
	_place_emotion(e)


## Sobre la cabeza del objeto, con la altura del saltito.
func _place_emotion(e: Effect) -> void:
	var o := e.owner
	var h: int = o.graphics.frame_size.y if o.graphics != null else 32
	var hop: int = EMOTION_HOP[e.timer / 2] if e.timer / 2 < EMOTION_HOP.size() else 0
	var feet := o.get_pixel_position()
	e.sprite.x = feet.x + 8
	e.sprite.y = feet.y + 16 - h - EMOTION_ABOVE_HEAD - hop


# --- Sonido -------------------------------------------------------------------

## PlaySE: el AudioStream que el mapa define para el efecto (RpgMap.sound_effects) o, si no,
## res://audio/sfx/field/<efecto>.ogg (playse(SE_PC_ON) -> pc_on.ogg). Sin ninguno, no suena.
func play_se(se: StringName) -> void:
	var stream: AudioStream = null
	if map != null and map.sound_effects.has(se):
		stream = map.sound_effects[se]
	else:
		var path := "%s%s.ogg" % [SE_DIR, se]
		if ResourceLoader.exists(path):
			stream = load(path)
	if stream == null:
		return
	if _audio == null:
		_audio = AudioStreamPlayer.new()
		_audio.bus = &"SFX"
		add_child(_audio)
	_audio.stream = stream
	_audio.play()


# --- Máquina del Centro Pokémon (pokebw2 ov033/event_pokemon_center.c, EventPokeCenHeal) --------

## FLDEFF_POKECENTER_HEAL: una Poké Ball por Pokémon (hasta 6) en la máquina, cada 15 fotogramas y
## con su sonido; 10 fotogramas después de la última, la máquina se anima (aquí las Balls parpadean)
## y suena la fanfarria de curar; al acabar, las Balls se quitan. La máquina es el nodo del mapa
## HEAL_MACHINE_NODE: sus Marker2D hijos son los huecos de las Balls (en orden); sin ellos, los de
## B2W2 alrededor del nodo (POKECEN_HEAL_MONSBALL_POSITIONS). Devuelve la espera (true al acabar).
func pokecenter_heal(count: int) -> Callable:
	var state := {"done": false}
	_pokecenter_heal(clampi(count, 0, HEAL_MAX_BALLS), state)
	return func() -> bool: return state["done"]


func _pokecenter_heal(count: int, state: Dictionary) -> void:
	var machine: Node2D = map.find_child(HEAL_MACHINE_NODE, true, false) as Node2D if map != null else null
	var slots := heal_ball_slots(machine)
	var tex := _heal_ball_texture()
	heal_balls.clear()
	# POKECEN_HEAL_STEP_SPAWN_BALLS: una cada 15 fotogramas (la primera al momento).
	for i in count:
		if i > 0:
			await _physics_frames(HEAL_BALL_INTERVAL)
		var b := Sprite2D.new()
		b.name = "HealBall%d" % (i + 1)
		b.texture = tex
		b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		b.z_as_relative = false
		b.z_index = RpgMap.sprite_z(1, 0)
		b.position = slots[i]
		add_child(b)
		heal_balls.append(b)
		_play_once(HEAL_BALL_SE)
	# POKECEN_HEAL_STEP_START_ANIMATIONS: con frameCounter > 10.
	await _physics_frames(HEAL_ANIM_DELAY + 1)
	var playing := NovaScript.play_fanfare(HEAL_FANFARE)
	# WAIT_ANIMATIONS: las Balls (y la máquina) brillan mientras suena la fanfarria.
	var f := 0
	while (playing and NovaScript.fanfare_playing()) or f < HEAL_MIN_FRAMES:
		await _physics_frames(1)
		f += 1
		for b in heal_balls:
			if is_instance_valid(b):
				b.modulate = Color(1.6, 1.6, 1.6) if (f / HEAL_BLINK_FRAMES) % 2 == 0 else Color.WHITE
	# STEP_FINISH (EventPokeCenHeal_End): se quitan.
	for b in heal_balls:
		if is_instance_valid(b):
			b.queue_free()
	heal_balls.clear()
	state["done"] = true


## Los huecos de las Balls (en coordenadas de este nodo).
func heal_ball_slots(machine: Node2D) -> Array[Vector2]:
	var out: Array[Vector2] = []
	if machine == null:
		var p := map.player.get_pixel_position() if map != null and map.player != null else Vector2.ZERO
		machine = null
		for o in HEAL_BALL_OFFSETS:
			out.append(Vector2(p) + Vector2(8, -40) + o)
		return out
	for c in machine.get_children():
		if c is Marker2D:
			out.append(to_local((c as Marker2D).global_position))
	if out.size() < HEAL_MAX_BALLS:
		out.clear()
		for o in HEAL_BALL_OFFSETS:
			out.append(to_local(machine.global_position) + o)
	return out


## Una Poké Ball de 4×4 (rojo arriba, blanco abajo) dibujada aquí: en la máquina se ve así de pequeña.
func _heal_ball_texture() -> Texture2D:
	if _textures.has("_heal_ball"):
		return _textures["_heal_ball"]
	var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	var red := Color8(232, 48, 48)
	var white := Color8(248, 248, 248)
	var dark := Color8(56, 56, 56)
	var rows := [".rr.", "rrrr", "dwwd", ".ww."]
	for y in 4:
		for x in 4:
			var ch: String = rows[y][x]
			if ch != ".":
				img.set_pixel(x, y, {"r": red, "w": white, "d": dark}[ch])
	var t := ImageTexture.create_from_image(img)
	_textures["_heal_ball"] = t
	return t


func _physics_frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _play_once(path: String) -> void:
	if not ResourceLoader.exists(path):
		return
	var a := AudioStreamPlayer.new()
	a.bus = &"SFX"
	a.stream = load(path)
	add_child(a)
	a.finished.connect(a.queue_free)
	a.play()
