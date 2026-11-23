class_name PokedexScreen
extends Control
## Pokédex (scenes/pokedex/pokedex_screen.tscn), con las piezas gráficas de la Pokédex de
## Pokémon Black 2 / White 2 (pokebw2 res/graphics/pokedex_gra, montadas a ×2 con
## tools/rpg/build_pokedex_assets.py): cuadrículas de color por página, barra superior con rayas,
## franja gris del sprite, tarjeta blanca de datos, banda oscura de la descripción y filas de la lista.
##
## Funciones (las de B2W2 y las últimas generaciones):
##   Lista      Pokédex regionales y Nacional (Select cambia), contadores de vistos/capturados,
##              Poké Ball en los capturados, «-----» en los que no se han visto.
##   Ficha      A en un Pokémon visto. ←/→ cambian de página:
##                Información: número, nombre, categoría, tipos, altura, peso y descripción
##                             (los vistos sin capturar solo enseñan nombre y tipos, como en los juegos)
##                Zona:        dónde vive (area_provider) o «Zona desconocida»
##                Grito:       A lo reproduce, con ondas
##                Formas:      formas, sexos y variocolores vistos (↑/↓)
##              ↑/↓ pasan al anterior/siguiente visto.
##   Búsqueda   Start: orden (número, nombre, peso, altura), inicial, tipo 1 y 2, color y
##              mostrar todos/vistos/capturados.
##
## Datos: PlayerData.current.pokedex (PokedexState), Pokedex (índice ligero y fichas de Essentials) y
## PokedexConfig (res://data/pokedex/pokedex_config.tres: qué Pokédex hay).
##
## Rapidez (docs/POKEDEX.md, «Carga y lista virtual»): la lista solo usa el índice ligero de Pokedex
## (número, nombre, tipos), nunca los .tres de las especies; la ficha completa se lee al elegir una.
## La lista es virtual: solo existen las filas que se ven más dos, y al desplazarse se reciclan (la
## que sale por arriba entra por abajo con la especie nueva) con un desplazamiento suave por píxeles,
## como si fuera una lista larga. Los iconos de las filas que van a entrar se precargan en hilos
## (ResourceLoader.load_threaded_request) y quedan en caché entre aperturas.
## Callbacks: las señales y `area_provider` (func(species_id) -> Array[String]).

signal closed
signal species_selected(species_id: String)
signal page_changed(page: int)
signal search_applied(filters: Dictionary)

enum Page { INFO, AREA, CRY, FORMS }
enum State { LIST, DETAIL, SEARCH, CLOSED }

const DEFAULT_SCENE := "res://scenes/pokedex/pokedex_screen.tscn"
const REPEAT_DELAY := 16
const REPEAT_RATE := 3
## Manteniendo ↑/↓ en la lista: tras este tiempo (fotogramas de repetición) va a una fila por fotograma.
const REPEAT_FAST_AFTER := 45
const REPEAT_RATE_FAST := 1
## Segundos que tarda la vista en deslizarse una fila (= el ritmo de repetición de ↑/↓: manteniendo
## pulsado, la lista corre sin parones; con la repetición rápida, a una fila por fotograma).
const SCROLL_TIME := 0.05
## Lo más que puede quedar el cursor fuera de la vista mientras se desliza (fracción de fila).
const SCROLL_LAG := 0.5
## Iconos de fila guardados en memoria entre aperturas (los más recientes).
const ICON_CACHE_MAX := 256
## Segundos por fotograma del icono de la fila elegida (2 fotogramas, como en B2W2).
const ICON_FRAME_TIME := 0.16
const TYPES := ["Normal", "Fire", "Water", "Grass", "Electric", "Ice", "Fighting", "Poison", "Ground", "Flying",
	"Psychic", "Bug", "Rock", "Ghost", "Dragon", "Dark", "Steel", "Fairy"]

@export_group("Aspecto")
## Cuadrícula de fondo de cada página (Información, Zona, Grito, Formas) y de la lista.
@export var page_grids: Array[Texture2D] = []
@export var list_grid: Texture2D
@export var row_caught: Texture2D
@export var row_seen: Texture2D
@export var row_cursor: Texture2D
@export var type_icons: Texture2D
@export var sprite_scale := 1.0
## Escala del sprite pequeño de la fila cuando la especie no tiene icono de menú.
@export var row_icon_scale := 0.25
## Lado en pantalla del icono de menú de cada fila (graphics/pokemon/icons, como en B2W2).
@export var row_icon_px := 48.0
@export_range(3, 10) var rows_visible := 6
## Alto de cada fila de la lista (px).
@export var row_height := 48
## Filas por encima y por debajo de las que se ven cuyos iconos se precargan.
@export var preload_margin := 8
@export var unknown_name := "-----"

