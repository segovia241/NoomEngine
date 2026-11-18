class_name NovaAssetImporter
extends RefCounted
## Importa recursos de especies y objetos a un proyecto de Nova: sprites de combate (fijos o
## animados), sprites del mapa, iconos de menú, gritos e iconos de objetos. Lo usan la pestaña
## «Recursos» de Nova y tools/dev/import_assets.gd.
##
##   var imp := NovaAssetImporter.new(ruta_del_proyecto)
##   var rows := imp.plan(["/ruta/a/carpeta", "/ruta/a/pikachu.png"])   # qué haría (sin tocar nada)
##   imp.apply(rows)                                                       # lo hace
##
## Cada archivo se identifica solo:
##   - tipo, por su carpeta (Front, Back, Icons, Items, Cries, Followers, overworld... de Essentials,
##     PokemonGodotPersonal o Nova), por su nombre (anim_front, back, overworld, icon...) y por el
##     tamaño de la imagen;
##   - especie u objeto, por el nombre del archivo o de su carpeta: «pikachu», «PIKACHU»,
##     «Pikachu-Alola», «025» (número de la Pokédex), «CHARIZARD_1» (forma 1), carpetas de forma
##     de PokemonGodotPersonal («charizard/mega_x»);
##   - variante: «_shiny» / carpeta «shiny», «_female» / carpeta «female».
## Con `targets` se aplica cada archivo a las especies que se digan (una o muchas), sin mirar su
## nombre. Los requisitos de cada tipo: REQUIREMENTS y docs/ASSETS.md.

enum Kind { AUTO, FRONT, BACK, ANIM_FRONT, ANIM_BACK, OVERWORLD, ICON, CRY, ITEM_ICON }
enum Status { OK, WARN, ERROR, SKIP }

const KIND_NAMES := {
	Kind.AUTO: "Automático", Kind.FRONT: "Combate (frente)", Kind.BACK: "Combate (espalda)",
	Kind.ANIM_FRONT: "Combate animado (frente)", Kind.ANIM_BACK: "Combate animado (espalda)",
	Kind.OVERWORLD: "Mapa (seguidor)", Kind.ICON: "Icono de menú", Kind.CRY: "Grito",
	Kind.ITEM_ICON: "Icono de objeto",
}

## Requisitos de cada tipo (se enseñan en la pestaña y en docs/ASSETS.md).
const REQUIREMENTS := {
	Kind.FRONT: "PNG cuadrado (Essentials: 192×192; cualquier tamaño cuadrado vale). El Pokémon con los pies abajo en el centro. Fondo transparente.",
	Kind.BACK: "Igual que el de frente, visto de espaldas.",
	Kind.ANIM_FRONT: "PNG con fotogramas de 160×160 (el tamaño del proyecto: nova_battle/sprites/animated_frame_size), leídos de izquierda a derecha y de arriba abajo; ancho y alto, múltiplos de 160. Las animaciones largas van en varias filas porque Godot no admite texturas de más de 16384 px: una tira más larga se reparte sola. Los fotogramas vacíos del final se ignoran. A 0,12 s por fotograma.",
	Kind.ANIM_BACK: "Igual que el animado de frente, visto de espaldas.",
	Kind.OVERWORLD: "PNG con fotogramas cuadrados (32×32 o 64×64). Formatos: fila de 6 (abajo ×2, arriba ×2, izquierda ×2; Nova y PokemonGodotPersonal), fila de 8 (arriba, abajo, izquierda, derecha ×2; pokebw2) o cuadrícula 4×4 de Essentials (filas abajo, izquierda, derecha, arriba). Se convierte solo al de Nova.",
	Kind.ICON: "PNG de 2 fotogramas cuadrados en fila (Essentials: 128×64) o en columna (PokemonGodotPersonal: 32×64); con uno solo, no se anima.",
	Kind.CRY: "Audio .ogg (recomendado), .wav o .mp3. «_faint» en el nombre: el grito al debilitarse.",
	Kind.ITEM_ICON: "PNG cuadrado y pequeño (Essentials: 48×48). El nombre es el id del objeto (POTION.png, potion.png).",
}

