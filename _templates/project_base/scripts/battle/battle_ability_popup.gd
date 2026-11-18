class_name BattleAbilityPopup
extends Control
## Ventana de habilidad del combate (scenes/battle/battle_ability_popup.tscn), la de Pokémon
## Black 2 / White 2 (pokebw2 src/ov167/btlv_scu.c, BtlvScuAbilityWin; gráficos y sonidos con
## tools/battle/build_ability_popup.py). Al activarse una habilidad:
##   1. La franja entra deslizándose desde su lado (8 fotogramas de 18 px) con SEQ_SE_SHOOTER.
##   2. El texto aparece de izquierda a derecha (una columna de 8 px por fotograma, 17).
##   3. Destella en blanco y vuelve a su color (PaletteFade de 16 a 0) con SEQ_SE_DECIDE6.
##   4. Se queda `hold_time` segundos (B2W2: hasta que acaba el efecto) y se va.
## El texto va en dos líneas (mensaje 0x67 de B2W2, «{0}'s\n{1}»: «Groudon's / Drought»; en español
## «Sequía / de Groudon», BATTLE_ABILITY_POPUP en translations/nova.csv): la primera a
## la izquierda y la segunda pegada a la derecha, escalonadas: la primera acaba al menos 12 px
## más allá de donde empieza la segunda. Si es una sola línea, centrada.
##
## Va a escala de la DS (144×32) y la escena de combate la amplía ×2. Las piezas son nodos normales
## (se mueven y se cambian en el editor):
##   %Bar    TextureRect de la franja
##   %Text   Control que recorta el texto (su ancho crece al escribirlo)
##   %Line1  Label de la primera línea
##   %Line2  Label de la segunda línea
## El destello es el shader de `material` (parámetro «flash», 0..1), que los hijos comparten.
##
##   await popup.show_ability("Groudon", "Sequía")   # termina al acabar el destello
##   popup.hide_popup()

signal popup_shown
signal popup_hidden

enum Team { PLAYER, FOE }

## De qué lado está: el del jugador entra por la izquierda y el del rival por la derecha.
@export var side: Team = Team.PLAYER
## Formato del texto: {pokemon} y {ability}; "\n" (también escrito con barra, como en el CSV)
## separa las dos líneas. Puede ser una clave de res://translations/nova.csv.
@export var text_format := "BATTLE_ABILITY_POPUP"
## Franja de cada lado (la del jugador con el chevrón a la derecha; la del rival, a la izquierda).
@export var bar_player: Texture2D
@export var bar_foe: Texture2D

@export_group("Tiempos")
## Segundos de la entrada (B2W2: 8 fotogramas) y píxeles que recorre (144).
@export var slide_time := 8.0 / 60.0
@export var slide_distance := 144.0
## Segundos en escribir el texto (17 columnas, una por fotograma).
@export var reveal_time := 17.0 / 60.0
## Destello en blanco y su vuelta (PaletteFade de 16 a 0, un paso por fotograma).
@export var flash := true
@export var flash_time := 16.0 / 60.0
## Segundos que se queda antes de irse sola (0 = hasta hide_popup()).
@export var hold_time := 1.4
## Segundos de la salida (B2W2 la quita de golpe: 0).
@export var hide_time := 0.1

@export_group("Texto")
## Columna donde acaba la segunda línea (0x84) y ancho para centrar una sola (0x88).
@export var line2_right := 132.0
@export var single_width := 136.0
## Cuánto pasa, como mínimo, el final de la primera línea del principio de la segunda.
@export var min_overlap := 12.0

@export_group("Sonidos")
@export var sound_slide: AudioStream
@export var sound_flash: AudioStream

var pokemon_name := ""
var ability_name := ""
var is_shown := false

var _home := Vector2.ZERO
var _tween: Tween
var _serial := 0