@export_group("Textos")
@export var page_names: PackedStringArray = ["INFORMACIÓN", "ZONA", "GRITO", "FORMAS"]
@export var hints_list := "A Ficha   Start Buscar   Select Pokédex   B Salir"
@export var hints_detail := "←/→ Página   ↑/↓ Pokémon   A Grito   B Volver"
@export var hints_search := "↑/↓ Opción   ←/→ Cambiar   A Buscar   B Volver"
@export var area_unknown := "Zona desconocida."
@export var seen_only_text := "Captúralo para saber más."

@export_group("Sonidos")
@export var sound_cursor: AudioStream
@export var sound_select: AudioStream
@export var sound_cancel: AudioStream

## func(species_id) -> Array[String]: lugares donde vive (página Zona).
var area_provider: Callable

var state := State.CLOSED
var page := Page.INFO
var data: PlayerData
var config: PokedexConfig
## Índice de la Pokédex que se ve (en regional_dexes; -1 = Nacional).
var dex_index := -1
## Especies de la lista ya filtrada y ordenada.
var entries: PackedStringArray = []
var cursor := 0
var scroll := 0
var filters := {"order": 0, "initial": 0, "type1": 0, "type2": 0, "color": 0, "show": 0}
var _search_cursor := 0
var _form_index := 0
var _prev := 0
var _hold := 0
## Filas de la lista (recicladas: rows_visible + 2, sea cual sea el largo de la lista).
var _rows: Array[Control] = []
## Desplazamiento de la vista en píxeles (se acerca suave a scroll × row_height).
var _scroll_px := 0.0
var _dragging := false
var _drag_moved := 0.0
var _sprite_dirty := false
var _icon_time := 0.0

## Caché entre aperturas: ruta del icono de cada especie ("" si no tiene) y las texturas.
static var _icon_paths := {}
static var _icon_textures := {}
static var _icon_order: Array[String] = []
## Iconos pedidos al cargador en hilos que aún no se han recogido.
static var _icon_pending := {}

const ORDERS := ["Número", "Nombre", "Más pesado", "Más ligero", "Más alto", "Más bajo"]
const SHOW := ["Todos", "Vistos", "Capturados"]
const SEARCH_KEYS := ["order", "initial", "type1", "type2", "color", "show"]
const SEARCH_LABELS := ["Orden", "Inicial", "Tipo 1", "Tipo 2", "Color", "Mostrar"]


## Abre la Pokédex encima de `host` (CanvasLayer propia; se borra al cerrarla).
static func open_overlay(host: Node, player_data: PlayerData = null, scene_path: String = DEFAULT_SCENE) -> PokedexScreen:
	var layer := CanvasLayer.new()
	layer.layer = 30
	host.add_child(layer)
	var s: PokedexScreen = (load(scene_path) as PackedScene).instantiate()
	layer.add_child(s)
	s.closed.connect(layer.queue_free)
	s.open(player_data)
	return s


func _ready() -> void:
	RpgInput.ensure_actions()
	var rows := %Rows as Control
	rows.clip_contents = true
	rows.size.y = rows_visible * row_height
	rows.mouse_filter = Control.MOUSE_FILTER_STOP
	rows.gui_input.connect(_on_rows_input)
	# Las que se ven, una más (a medio desplazar asoman dos a medias) y otra de margen.
	for i in rows_visible + 2:
		var row := _make_row()
		row.set_meta("index", -1)
		rows.add_child(row)
		_rows.append(row)
	if state == State.CLOSED and get_parent() == get_tree().root:
		_prepare_preview()
		open()


## Abierta sola (F6 o la pestaña Escenas de Nova): partida guardada o una de ejemplo.
func _prepare_preview() -> void:
	if FileAccess.file_exists(PlayerData.SAVE_PATH):
		PlayerData.load_game()
	var dex := PlayerData.current.pokedex
	if dex.seen.is_empty():
		for id in ["bulbasaur", "ivysaur", "charmander", "squirtle", "pikachu", "eevee", "vaporeon", "jolteon",
				"flareon", "garchomp", "lucario", "gengar", "gyarados", "charizard"]:
			dex.register_seen(id)
		for id in ["pikachu", "eevee", "charizard", "garchomp", "lucario", "flareon"]:
			dex.register_caught(id)


func open(player_data: PlayerData = null) -> void:
	if not is_node_ready():
		await ready
	data = player_data if player_data != null else PlayerData.current
	config = PokedexConfig.current()
	dex_index = config.default_dex if config.default_dex < config.regional_dexes.size() else -1
	if dex_index < 0 and not config.national and not config.regional_dexes.is_empty():
		dex_index = 0
	_prev = RpgInput.read_held()
	state = State.LIST
	_rebuild()
	cursor = 0
	scroll = 0
	var last := entries.find(data.pokedex.last_species)
	if last >= 0:
		_set_cursor(last)
	_show_list()