const IMAGE_EXT := ["png", "webp", "jpg", "jpeg"]
const AUDIO_EXT := ["ogg", "wav", "mp3"]
const SPECIES_JSON := "res://tools/battle/data/gen9/species.json"
## Formas numeradas de Essentials (CHARIZARD_1) -> id de Showdown (tools/rpg/build_essentials_forms.py).
const ESSENTIALS_FORMS_JSON := "res://tools/rpg/data/essentials_forms.json"
## Carpetas de forma de PokemonGodotPersonal -> sufijo del id de Showdown.
const FORM_IDS := {"gigantamax": "gmax", "galarian": "galar", "alolan": "alola", "hisuian": "hisui",
	"paldean": "paldea", "female": "f"}
## Nombres de Essentials que no coinciden con el id de Showdown.
const NAME_FIXES := {"nidoranfe": "nidoranf", "nidoranma": "nidoranm"}
## Palabras del nombre o la carpeta que no son la especie.
const NOISE := ["front", "back", "anim", "animated", "shiny", "female", "male", "icon", "icons", "ow",
	"overworld", "followers", "faint", "normal", "sprite", "sprites", "graphics", "pokemon", "cries", "items",
	"f", "m", "s"]

## Ruta absoluta del proyecto.
var project := ""
## Lado de los fotogramas de las hojas animadas (el del proyecto: nova_battle/sprites/animated_frame_size).
var frame_size := 160
## Lado máximo de una textura en Godot.
const MAX_TEXTURE_SIZE := 16384
## No tocar lo que ya existe (false: se sobrescribe).
var only_missing := true
## Tipo de todos los archivos (AUTO = detectarlo).
var force_kind: Kind = Kind.AUTO
## Especies a las que aplicar cada archivo (vacío = la de su nombre). Ver parse_species().
var targets: PackedStringArray = PackedStringArray()
## Solo estas especies (vacío = todas). Ver parse_species().
var only_species: PackedStringArray = PackedStringArray()
## Variante cuando se aplica a `targets` o el archivo no la dice.
var shiny := false
var female := false
## Incluir variocolores, hembras y formas que traigan los archivos.
var include_shiny := true
var include_female := true
var include_forms := true

static var _catalog: Dictionary = {}
static var _ess_forms: Dictionary = {}
static var _by_num: Dictionary = {}
var _items: Dictionary = {}


func _init(project_path: String = "") -> void:
	project = project_path
	frame_size = project_frame_size(project_path)
	_load_catalog()
	_load_items()


# ---------------------------------------------------------------------------
# Catálogo de especies y objetos
# ---------------------------------------------------------------------------

## Generación de un número de la Pokédex Nacional.
static func gen_of(num: int) -> int:
	for g in GEN_ENDS.size():
		if num <= GEN_ENDS[g]:
			return g + 1
	return 0


const GEN_ENDS := [151, 251, 386, 493, 649, 721, 809, 905, 1025]


static func _load_catalog() -> void:
	if not _catalog.is_empty():
		return
	if FileAccess.file_exists(ESSENTIALS_FORMS_JSON):
		var f: Variant = JSON.parse_string(FileAccess.get_file_as_string(ESSENTIALS_FORMS_JSON))
		if f is Dictionary:
			_ess_forms = f
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SPECIES_JSON)) if FileAccess.file_exists(SPECIES_JSON) else null
	if not d is Dictionary:
		return
	for id in d:
		var e: Dictionary = d[id]
		var num := int(e.get("num", 0))
		_catalog[id] = {"name": e.get("name", id), "num": num, "gen": int(e.get("gen", 0)) if e.get("gen") else gen_of(num),
			"base": BattleStageView.sprite_id(String(e.get("baseSpecies", ""))) if e.get("baseSpecies") else "",
			"forme_order": e.get("formeOrder", [])}
		var n := int(e.get("num", 0))
		if n > 0 and not e.get("baseSpecies") and not _by_num.has(n):
			_by_num[n] = id


