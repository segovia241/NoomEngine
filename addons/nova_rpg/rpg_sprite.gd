class_name RpgSprite
extends RefCounted
## El `struct Sprite` del GBA reducido a lo que usan los objetos del mapa, con su motor de
## animación portado de pokeemerald/src/sprite.c (BeginAnim, ContinueAnim, AnimCmd_*,
## SeekSpriteAnim, StartSpriteAnim). Las animaciones son tablas de comandos (RpgAnims):
##   [imagen, duración, hflip]   ANIMCMD_FRAME
##   [ANIM_JUMP, destino]        ANIMCMD_JUMP
##   [ANIM_END]                  ANIMCMD_END
##   [ANIM_LOOP, veces]          ANIMCMD_LOOP
## Posición en píxeles del mundo: (x, y) es la esquina superior izquierda de la casilla del
## objeto (en el GBA, la de pantalla); x2/y2 son el desplazamiento extra (altura del salto).

const ANIM_LOOP := -3
const ANIM_JUMP := -2
const ANIM_END := -1

var x: int = 0
var y: int = 0
var x2: int = 0
var y2: int = 0
## sprite->data[0..7] (s16)
var data: PackedInt32Array = PackedInt32Array([0, 0, 0, 0, 0, 0, 0, 0])

var anims: Array = []
var anim_num: int = 0
var anim_cmd_index: int = 0
var anim_delay_counter: int = 0
var anim_loop_counter: int = 0
var anim_paused: bool = false
var anim_beginning: bool = true
var anim_ended: bool = false
## Imagen actual (índice en la tabla de imágenes del gráfico) y volteo horizontal.
var image_value: int = 0
var h_flip: bool = false
var invisible: bool = false
## Prioridad de dibujo del GBA (0 = delante de todo, 3 = detrás) y subprioridad.
var priority: int = 2
var subpriority: int = 0


func _cmd() -> Array:
	return anims[anim_num][anim_cmd_index]


## AnimateSprite (solo la parte no afín)
func animate() -> void:
	if anim_beginning:
		_begin_anim()
	else:
		_continue_anim()


## BeginAnim
func _begin_anim() -> void:
	anim_cmd_index = 0
	anim_ended = false
	anim_loop_counter = 0
	var cmd := _cmd()
	if cmd[0] != -1:
		anim_beginning = false
		_apply_frame(cmd)


## ContinueAnim
func _continue_anim() -> void:
	if anim_delay_counter != 0:
		if not anim_paused:
			anim_delay_counter -= 1
		h_flip = _cmd()[2] if _cmd().size() > 2 else false
	elif not anim_paused:
		anim_cmd_index += 1
		var cmd := _cmd()
		match cmd[0]:
			ANIM_LOOP:
				_anim_cmd_loop(cmd)
			ANIM_JUMP:
				anim_cmd_index = cmd[1]
				_apply_frame(_cmd())
			ANIM_END:
				anim_cmd_index -= 1
				anim_ended = true
			_:
				_apply_frame(cmd)


## AnimCmd_frame / parte común de BeginAnim y AnimCmd_jump
func _apply_frame(cmd: Array) -> void:
	var duration: int = cmd[1]
	if duration != 0:
		duration -= 1
	anim_delay_counter = duration & 0x3F   # animDelayCounter:6
	h_flip = cmd[2] if cmd.size() > 2 else false
	image_value = cmd[0]


## AnimCmd_loop -> BeginAnimLoop / ContinueAnimLoop
func _anim_cmd_loop(cmd: Array) -> void:
	if anim_loop_counter != 0:
		anim_loop_counter -= 1
	else:
		anim_loop_counter = cmd[1]
	_jump_to_top_of_loop()
	_continue_anim()


## JumpToTopOfAnimLoop
func _jump_to_top_of_loop() -> void:
	if anim_loop_counter != 0:
		anim_cmd_index -= 1
		while anims[anim_num][anim_cmd_index - 1][0] != ANIM_LOOP:
			if anim_cmd_index == 0:
				break
			anim_cmd_index -= 1
		anim_cmd_index -= 1


## StartSpriteAnim
func start_anim(num: int) -> void:
	anim_num = num
	anim_beginning = true
	anim_ended = false


## StartSpriteAnimIfDifferent
func start_anim_if_different(num: int) -> void:
	if anim_num != num:
		start_anim(num)


## SetAndStartSpriteAnim
func set_and_start_anim(num: int, cmd_index: int) -> void:
	anim_num = num
	anim_paused = false
	seek_anim(cmd_index)


## SeekSpriteAnim
func seek_anim(cmd_index: int) -> void:
	var temp := anim_paused
	anim_cmd_index = cmd_index - 1
	anim_delay_counter = 0
	anim_beginning = false
	anim_ended = false
	anim_paused = false
	_continue_anim()
	if anim_delay_counter != 0:
		anim_delay_counter += 1
	anim_paused = temp