func close() -> void:
	if state == State.CLOSED:
		return
	state = State.CLOSED
	closed.emit()
	if get_parent() == get_tree().root:
		get_tree().quit()
		return
	queue_free()


# ---------------------------------------------------------------------------
# Lista
# ---------------------------------------------------------------------------

func dex_name() -> String:
	return config.national_name if dex_index < 0 else config.regional_dexes[dex_index].name


func dex_species() -> PackedStringArray:
	return Pokedex.national_list(config.national_max) if dex_index < 0 else config.regional_dexes[dex_index].species


func dex_number(id: String) -> int:
	return Pokedex.national_number(id) if dex_index < 0 else config.regional_dexes[dex_index].number_of(id)


## Aplica la búsqueda y el orden a la Pokédex actual.
func _rebuild() -> void:
	var list := dex_species()
	var st := data.pokedex
	var searching: bool = filters["order"] != 0 or filters["initial"] != 0 or filters["type1"] != 0 \
		or filters["type2"] != 0 or filters["color"] != 0 or filters["show"] != 0
	var out: Array = []
	for id in list:
		if searching and not st.is_seen(id):
			continue   # como en los juegos: solo se busca entre los vistos
		if filters["show"] == 2 and not st.is_caught(id):
			continue
		if filters["initial"] > 0:
			var letter := char(64 + filters["initial"])
			if not Pokedex.display_name(id).to_upper().begins_with(letter):
				continue
		var types := _types_of(id)
		for k in ["type1", "type2"]:
			if filters[k] > 0 and not types.has(TYPES[filters[k] - 1]):
				types = []
		if (filters["type1"] > 0 or filters["type2"] > 0) and types.is_empty():
			continue
		if filters["color"] > 0:
			var colors := Pokedex.COLOR_NAMES.keys()
			if String(Pokedex.entry(id).get("color", "")) != colors[filters["color"] - 1]:
				continue
		out.append(id)
	match int(filters["order"]):
		1: out.sort_custom(func(a, b): return Pokedex.display_name(a) < Pokedex.display_name(b))
		2: out.sort_custom(func(a, b): return float(Pokedex.entry(a).get("weight", 0)) > float(Pokedex.entry(b).get("weight", 0)))
		3: out.sort_custom(func(a, b): return float(Pokedex.entry(a).get("weight", 0)) < float(Pokedex.entry(b).get("weight", 0)))
		4: out.sort_custom(func(a, b): return float(Pokedex.entry(a).get("height", 0)) > float(Pokedex.entry(b).get("height", 0)))
		5: out.sort_custom(func(a, b): return float(Pokedex.entry(a).get("height", 0)) < float(Pokedex.entry(b).get("height", 0)))
	# La Nacional sin búsqueda acaba en el último visto (como en los juegos).
	if not searching and dex_index < 0:
		var last := -1
		for i in out.size():
			if st.is_seen(out[i]):
				last = i
		out = out.slice(0, maxi(last + 1, mini(out.size(), rows_visible)))
	entries = PackedStringArray(out)
	cursor = clampi(cursor, 0, maxi(0, entries.size() - 1))
	scroll = clampi(scroll, 0, maxi(0, entries.size() - rows_visible))


func _types_of(id: String) -> Array:
	return Array(Pokedex.types_of(id))


func _make_row() -> Control:
	var row := Control.new()
	row.size = Vector2(384, row_height)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := TextureRect.new()
	bg.name = "Bg"
	bg.scale = Vector2(2, 2)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(bg)
	var icon := AnimatedSpeciesRect.new()
	icon.name = "Icon"
	icon.playing = false
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.position = Vector2(72, 0)
	row.add_child(icon)
	var num := Label.new()
	num.name = "Num"
	num.position = Vector2(184, 10)
	num.add_theme_font_size_override("font_size", 15)
	num.add_theme_color_override("font_color", Color(1, 0.86, 0.35))
	row.add_child(num)
	var name := Label.new()
	name.name = "Name"
	name.position = Vector2(234, 10)
	name.add_theme_font_size_override("font_size", 15)
	name.add_theme_color_override("font_color", Color.WHITE)
	row.add_child(name)
	return row


func _set_cursor(i: int) -> void:
	cursor = clampi(i, 0, maxi(0, entries.size() - 1))
	if cursor < scroll:
		scroll = cursor
	elif cursor >= scroll + rows_visible:
		scroll = cursor - rows_visible + 1