func _load_items() -> void:
	_items.clear()
	var dir := project.path_join("data/items")
	if DirAccess.dir_exists_absolute(dir):
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".tres"):
				_items[f.get_basename()] = true


## Lado de los fotogramas animados de un proyecto (su project.godot; 160 si no lo dice).
static func project_frame_size(project_path: String) -> int:
	var cfg := project_path.path_join("project.godot")
	if FileAccess.file_exists(cfg):
		var m := RegEx.create_from_string("(?m)^sprites/animated_frame_size\\s*=\\s*(\\d+)").search(FileAccess.get_file_as_string(cfg))
		if m != null:
			return maxi(1, int(m.get_string(1)))
	return 160


static func catalog() -> Dictionary:
	_load_catalog()
	return _catalog


static func species_name(id: String) -> String:
	return String(catalog().get(id, {}).get("name", id))


## Especies de un texto con nombres y condiciones separadas por comas:
##   «pikachu, eevee», «1-151» (números de la Pokédex), «gen 3», «gen 1-2», «todas»,
##   y como filtro «base» (sin formas). Devuelve ids de Showdown.
static func parse_species(text: String) -> PackedStringArray:
	var cat := catalog()
	var out := PackedStringArray()
	var seen := {}
	var base_only := false
	var tokens := text.to_lower().replace(";", ",").split(",", false)
	for raw in tokens:
		if raw.strip_edges() == "base":
			base_only = true
	for raw in tokens:
		var t := raw.strip_edges()
		var ids: Array = []
		if t.is_empty() or t == "base":
			continue
		if t in ["todas", "todos", "all", "*"]:
			ids = cat.keys()
		elif t.begins_with("gen"):
			var r := _range(t.trim_prefix("gen").strip_edges())
			for id in cat:
				if int(cat[id]["gen"]) >= r.x and int(cat[id]["gen"]) <= r.y:
					ids.append(id)
		elif RegEx.create_from_string("^\\d+\\s*(-\\s*\\d+)?$").search(t) != null:
			var r := _range(t)
			for id in cat:
				if int(cat[id]["num"]) >= r.x and int(cat[id]["num"]) <= r.y:
					ids.append(id)
		else:
			var id := resolve_species(t)
			if not id.is_empty():
				ids.append(id)
		for id in ids:
			if base_only and not String(cat[id]["base"]).is_empty():
				continue
			if not seen.has(id):
				seen[id] = true
				out.append(id)
	return out


static func _range(t: String) -> Vector2i:
	var parts := t.replace(" ", "").split("-")
	var a := int(parts[0])
	var b := int(parts[1]) if parts.size() > 1 else a
	return Vector2i(mini(a, b), maxi(a, b))


## Id de Showdown de un nombre («Pikachu-Alola», «PIKACHU», «025», «CHARIZARD_1», «mr. mime»).
## "" si no es una especie.
static func resolve_species(name: String, form_index: int = -1) -> String:
	var cat := catalog()
	var t := name.strip_edges()
	if t.is_valid_int():
		var n := int(t)
		var base: String = _by_num.get(n, "")
		return _form_of(base, form_index) if not base.is_empty() else ""
	var id := BattleStageView.sprite_id(t)
	id = NAME_FIXES.get(id, id)
	if cat.has(id):
		return _form_of(id, form_index)
	return ""


static func _form_of(id: String, form_index: int) -> String:
	if form_index <= 0:
		return id
	var order: Array = catalog().get(id, {}).get("forme_order", [])
	if form_index < order.size():
		return BattleStageView.sprite_id(String(order[form_index]))
	return ""


# ---------------------------------------------------------------------------
# Plan: qué se haría con cada archivo
# ---------------------------------------------------------------------------

