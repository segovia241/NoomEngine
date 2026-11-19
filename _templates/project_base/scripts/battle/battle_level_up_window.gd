class_name BattleLevelUpWindow
extends Control
## Ventana de subida de nivel del combate (scenes/battle/battle_level_up_window.tscn), la de
## Pokémon Black 2 / White 2 (pokebw2 src/ov167/btlv_scu.c, BtlvScu_LevelUpWin*, y btl_client.c,
## BattleClient_ScExpGain):
##   1. show_gains: aparece con lo que ha subido cada característica («PS +3», mensaje 0x10 de
##      BtlString_FormatLevelUpGains: la cifra a la derecha, con su signo).
##   2. show_stats: pasa a los valores nuevos (mensaje 0x11, BtlString_FormatLevelUpStats).
##   3. close: se va.
## La escena de combate espera A o B entre un paso y otro.
##
## En B2W2 es una ventana de 10×12 casillas (80×96) a la derecha de la pantalla de arriba que sale
## y se va de golpe (mueve su fondo); su sonido es SEQ_SE_MESSAGE, que en B2W2 es mudo.
## Va a escala de la DS y la escena de combate la amplía ×2.
##
## Todo es editable en la escena (estilo del marco, fuente, colores, tamaño, posición en
## battle_scene.tscn); los textos de cada fila son `stat_names`. Las filas son los hijos de
## %Rows, en el orden de STATS: cada una tiene un Label «Name» y otro «Value».
##
##   await win.show_gains({"hp": 3, "atk": 2, ...})
##   await win.show_stats({"hp": 45, "atk": 30, ...})
##   await win.close()

signal opened
signal closed

const STATS := ["hp", "atk", "def", "spa", "spd", "spe"]

## Nombre de cada fila (en el orden de STATS).
@export var stat_names: Dictionary = {"hp": "PS máx.", "atk": "Ataque", "def": "Defensa",
	"spa": "At. Esp.", "spd": "Def. Esp.", "spe": "Velocidad"}
## Formato de las subidas (B2W2: «+N»).
@export var gain_format := "+%d"
## Segundos que tarda en entrar o salir deslizándose (0 = de golpe, como en B2W2).
@export var slide_time := 0.0
## Hacia dónde se va al deslizarse (en píxeles de la ventana).
@export var slide_offset := Vector2(96, 0)
## Sonido al abrir, al pasar a los valores y al cerrar (SEQ_SE_MESSAGE; en B2W2 no suena).
@export var sound_open: AudioStream
@export var sound_stats: AudioStream
@export var sound_close: AudioStream

var _home := Vector2.ZERO
var _tween: Tween


func _ready() -> void:
	_home = position
	visible = false


## Abre la ventana con lo que ha subido cada característica: {"hp": 3, "atk": 2...}.
func show_gains(gains: Dictionary) -> void:
	_fill(gains, true)
	_play(sound_open)
	visible = true
	if slide_time > 0.0:
		position = _home + slide_offset
		await _slide_to(_home)
	else:
		position = _home
	opened.emit()


## Cambia a los valores nuevos: {"hp": 45, "atk": 30...}.
func show_stats(stats: Dictionary) -> void:
	_fill(stats, false)
	_play(sound_stats)


func close() -> void:
	_play(sound_close)
	if slide_time > 0.0 and visible:
		await _slide_to(_home + slide_offset)
	visible = false
	position = _home
	closed.emit()


## Texto que se ve en cada fila (para pruebas y depuración): {"hp": "+3", ...}.
func shown_values() -> Dictionary:
	var out := {}
	var rows := _rows()
	for i in mini(rows.size(), STATS.size()):
		out[STATS[i]] = (rows[i].get_node("Value") as Label).text
	return out


func _fill(values: Dictionary, as_gain: bool) -> void:
	var rows := _rows()
	for i in mini(rows.size(), STATS.size()):
		var key: String = STATS[i]
		(rows[i].get_node("Name") as Label).text = String(stat_names.get(key, key))
		var v := int(values.get(key, 0))
		(rows[i].get_node("Value") as Label).text = (gain_format % v) if as_gain else str(v)


func _rows() -> Array:
	var box := get_node_or_null("%Rows")
	return box.get_children() if box != null else []


func _slide_to(target: Vector2) -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "position", target, slide_time)
	await _tween.finished


func _play(stream: AudioStream) -> void:
	var sfx := get_node_or_null("%Sfx") as AudioStreamPlayer
	if stream == null or sfx == null:
		return
	sfx.stream = stream
	sfx.play()