func _show_list() -> void:
	state = State.LIST
	(%ListView as Control).visible = true
	(%DetailView as Control).visible = false
	(%SearchPanel as Control).visible = false
	(%Background as TextureRect).texture = list_grid
	(%Title as Label).text = dex_name().to_upper()
	var list := dex_species()
	(%Counts as Label).text = "VISTOS %d   CAPTURADOS %d" % [data.pokedex.seen_count(list), data.pokedex.caught_count(list)]
	(%Hints as Label).text = hints_list
	# Al entrar (abrir, volver de la ficha, otra Pokédex, búsqueda) la vista salta a su sitio.
	scroll = clampi(scroll, 0, _max_scroll())
	_scroll_px = scroll * row_height
	for row in _rows:
		row.set_meta("index", -1)
	_refresh_list()


func _max_scroll() -> int:
	return maxi(0, entries.size() - rows_visible)


## La vista nunca deja el cursor más de SCROLL_LAG filas fuera (y no se sale de la lista).
func _clamp_view() -> void:
	var lag := SCROLL_LAG * row_height
	_scroll_px = clampf(_scroll_px, float((cursor - rows_visible + 1) * row_height) - lag, float(cursor * row_height) + lag)
	_scroll_px = clampf(_scroll_px, 0.0, float(_max_scroll() * row_height))


## Pone al día la lista tras mover el cursor o cambiar las entradas: recoloca y rellena solo las
## filas que lo necesitan, el nombre del elegido y (si no se está manteniendo una dirección) su sprite.
func _refresh_list() -> void:
	_clamp_view()
	_layout_rows()
	(%Empty as Label).visible = entries.is_empty()
	var sel := entries[cursor] if cursor < entries.size() else ""
	(%ListName as Label).text = ("Nº %03d  %s" % [dex_number(sel), Pokedex.display_name(sel) if data.pokedex.is_seen(sel) else unknown_name]) if not sel.is_empty() else ""
	# Manteniendo pulsado no se carga el sprite grande de cada especie que pasa: al soltar.
	_sprite_dirty = true
	if _hold <= REPEAT_DELAY:
		_update_list_sprite()


func _update_list_sprite() -> void:
	_sprite_dirty = false
	var sel := entries[cursor] if cursor < entries.size() else ""
	_show_sprite(%ListSprite, sel, data.pokedex.is_seen(sel) if not sel.is_empty() else false)


## Filas que existen (siempre rows_visible + 2, sea cual sea el largo de la lista).
func row_count() -> int:
	return _rows.size()


## La fila que enseña la entrada `idx`, o null si no se ve.
func row_for(idx: int) -> Control:
	for row in _rows:
		if row.visible and int(row.get_meta("index", -1)) == idx:
			return row
	return null


## Lista virtual: la fila de la entrada `idx` es siempre _rows[idx % filas], así al bajar una fila
## solo cambia de contenido la que entra (la que salió por arriba); las demás solo se mueven.
func _layout_rows() -> void:
	var pool := _rows.size()
	if pool == 0:
		return
	var first := maxi(0, floori(_scroll_px / row_height))
	for idx in range(first, first + pool):
		var row := _rows[idx % pool]
		if idx >= entries.size():
			row.visible = false
			row.set_meta("index", -1)
			continue
		if int(row.get_meta("index", -1)) != idx or bool(row.get_meta("cursor", false)) != (idx == cursor):
			_bind_row(row, idx)
		row.visible = true
		row.position = Vector2(0, idx * row_height - _scroll_px)
	_update_scrollbar()
	_preload_icons(first - preload_margin, first + pool + preload_margin)


## Rellena una fila con la entrada `idx` (reciclado).
func _bind_row(row: Control, idx: int) -> void:
	var id := entries[idx]
	var seen := data.pokedex.is_seen(id)
	var caught := data.pokedex.is_caught(id)
	row.set_meta("index", idx)
	row.set_meta("cursor", idx == cursor)
	row.set_meta("species", id)
	(row.get_node("Bg") as TextureRect).texture = row_cursor if idx == cursor else (row_caught if caught else row_seen)
	(row.get_node("Num") as Label).text = "%03d" % dex_number(id)
	(row.get_node("Name") as Label).text = Pokedex.display_name(id) if seen else unknown_name
	var icon := row.get_node("Icon") as AnimatedSpeciesRect
	icon.set_sheet(null)
	icon.visible = false
	row.set_meta("icon_wait", "")
	if not seen:
		return
	var path := _row_icon_path(id)
	if path.is_empty():
		return
	var tex := _icon_texture(path)
	if tex == null:
		row.set_meta("icon_wait", path)   # se pone en _process cuando acabe de cargarse
	else:
		_apply_row_icon(row, tex)