## Archivos de unas rutas (los de dentro de las carpetas, recursivamente).
static func collect_files(paths: PackedStringArray) -> PackedStringArray:
	var out := PackedStringArray()
	for p in paths:
		if DirAccess.dir_exists_absolute(p):
			_walk(p, out)
		elif FileAccess.file_exists(p):
			out.append(p)
	return out


static func _walk(dir: String, out: PackedStringArray) -> void:
	for d in DirAccess.get_directories_at(dir):
		if not d.begins_with("."):
			_walk(dir.path_join(d), out)
	for f in DirAccess.get_files_at(dir):
		var ext := f.get_extension().to_lower()
		if ext in IMAGE_EXT or ext in AUDIO_EXT:
			out.append(dir.path_join(f))


## Filas del plan para unas rutas (archivos o carpetas). Cada fila:
## {source, kind, target (especie u objeto), shiny, female, faint, dest (relativa al proyecto),
##  convert ("" | "ow6" | "ow8" | "ow4x4" | "icon_v"), status (Status), notes, include}
func plan(paths: PackedStringArray) -> Array:
	_load_items()
	var rows: Array = []
	var only := {}
	for id in only_species:
		only[id] = true
	for f in collect_files(paths):
		for row in plan_file(f):
			if not only.is_empty() and row["kind"] != Kind.ITEM_ICON and not only.has(row["target"]):
				continue
			rows.append(row)
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return [a["status"], a["target"], a["kind"]] < [b["status"], b["target"], b["kind"]])
	# Dos archivos al mismo destino: se queda el primero (el que va mejor) y el otro se salta.
	var taken := {}
	for r in rows:
		if r["status"] in [Status.ERROR, Status.SKIP] or String(r["dest"]).is_empty():
			continue
		if taken.has(r["dest"]):
			r["status"] = Status.SKIP
			r["include"] = false
			r["notes"].append("ya va otro archivo a ese destino: " + String(taken[r["dest"]]).get_file())
		else:
			taken[r["dest"]] = r["source"]
	return rows


## Filas de un archivo (varias si se aplica a varias especies).
func plan_file(path: String) -> Array:
	var g := guess(path)
	if g.get("skip", false):
		return []
	if force_kind != Kind.AUTO:
		g["kind"] = force_kind
	var rows: Array = []
	if not targets.is_empty() and g["kind"] != Kind.ITEM_ICON:
		for id in targets:
			var row := g.duplicate()
			row["target"] = id
			row["shiny"] = shiny or g["shiny"]
			row["female"] = female or g["female"]
			rows.append(_finish(row))
	else:
		rows.append(_finish(g))
	return rows


