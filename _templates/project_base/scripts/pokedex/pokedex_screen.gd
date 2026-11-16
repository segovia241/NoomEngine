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
## Datos: PlayerData.current.pokedex (PokedexState), Pokedex (fichas de Essentials) y
## PokedexConfig (res://data/pokedex/pokedex_config.tres: qué Pokédex hay).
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
## Escala del sprite pequeño dentro del hexágono de cada fila (como el icono de B2W2).
@export var row_icon_scale := 0.25
@export_range(3, 10) var rows_visible := 6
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
var _rows: Array[Control] = []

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
	for i in rows_visible:
		var row := _make_row()
		%Rows.add_child(row)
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
	var sp := BattleDex.get_species(id)
	return Array(sp.get_type_names()) if sp != null else []


func _make_row() -> Control:
	var row := Control.new()
	row.custom_minimum_size = Vector2(384, 48)
	var bg := TextureRect.new()
	bg.name = "Bg"
	bg.scale = Vector2(2, 2)
	row.add_child(bg)
	var icon := AnimatedSpeciesRect.new()
	icon.name = "Icon"
	icon.playing = false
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
	_refresh_list()


func _refresh_list() -> void:
	for i in _rows.size():
		var idx := scroll + i
		var row := _rows[i]
		row.visible = idx < entries.size()
		if not row.visible:
			continue
		var id := entries[idx]
		var seen := data.pokedex.is_seen(id)
		var caught := data.pokedex.is_caught(id)
		(row.get_node("Bg") as TextureRect).texture = row_cursor if idx == cursor else (row_caught if caught else row_seen)
		(row.get_node("Num") as Label).text = "%03d" % dex_number(id)
		(row.get_node("Name") as Label).text = Pokedex.display_name(id) if seen else unknown_name
		var icon := row.get_node("Icon") as AnimatedSpeciesRect
		icon.display_scale = row_icon_scale
		if seen:
			icon.set_species(id)
		else:
			icon.set_sheet(null)
		icon.visible = icon.texture != null
		if icon.visible:
			# Cabe en el hexágono (40 px de alto).
			var shown := icon.size * icon.scale
			if shown.y > 40.0:
				icon.scale *= 40.0 / shown.y
			icon.pivot_offset = Vector2.ZERO
			icon.position = Vector2(96, 24) - icon.size * icon.scale / 2.0
	(%Empty as Label).visible = entries.is_empty()
	var sel := entries[cursor] if cursor < entries.size() else ""
	_show_sprite(%ListSprite, sel, data.pokedex.is_seen(sel) if not sel.is_empty() else false)
	(%ListName as Label).text = ("Nº %03d  %s" % [dex_number(sel), Pokedex.display_name(sel) if data.pokedex.is_seen(sel) else unknown_name]) if not sel.is_empty() else ""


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
		if _hold > REPEAT_DELAY and (_hold - REPEAT_DELAY) % REPEAT_RATE == 0:
			keys |= held & dirs
	else:
		_hold = 0
	_prev = held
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