func _apply_row_icon(row: Control, tex: Texture2D) -> void:
	row.set_meta("icon_wait", "")
	var icon := row.get_node("Icon") as AnimatedSpeciesRect
	if tex.resource_path.begins_with(SpeciesSprites.ICONS_DIR):
		# Icono de menú: 2 fotogramas cuadrados en fila; se ve el primero (la fila elegida los alterna).
		var side := float(tex.get_height())
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(0, 0, side, side)
		icon.set_sheet(null)
		icon.texture = at
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_SCALE
		icon.size = Vector2(side, side)
		icon.scale = Vector2.ONE * (row_icon_px / side)
	else:
		# Sin icono: el sprite en pequeño, que quepa en el hexágono (40 px de alto).
		icon.display_scale = row_icon_scale
		icon.set_sheet(tex)
		var shown := icon.size * icon.scale
		if shown.y > 40.0:
			icon.scale *= 40.0 / shown.y
	icon.visible = icon.texture != null
	icon.pivot_offset = Vector2.ZERO
	icon.position = Vector2(96, 24) - icon.size * icon.scale / 2.0


## Ruta del icono de la fila sin cargarlo: icono de menú, si no la hoja animada y si no el sprite
## estático ("" si no hay nada). Se recuerda entre aperturas.
static func _row_icon_path(id: String) -> String:
	if _icon_paths.has(id):
		return _icon_paths[id]
	var p := ""
	var sid := BattleStageView.sprite_id(id)
	var ip := SpeciesSprites.ICONS_DIR.path_join(sid + ".png")
	if ResourceLoader.exists(ip):
		p = ip
	else:
		p = SpeciesSprites.animated_path(id, false)
		if p.is_empty():
			var fp := BattleStageView.SPRITES_DIR.path_join("front").path_join(sid + ".png")
			if ResourceLoader.exists(fp):
				p = fp
	_icon_paths[id] = p
	return p


## La textura de un icono si ya está (caché, o terminada de cargar en su hilo); si no, la pide al
## cargador en hilos y devuelve null.
static func _icon_texture(path: String) -> Texture2D:
	if _icon_textures.has(path):
		return _icon_textures[path]
	var tex: Texture2D = null
	# Lo pedido en hilos se recoge siempre con load_threaded_get (si no, su petición queda viva).
	if not _icon_pending.has(path) and ResourceLoader.has_cached(path):
		tex = load(path)
	else:
		match ResourceLoader.load_threaded_get_status(path):
			ResourceLoader.THREAD_LOAD_LOADED:
				tex = ResourceLoader.load_threaded_get(path) as Texture2D
			ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				return null
			ResourceLoader.THREAD_LOAD_FAILED:
				tex = load(path)
			_:
				if ResourceLoader.load_threaded_request(path, "Texture2D") != OK:
					tex = load(path)
				else:
					_icon_pending[path] = true
					return null
	_icon_pending.erase(path)
	if tex != null:
		_icon_textures[path] = tex
		_icon_order.append(path)
		if _icon_order.size() > ICON_CACHE_MAX:
			_icon_textures.erase(_icon_order.pop_front())
	return tex


## Pide en hilos los iconos de las filas que van a entrar (por encima y por debajo de la vista).
func _preload_icons(from: int, to: int) -> void:
	for idx in range(maxi(0, from), mini(entries.size(), to)):
		var id := entries[idx]
		if data.pokedex.is_seen(id):
			var path := _row_icon_path(id)
			if not path.is_empty():
				_icon_texture(path)


func _update_scrollbar() -> void:
	var bar := get_node_or_null("%ScrollBar") as Control
	if bar == null:
		return
	bar.visible = entries.size() > rows_visible
	var knob := get_node_or_null("%ScrollKnob") as Control
	if knob == null or not bar.visible:
		return
	var total := float(entries.size() * row_height)
	var h := maxf(12.0, bar.size.y * rows_visible * row_height / total)
	knob.size = Vector2(bar.size.x, h)
	var max_px := float(_max_scroll() * row_height)
	knob.position = Vector2(0, (bar.size.y - h) * (_scroll_px / max_px if max_px > 0.0 else 0.0))


## Vista suave: se acerca a su sitio sin dejar nunca el cursor fuera; iconos que acaban de
## cargarse; animación del icono elegido; sprite grande al soltar.
func _process(delta: float) -> void:
	if state != State.LIST:
		return
	var before := _scroll_px
	var max_px := float(_max_scroll() * row_height)
	if not _dragging:
		var target := float(scroll * row_height)
		var diff := target - _scroll_px
		if diff != 0.0:
			# Al menos una fila cada SCROLL_TIME; más deprisa si va con retraso.
			var step := maxf(absf(diff), float(row_height)) / SCROLL_TIME * delta
			_scroll_px = target if absf(diff) <= step else _scroll_px + signf(diff) * step
		_clamp_view()
	_scroll_px = clampf(_scroll_px, 0.0, max_px)
	if _scroll_px != before:
		_layout_rows()
	_icon_time += delta
	# Se recogen los iconos precargados que ya han terminado (aunque su fila aún no se vea).
	for path in _icon_pending.keys():
		if ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_icon_texture(path)
	for row in _rows:
		if not row.visible:
			continue
		var wait := String(row.get_meta("icon_wait", ""))
		if not wait.is_empty():
			var tex := _icon_texture(wait)
			if tex != null:
				_apply_row_icon(row, tex)
		if bool(row.get_meta("cursor", false)):
			var icon := row.get_node("Icon") as TextureRect
			var at := icon.texture as AtlasTexture
			if at != null and icon.visible and at.atlas != null and at.atlas.resource_path.begins_with(SpeciesSprites.ICONS_DIR):
				var side := at.region.size.x
				var f := int(_icon_time / ICON_FRAME_TIME) % maxi(1, int(at.atlas.get_width() / side))
				at.region.position.x = f * side
	if _sprite_dirty and _hold <= REPEAT_DELAY:
		_update_list_sprite()