## Qué parece un archivo: tipo, especie u objeto y variante (sin validar el tamaño aún).
func guess(path: String) -> Dictionary:
	var p := path.replace("\\", "/")
	var ext := p.get_extension().to_lower()
	var file := p.get_file()
	var stem := file.get_basename()
	var lower_stem := stem.to_lower()
	var folders := Array(p.get_base_dir().to_lower().split("/"))
	var near: Array = folders.slice(maxi(0, folders.size() - 3))
	var row := {"source": path, "kind": Kind.AUTO, "target": "", "shiny": false, "female": false, "faint": false,
		"dest": "", "convert": "", "status": Status.OK, "notes": [], "info": [], "include": true, "form_index": -1}
	var hint := ""
	# Variante por carpeta o nombre.
	for f in near:
		if String(f).contains("shiny"):
			row["shiny"] = true
		if String(f) == "female" or String(f).ends_with(" female"):
			row["female"] = true
	var tokens := Array(lower_stem.replace("-", "_").replace(" ", "_").split("_", false))
	if tokens.has("shiny"):
		row["shiny"] = true
	if tokens.has("female") or (tokens.size() > 1 and tokens[-1] == "f" and not lower_stem.ends_with("-f")):
		row["female"] = true
	if tokens.has("faint"):
		row["faint"] = true
	if tokens.has("shadow") or stem == "000":
		row["skip"] = true   # Pokémon oscuros (Colosseum) e imagen de relleno de Essentials
	# Tipo por extensión y carpeta.
	if ext in AUDIO_EXT:
		row["kind"] = Kind.CRY
	else:
		for f in near:
			var s := String(f)
			if s.begins_with("items"):
				row["kind"] = Kind.ITEM_ICON
			elif s.begins_with("icons"):
				row["kind"] = Kind.ICON
			elif s.begins_with("followers") or s.begins_with("overworld"):
				row["kind"] = Kind.OVERWORLD
			elif s.begins_with("front"):
				row["kind"] = Kind.FRONT
			elif s.begins_with("back"):
				row["kind"] = Kind.BACK
			elif s.begins_with("footprints"):
				row["skip"] = true
		# Nombres de PokemonGodotPersonal (una carpeta por especie).
		if lower_stem.begins_with("anim_front"):
			row["kind"] = Kind.ANIM_FRONT
			hint = "<folder>"
		elif lower_stem.begins_with("front"):
			row["kind"] = Kind.FRONT
			hint = "<folder>"
		elif lower_stem.begins_with("back"):
			row["kind"] = Kind.BACK
			hint = "<folder>"
		elif lower_stem.begins_with("overworld") or lower_stem.begins_with("ow"):
			row["kind"] = Kind.OVERWORLD
			hint = "<folder>"
		elif lower_stem == "icon":
			row["kind"] = Kind.ICON
			hint = "<folder>"
		elif lower_stem.begins_with("footprint"):
			row["skip"] = true
	# Objeto.
	if row["kind"] == Kind.ITEM_ICON:
		var iid := BattleStageView.sprite_id(stem)
		row["target"] = iid
		return row
	# Especie: del nombre del archivo o, en PokemonGodotPersonal, de la carpeta (y su forma).
	if hint == "<folder>":
		var parent := String(folders[-1]) if not folders.is_empty() else ""
		var grand := String(folders[-2]) if folders.size() > 1 else ""
		var id := resolve_species(parent)
		if id.is_empty() and not grand.is_empty():
			var base := resolve_species(grand)
			if not base.is_empty():
				var sub: String = FORM_IDS.get(parent, BattleStageView.sprite_id(parent.trim_suffix("_cap")))
				id = base + sub if catalog().has(base + sub) else ""
				if id.is_empty():
					row["notes"].append("forma desconocida: %s/%s" % [grand, parent])
		row["target"] = id
		return row
	var form_index := -1
	var name_tokens: Array = []
	for t in tokens:
		if String(t) in NOISE:
			continue
		if String(t).is_valid_int() and not name_tokens.is_empty():
			form_index = int(t)
			continue
		name_tokens.append(t)
	var name := "_".join(name_tokens)
	var target := ""
	var form_known := false
	if form_index > 0:
		var key := "%s_%d" % [BattleStageView.sprite_id(name).to_upper(), form_index]
		for k in _ess_forms:
			if BattleStageView.sprite_id(String(k)) == BattleStageView.sprite_id(key):
				target = _ess_forms[k]
				form_known = true
				break
	if target.is_empty():
		target = resolve_species(name, form_index)
	if target.is_empty():
		target = resolve_species(lower_stem)   # «pikachu-alola», «mr. mime»...
	if target.is_empty() and not name_tokens.is_empty():
		target = resolve_species("".join(name_tokens))
	row["target"] = target
	row["form_index"] = form_index
	if form_index > 0 and not target.is_empty() and not form_known:
		row["notes"].append("forma %d = %s (por el orden de formas de Showdown; compruébalo)" % [form_index, species_name(target)])
	return row