func _ready() -> void:
	var bar := bar_player if side == Team.PLAYER else bar_foe
	if bar != null:
		(%Bar as TextureRect).texture = bar
	_home = position
	visible = false
	_set_flash(0.0)


## Enseña la habilidad. Termina cuando la ventana ha entrado y destellado. Si ya estaba con el
## mismo Pokémon, solo cambia el texto.
func show_ability(pokemon: String, ability: String) -> void:
	_serial += 1
	var serial := _serial
	var same := is_shown and pokemon == pokemon_name
	pokemon_name = pokemon
	ability_name = ability
	_layout_text()
	if _tween != null:
		_tween.kill()
	visible = true
	is_shown = true
	if not same:
		var dir := -1.0 if side == Team.PLAYER else 1.0
		position = _home + Vector2(dir * slide_distance * scale.x, 0)
		(%Text as Control).size.x = 0.0
		modulate.a = 1.0
		_play(sound_slide)
		_tween = create_tween()
		_tween.tween_property(self, "position", _home, slide_time)
		_tween.tween_property(%Text, "size:x", (%Bar as Control).size.x, reveal_time)
	else:
		(%Text as Control).size.x = (%Bar as Control).size.x
		_tween = create_tween()
	if flash and flash_time > 0.0:
		_tween.tween_callback(_play.bind(sound_flash))
		_tween.tween_method(_set_flash, 1.0, 0.0, flash_time)
	await _tween.finished
	if serial != _serial:
		return
	popup_shown.emit()
	if hold_time > 0.0:
		get_tree().create_timer(hold_time).timeout.connect(func() -> void:
			if serial == _serial:
				hide_popup())


## Quita la ventana (deslizándose hacia su lado en hide_time).
func hide_popup() -> void:
	if not is_shown:
		return
	_serial += 1
	is_shown = false
	if _tween != null:
		_tween.kill()
	if hide_time <= 0.0:
		visible = false
		position = _home
		popup_hidden.emit()
		return
	var dir := -1.0 if side == Team.PLAYER else 1.0
	_tween = create_tween()
	_tween.tween_property(self, "position", _home + Vector2(dir * slide_distance * scale.x, 0), hide_time)
	_tween.tween_callback(func() -> void:
		visible = false
		position = _home
		popup_hidden.emit())


## Coloca las dos líneas como BtlvScuAbilityWin_DrawText.
func _layout_text() -> void:
	var text := tr(text_format).replace("\\n", "\n").format({"pokemon": pokemon_name, "ability": ability_name})
	var lines := text.split("\n")
	var l1 := %Line1 as Label
	var l2 := %Line2 as Label
	if lines.size() < 2:
		l1.visible = false
		l2.text = text
		var w := _width(l2, text)
		l2.position.x = maxf(0.0, (single_width - w) / 2.0)
		l2.size.x = w + 2.0
		return
	l1.visible = true
	l1.text = lines[0]
	l2.text = lines[1]
	var w1 := _width(l1, lines[0])
	var w2 := _width(l2, lines[1])
	var end := w1 + 8.0
	var x2 := line2_right - w2
	var overlap := end - x2
	if overlap < min_overlap:
		var shift := min_overlap - overlap
		var half := floorf(shift / 2.0)
		end += half
		x2 -= shift - half
	l1.position.x = maxf(0.0, end - w1)
	l2.position.x = maxf(0.0, x2)
	l1.size.x = w1 + 2.0
	l2.size.x = w2 + 2.0


func _width(label: Label, text: String) -> float:
	var font := label.get_theme_font("font")
	var size := label.get_theme_font_size("font_size")
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


func _set_flash(v: float) -> void:
	if material is ShaderMaterial:
		(material as ShaderMaterial).set_shader_parameter("flash", v)


func _play(stream: AudioStream) -> void:
	var sfx := get_node_or_null("%Sfx") as AudioStreamPlayer
	if sfx != null and stream != null:
		sfx.stream = stream
		sfx.play()