## Rueda, arrastre (ratón o pantalla táctil) y toque sobre la lista.
func _on_rows_input(ev: InputEvent) -> void:
	if state != State.LIST or entries.is_empty():
		return
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			_scroll_view(-1 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_dragging = true
				_drag_moved = 0.0
			elif _dragging:
				_dragging = false
				if _drag_moved < 6.0:
					var idx := floori((mb.position.y + _scroll_px) / row_height)
					if idx == cursor:
						_open_detail()
					elif idx >= 0 and idx < entries.size():
						_set_cursor(idx)
						_play(sound_cursor)
						_refresh_list()
				else:
					# Al soltar, la vista acaba en una fila entera.
					scroll = clampi(roundi(_scroll_px / row_height), 0, _max_scroll())
					cursor = clampi(cursor, scroll, mini(scroll + rows_visible - 1, entries.size() - 1))
					_refresh_list()
	elif ev is InputEventMouseMotion and _dragging:
		var dy := (ev as InputEventMouseMotion).relative.y
		_drag_moved += absf(dy)
		if _drag_moved < 6.0:
			return
		_scroll_px = clampf(_scroll_px - dy, 0.0, float(_max_scroll() * row_height))
		# El cursor se queda dentro de lo que se ve.
		var top := ceili(_scroll_px / row_height)
		var bottom := floori(_scroll_px / row_height) + rows_visible - 1
		var c := clampi(cursor, top, mini(bottom, entries.size() - 1))
		if c != cursor:
			cursor = c
			scroll = clampi(floori(_scroll_px / row_height), 0, _max_scroll())
			_refresh_list()
		else:
			_layout_rows()


## Mueve la vista `d` filas (rueda); el cursor se queda dentro.
func _scroll_view(d: int) -> void:
	var s := clampi(scroll + d, 0, _max_scroll())
	if s == scroll:
		return
	scroll = s
	var c := clampi(cursor, scroll, mini(scroll + rows_visible - 1, entries.size() - 1))
	if c != cursor:
		cursor = c
		_play(sound_cursor)
	_refresh_list()


## Sprite de la especie (animado si hay hoja, SpeciesSprites) con los pies en su sitio del editor.
func _show_sprite(r: AnimatedSpeciesRect, id: String, seen: bool, form: String = "", shiny: bool = false) -> void:
	if not r.has_meta("spot"):
		r.set_meta("spot", r.position + Vector2(r.size.x / 2.0, r.size.y))
	r.display_scale = sprite_scale
	if not seen or id.is_empty():
		r.set_sheet(null)
		r.visible = false
		return
	r.set_species(form if not form.is_empty() else id, false, shiny)
	r.visible = r.texture != null
	var spot: Vector2 = r.get_meta("spot")
	r.position = spot - r.pivot_offset


# ---------------------------------------------------------------------------
# Ficha
# ---------------------------------------------------------------------------

func _open_detail() -> void:
	if entries.is_empty() or not data.pokedex.is_seen(entries[cursor]):
		_play(sound_cancel)
		return
	_play(sound_select)
	state = State.DETAIL
	_form_index = 0
	data.pokedex.last_species = entries[cursor]
	species_selected.emit(entries[cursor])
	(%ListView as Control).visible = false
	(%DetailView as Control).visible = true
	(%Hints as Label).text = hints_detail
	_refresh_detail()


func _refresh_detail() -> void:
	var id := entries[cursor]
	var caught := data.pokedex.is_caught(id)
	var e := Pokedex.entry(id)
	(%Background as TextureRect).texture = page_grids[page] if page < page_grids.size() else list_grid
	(%Title as Label).text = page_names[page] if page < page_names.size() else ""
	(%Counts as Label).text = "◀ %s ▶" % "  ".join(page_names)
	(%Number as Label).text = "Nº %03d" % dex_number(id)
	(%Name as Label).text = Pokedex.display_name(id)
	(%Category as Label).text = ("Pokémon %s" % e.get("category", "")) if caught and e.has("category") else "Pokémon ???"
	(%Height as Label).text = "Altura   " + (Pokedex.height_text(id) if caught else "?,? m")
	(%Weight as Label).text = "Peso     " + (Pokedex.weight_text(id) if caught else "?,? kg")
	var types := _types_of(id)
	var boxes := %Types.get_children()
	for i in boxes.size():
		var r := boxes[i] as TextureRect
		r.visible = i < types.size() and type_icons != null
		if r.visible:
			var at := AtlasTexture.new()
			at.atlas = type_icons
			var idx := _type_index(types[i])
			at.region = Rect2(0, idx * 13, 32, 13)
			r.texture = at
	var form := ""
	var shiny := false
	var forms := _forms_list(id)
	if page == Page.FORMS and not forms.is_empty():
		var f: Array = forms[_form_index % forms.size()]
		form = f[0]
		shiny = f[1]
	_show_sprite(%DetailSprite, id, true, form, shiny)
	var text := ""
	match page:
		Page.INFO:
			text = String(e.get("text", "")) if caught else seen_only_text
		Page.AREA:
			var places: Array = area_provider.call(id) if area_provider.is_valid() else []
			text = ("Vive en: " + ", ".join(places)) if not places.is_empty() else area_unknown
		Page.CRY:
			text = "Pulsa A para escuchar su grito."
		Page.FORMS:
			if forms.is_empty():
				text = "No se han visto otras formas."
			else:
				var f: Array = forms[_form_index % forms.size()]
				var sp := BattleDex.get_species(f[0])
				text = "Forma %d/%d: %s%s   (↑/↓)" % [_form_index % forms.size() + 1, forms.size(),
					sp.name if sp else f[0], "  ★ variocolor" if f[1] else ""]
	(%Description as Label).text = text
	(%Wave as Control).visible = page == Page.CRY


func _type_index(t: String) -> int:
	var order := ["Normal", "Fighting", "Flying", "Poison", "Ground", "Rock", "Bug", "Ghost", "Steel", "???", "Fire",
		"Water", "Grass", "Electric", "Psychic", "Ice", "Dragon", "Dark", "Fairy"]
	return maxi(0, order.find(t))


## Formas vistas: [[id de forma, variocolor], ...].
func _forms_list(id: String) -> Array:
	var out: Array = []
	for f in data.pokedex.seen_forms(id):
		out.append([String(f), false])
		if data.pokedex.shiny.has(f):
			out.append([String(f), true])
	if out.is_empty():
		out.append([id, false])
	return out


func _play_cry() -> void:
	var s := BattleStageView.species_cry(entries[cursor])
	if s == null:
		return
	(%Cry as AudioStreamPlayer).stream = s
	(%Cry as AudioStreamPlayer).play()
	# Ondas del grito (B2W2 pokedex_detail_voice): barras que suben y bajan mientras suena.
	var bars := %Wave.get_children()
	var tw := create_tween().set_parallel()
	for i in bars.size():
		var b := bars[i] as ColorRect
		var h := randf_range(10.0, 60.0)
		tw.tween_property(b, "size:y", h, 0.15).set_delay(i * 0.02)
		tw.tween_property(b, "position:y", 70.0 - h, 0.15).set_delay(i * 0.02)
	tw.chain().tween_interval(minf(s.get_length(), 1.5))
	for b in bars:
		tw.chain().tween_property(b, "size:y", 4.0, 0.2)
		tw.parallel().tween_property(b, "position:y", 66.0, 0.2)


# ---------------------------------------------------------------------------
# Búsqueda
# ---------------------------------------------------------------------------

func _open_search() -> void:
	_play(sound_select)
	state = State.SEARCH
	_search_cursor = 0
	(%SearchPanel as Control).visible = true
	(%Hints as Label).text = hints_search
	_refresh_search()


func _option_text(key: String) -> String:
	var v: int = filters[key]
	match key:
		"order": return ORDERS[v]
		"initial": return "Todas" if v == 0 else char(64 + v)
		"type1", "type2": return "Todos" if v == 0 else ItemEffects.TYPE_NAMES.get(TYPES[v - 1], TYPES[v - 1])
		"color": return "Todos" if v == 0 else Pokedex.COLOR_NAMES.values()[v - 1]
		"show": return SHOW[v]
	return str(v)


func _option_count(key: String) -> int:
	match key:
		"order": return ORDERS.size()
		"initial": return 27
		"type1", "type2": return TYPES.size() + 1
		"color": return Pokedex.COLOR_NAMES.size() + 1
		"show": return SHOW.size()
	return 1


func _refresh_search() -> void:
	var lines := PackedStringArray()
	for i in SEARCH_KEYS.size():
		lines.append("%s %-8s  ◀ %s ▶" % ["▶" if i == _search_cursor else "  ", SEARCH_LABELS[i], _option_text(SEARCH_KEYS[i])])
	(%SearchText as Label).text = "\n".join(lines)


# ---------------------------------------------------------------------------
# Entrada
# ---------------------------------------------------------------------------

func _physics_process(_d: float) -> void:
	if state == State.CLOSED:
		return
	var held := RpgInput.read_held()
	var keys := held & ~_prev
	var dirs := RpgInput.UP | RpgInput.DOWN | RpgInput.LEFT | RpgInput.RIGHT
	if held & dirs and held == _prev:
		_hold += 1
		# En la lista, ↑/↓ mantenidos aceleran tras un rato (para recorrer la Nacional entera).
		var fast := state == State.LIST and _hold > REPEAT_DELAY + REPEAT_FAST_AFTER \
			and (held & (RpgInput.UP | RpgInput.DOWN)) != 0
		var rate := REPEAT_RATE_FAST if fast else REPEAT_RATE
		if _hold > REPEAT_DELAY and (_hold - REPEAT_DELAY) % rate == 0:
			keys |= held & dirs
	else:
		_hold = 0
	_prev = held
	if keys == 0 and _sprite_dirty and _hold == 0 and state == State.LIST:
		_update_list_sprite()
	if keys == 0:
		return
	match state:
		State.LIST: _input_list(keys)
		State.DETAIL: _input_detail(keys)
		State.SEARCH: _input_search(keys)


func _input_list(keys: int) -> void:
	if keys & (RpgInput.UP | RpgInput.DOWN | RpgInput.LEFT | RpgInput.RIGHT) and not entries.is_empty():
		var d := -1 if keys & RpgInput.UP else (1 if keys & RpgInput.DOWN else (-rows_visible if keys & RpgInput.LEFT else rows_visible))
		var before := cursor
		_set_cursor(cursor + d)
		if cursor != before:
			_play(sound_cursor)
			_refresh_list()
	elif keys & RpgInput.A:
		_open_detail()
	elif keys & RpgInput.START:
		_open_search()
	elif keys & RpgInput.SELECT:
		# Cambiar de Pokédex: regionales en orden y luego la Nacional.
		var count := config.regional_dexes.size() + (1 if config.national else 0)
		if count > 1:
			var idx := (dex_index + 1) if dex_index >= 0 else 0
			if idx >= config.regional_dexes.size():
				idx = -1 if config.national else 0
			dex_index = idx
			_play(sound_select)
			cursor = 0
			scroll = 0
			_rebuild()
			_show_list()
	elif keys & RpgInput.B:
		_play(sound_cancel)
		close()


func _input_detail(keys: int) -> void:
	if keys & (RpgInput.LEFT | RpgInput.RIGHT):
		page = ((int(page) + (1 if keys & RpgInput.RIGHT else 3)) % 4) as Page
		_form_index = 0
		_play(sound_cursor)
		page_changed.emit(page)
		_refresh_detail()
	elif keys & (RpgInput.UP | RpgInput.DOWN):
		var d := 1 if keys & RpgInput.DOWN else -1
		if page == Page.FORMS:
			_form_index = maxi(0, _form_index + d)
		else:
			# Al anterior/siguiente visto.
			var i := cursor + d
			while i >= 0 and i < entries.size() and not data.pokedex.is_seen(entries[i]):
				i += d
			if i < 0 or i >= entries.size():
				return
			_set_cursor(i)
			data.pokedex.last_species = entries[cursor]
			species_selected.emit(entries[cursor])
		_play(sound_cursor)
		_refresh_detail()
	elif keys & RpgInput.A:
		_play_cry()
		if page == Page.CRY:
			_refresh_detail()
	elif keys & RpgInput.B:
		_play(sound_cancel)
		_show_list()


func _input_search(keys: int) -> void:
	if keys & (RpgInput.UP | RpgInput.DOWN):
		_search_cursor = (_search_cursor + (1 if keys & RpgInput.DOWN else SEARCH_KEYS.size() - 1)) % SEARCH_KEYS.size()
		_play(sound_cursor)
		_refresh_search()
	elif keys & (RpgInput.LEFT | RpgInput.RIGHT):
		var key: String = SEARCH_KEYS[_search_cursor]
		var n := _option_count(key)
		filters[key] = (int(filters[key]) + (1 if keys & RpgInput.RIGHT else n - 1)) % n
		_play(sound_cursor)
		_refresh_search()
	elif keys & RpgInput.A:
		_play(sound_select)
		cursor = 0
		scroll = 0
		_rebuild()
		search_applied.emit(filters.duplicate())
		_show_list()
	elif keys & RpgInput.B:
		_play(sound_cancel)
		_show_list()
	elif keys & RpgInput.SELECT:
		for k in filters:
			filters[k] = 0
		_refresh_search()


func _play(stream: AudioStream) -> void:
	if stream == null:
		return
	var p := %Sfx as AudioStreamPlayer
	p.stream = stream
	p.play()