## Comprueba la imagen, decide el tipo final, el destino y el estado.
func _finish(row: Dictionary) -> Dictionary:
	var notes: Array = row["notes"]
	var kind: Kind = row["kind"]
	var ext := String(row["source"]).get_extension().to_lower()
	# Objetos.
	if kind == Kind.ITEM_ICON:
		if not _items.has(row["target"]):
			return _error(row, "no hay un objeto «%s» en el proyecto (data/items)" % row["target"])
		var img := _image(row["source"])
		if img == null:
			return _error(row, "no se puede leer la imagen")
		if img.get_width() != img.get_height():
			notes.append("no es cuadrado (%d×%d)" % [img.get_width(), img.get_height()])
		row["dest"] = "graphics/items/%s.png" % row["target"]
		return _check_dest(row)
	if String(row["target"]).is_empty():
		return _error(row, "no se reconoce la especie «%s»" % String(row["source"]).get_file().get_basename())
	if not include_shiny and row["shiny"] or not include_female and row["female"]:
		row["status"] = Status.SKIP
		notes.append("variante desactivada en las opciones")
		return row
	if not include_forms and not String(catalog().get(row["target"], {}).get("base", "")).is_empty():
		row["status"] = Status.SKIP
		notes.append("formas desactivadas en las opciones")
		return row
	var suf := ("_female" if row["female"] else "") + ("_shiny" if row["shiny"] else "")
	var id: String = row["target"]
	# Gritos.
	if kind == Kind.CRY:
		if not ext in AUDIO_EXT:
			return _error(row, "un grito tiene que ser .ogg, .wav o .mp3")
		row["dest"] = "audio/cries/%s%s.%s" % [id, "_faint" if row["faint"] else "", ext]
		return _check_dest(row)
	if not ext in IMAGE_EXT:
		return _error(row, "no es una imagen ni un audio")
	var img := _image(row["source"])
	if img == null:
		return _error(row, "no se puede leer la imagen")
	var w := img.get_width()
	var h := img.get_height()
	# Tipo por tamaño cuando no lo dice la carpeta o el nombre.
	if kind == Kind.AUTO:
		if w == h:
			kind = Kind.FRONT
		elif w == 2 * h and h <= 64 or h == 2 * w and w <= 64:
			kind = Kind.ICON
		elif (w == 6 * h or w == 8 * h) and h <= 64:
			kind = Kind.OVERWORLD
		elif _frames(w, h) > 1:
			kind = Kind.ANIM_FRONT
		else:
			return _error(row, "no se sabe qué es (%d×%d): elige el tipo" % [w, h])
	# Fijo o animado según tenga uno o varios fotogramas.
	if kind in [Kind.FRONT, Kind.BACK] and w != h:
		if _frames(w, h) > 1:
			kind = Kind.ANIM_FRONT if kind == Kind.FRONT else Kind.ANIM_BACK
			row["info"].append("tiene %d fotogramas: animado" % _frames(w, h))
		else:
			return _error(row, "un sprite de combate tiene que ser cuadrado (%d×%d)" % [w, h])
	if kind in [Kind.ANIM_FRONT, Kind.ANIM_BACK] and w == h and w != frame_size:
		kind = Kind.FRONT if kind == Kind.ANIM_FRONT else Kind.BACK
		row["info"].append("un solo fotograma: sprite fijo")
	row["kind"] = kind
	match kind:
		Kind.FRONT, Kind.BACK:
			if w < 64:
				notes.append("muy pequeño (%d×%d); Essentials usa 192×192" % [w, h])
			row["dest"] = "graphics/pokemon/%s/%s%s.png" % ["front" if kind == Kind.FRONT else "back", id, suf]
		Kind.ANIM_FRONT, Kind.ANIM_BACK:
			if _frames(w, h) < 1:
				return _error(row, "no se divide en fotogramas de %d×%d (%d×%d): ancho y alto tienen que ser múltiplos de %d" % [frame_size, frame_size, w, h, frame_size])
			if w > MAX_TEXTURE_SIZE or h > MAX_TEXTURE_SIZE:
				row["convert"] = "grid:%d" % frame_size
				var n := _frames(w, h)
				var cols := MAX_TEXTURE_SIZE / frame_size
				row["info"].append("pasa de %d px (Godot no lo admite): %d fotogramas en %d filas de %d" % [MAX_TEXTURE_SIZE, n, ceili(float(n) / cols), cols])
			var side := "front" if kind == Kind.ANIM_FRONT else "back"
			row["dest"] = "graphics/pokemon/animated/%s/%s%s.png" % [id, side, suf]
		Kind.OVERWORLD:
			if w == 6 * h:
				row["convert"] = ""
			elif w == 8 * h:
				row["convert"] = "ow8"
				row["info"].append("fila de 8 (pokebw2): se reordena")
			elif w == h and w % 4 == 0:
				row["convert"] = "ow4x4"
				row["info"].append("cuadrícula 4×4 de Essentials: se convierte")
			else:
				return _error(row, "formato de mapa no reconocido (%d×%d): fila de 6 o de 8, o cuadrícula 4×4" % [w, h])
			row["dest"] = "graphics/pokemon/overworld/%s/ow%s.png" % [id, suf]
		Kind.ICON:
			if h == 2 * w:
				row["convert"] = "icon_v"
				row["info"].append("2 fotogramas en columna: se ponen en fila")
			elif w != 2 * h and w != h:
				return _error(row, "un icono es de 2 fotogramas cuadrados (%d×%d)" % [w, h])
			elif w == h:
				notes.append("un solo fotograma: no se anima")
			row["dest"] = "graphics/pokemon/icons/%s%s.png" % [id, suf]
	return _check_dest(row)


## Fotogramas de una hoja de w × h con fotogramas de `frame_size` (0 si no se divide así).
func _frames(w: int, h: int) -> int:
	if w % frame_size == 0 and h % frame_size == 0:
		return (w / frame_size) * (h / frame_size)
	return 0


func _check_dest(row: Dictionary) -> Dictionary:
	if FileAccess.file_exists(project.path_join(row["dest"])):
		if only_missing:
			row["status"] = Status.SKIP
			row["notes"].append("ya existe")
		else:
			row["status"] = Status.WARN
			row["notes"].append("se sobrescribe")
	elif not row["notes"].is_empty() and row["status"] == Status.OK:
		row["status"] = Status.WARN
	return row


func _error(row: Dictionary, why: String) -> Dictionary:
	row["status"] = Status.ERROR
	row["notes"].append(why)
	row["include"] = false
	return row


func _image(path: String) -> Image:
	var img := Image.new()
	return img if img.load(path) == OK else null


## Revalida una fila tras cambiarle la especie, el tipo o la variante a mano.
func refresh_row(row: Dictionary) -> Dictionary:
	var r := row.duplicate(true)
	r["notes"] = []
	r["info"] = []
	r["status"] = Status.OK
	r["include"] = true
	r["convert"] = ""
	return _finish(r)


# ---------------------------------------------------------------------------
# Aplicar
# ---------------------------------------------------------------------------

## Escribe las filas incluidas que no tengan error ni se salten. Devuelve {"written", "failed"}.
func apply(rows: Array) -> Dictionary:
	var written := 0
	var failed: Array = []
	for row in rows:
		if not row.get("include", true) or row["status"] in [Status.ERROR, Status.SKIP]:
			continue
		var dst := project.path_join(row["dest"])
		DirAccess.make_dir_recursive_absolute(dst.get_base_dir())
		var err := OK
		if String(row["convert"]).is_empty() and String(row["source"]).get_extension().to_lower() in ["png", "ogg", "wav", "mp3"]:
			err = DirAccess.copy_absolute(row["source"], dst)
		elif row["kind"] == Kind.CRY:
			err = DirAccess.copy_absolute(row["source"], dst)
		else:
			var img := _image(row["source"])
			if img == null:
				err = ERR_FILE_CORRUPT
			else:
				img.convert(Image.FORMAT_RGBA8)
				err = _convert(img, String(row["convert"])).save_png(dst)
		if err == OK:
			written += 1
		else:
			failed.append([row["source"], error_string(err)])
	return {"written": written, "failed": failed}


## Reparte los fotogramas de una hoja (leídos de izquierda a derecha y de arriba abajo) en una
## cuadrícula que no pase de `max_size` px de ancho, en el mismo orden.
static func reflow(img: Image, fs: int, max_size: int = MAX_TEXTURE_SIZE) -> Image:
	var in_cols := img.get_width() / fs
	var n := in_cols * (img.get_height() / fs)
	var cols := mini(n, maxi(1, max_size / fs))
	var rows := ceili(float(n) / cols)
	var out := Image.create(cols * fs, rows * fs, false, Image.FORMAT_RGBA8)
	for i in n:
		var src := Rect2i((i % in_cols) * fs, (i / in_cols) * fs, fs, fs)
		out.blit_rect(img, src, Vector2i((i % cols) * fs, (i / cols) * fs))
	return out


## Pasa los formatos de mapa e icono al de Nova.
static func _convert(img: Image, how: String) -> Image:
	if how.begins_with("grid:"):
		return reflow(img, int(how.get_slice(":", 1)), MAX_TEXTURE_SIZE)
	match how:
		"ow8", "ow4x4", "ow6":
			var frames: Array = []
			if how == "ow4x4":
				var fs := img.get_width() / 4
				# Essentials: filas abajo, izquierda, derecha, arriba; columnas 0 quieto, 1 paso.
				for rc in [[0, 0], [0, 1], [3, 0], [3, 1], [1, 0], [1, 1]]:
					frames.append(img.get_region(Rect2i(rc[1] * fs, rc[0] * fs, fs, fs)))
			elif how == "ow8":
				var fs := img.get_height()
				for i in [2, 3, 0, 1, 4, 5]:   # pokebw2: arriba, arriba, abajo, abajo, izquierda...
					frames.append(img.get_region(Rect2i(i * fs, 0, fs, fs)))
			else:
				return img
			var fs2: int = frames[0].get_width()
			var out := Image.create(fs2 * 6, fs2, false, Image.FORMAT_RGBA8)
			for i in 6:
				out.blit_rect(frames[i], Rect2i(0, 0, fs2, fs2), Vector2i(i * fs2, 0))
			return out
		"icon_v":
			var s := img.get_width()
			var out := Image.create(s * 2, s, false, Image.FORMAT_RGBA8)
			out.blit_rect(img, Rect2i(0, 0, s, s), Vector2i.ZERO)
			out.blit_rect(img, Rect2i(0, s, s, s), Vector2i(s, 0))
			return out
	return img


# ---------------------------------------------------------------------------
# Qué tiene ya el proyecto
# ---------------------------------------------------------------------------

## Cuántas especies (sin formas) tienen cada tipo de recurso, y cuántos objetos tienen icono.
func coverage() -> Dictionary:
	var cat := catalog()
	var bases := 0
	for id in cat:
		if String(cat[id]["base"]).is_empty() and int(cat[id]["num"]) > 0:
			bases += 1
	var count := func(dir: String, is_dir: bool) -> int:
		var d := project.path_join(dir)
		if not DirAccess.dir_exists_absolute(d):
			return 0
		var names := DirAccess.get_directories_at(d) if is_dir else DirAccess.get_files_at(d)
		var n := 0
		for f in names:
			var stem := String(f).get_basename()
			if is_dir or (not stem.contains("_") and String(f).get_extension() in ["png", "ogg", "wav", "mp3"]):
				n += 1
		return n
	_load_items()
	return {"species": bases, "front": count.call("graphics/pokemon/front", false),
		"back": count.call("graphics/pokemon/back", false), "animated": count.call("graphics/pokemon/animated", true),
		"overworld": count.call("graphics/pokemon/overworld", true), "icons": count.call("graphics/pokemon/icons", false),
		"cries": count.call("audio/cries", false), "items": _items.size(),
		"item_icons": count.call("graphics/items", false)}


static func describe_row(row: Dictionary) -> String:
	var t := String(row["target"])
	if row["kind"] != Kind.ITEM_ICON and not t.is_empty():
		t = species_name(t)
	var v := ""
	if row["female"]:
		v += " ♀"
	if row["shiny"]:
		v += " ★"
	return t + v
