class_name SpeciesSprites
extends RefCounted
## Sprites de las especies: los animados (res://graphics/pokemon/animated/<id>/front.png, back.png,
## front_shiny.png..., importados con tools/rpg/import_animated_sprites.py) y, si no hay, los
## estáticos de Essentials (res://graphics/pokemon/front|back/<id>.png).
##
## Una hoja animada son fotogramas cuadrados de `frame_size()` px (por defecto 160; propiedad del
## proyecto nova_battle/sprites/animated_frame_size) leídos de izquierda a derecha y de arriba
## abajo, como los anima sprite_animator.gd de PokemonGodotPersonal: hframes = ancho / 160,
## vframes = alto / 160, a 0,12 s por fotograma. Las animaciones largas van en varias filas porque
## una textura de Godot no puede pasar de 16384 px de ancho ni de alto (el importador de Nova las
## reparte solo). Una imagen que no se puede dividir así (p. ej. 64×64) es un solo fotograma. Aquí además se mira con la imagen qué fotogramas tienen algo (la última
## fila de una cuadrícula puede venir a medias) y dónde está el Pokémon dentro del fotograma
## (unión de los píxeles usados de todos): sus pies van al suelo y se puede recortar el hueco.
## Los animados son de píxel ×1 (estilo DS) y los de Essentials ×2: `animated_scale` los iguala.
##
## Las hojas de B2W2 (tools/extract/bw2_pokemon.py: `python3 tools/extract/extract_bw2.py pokemon`) llevan
## al lado un `front.json` / `back.json` (común a front_shiny, front_female...): celdas de
## `frame_size` (no cuadradas), `columns` por fila, `frame_count` fotogramas únicos y la línea de
## tiempo de B2W2 (`sequences[0].frames`: [fotograma, ticks a 60 por segundo], en bucle). Con él, la
## hoja se anima con su ritmo original (`frame_at`); sin él, como las de PokemonGodotPersonal.

const ANIMATED_DIR := "res://graphics/pokemon/animated"
## Lado de cada fotograma de las hojas animadas si el proyecto no dice otro.
const DEFAULT_FRAME_SIZE := 160
const FRAME_SIZE_SETTING := "nova_battle/sprites/animated_frame_size"
## Lado máximo de una textura en Godot: las hojas más largas van en cuadrícula.
const MAX_TEXTURE_SIZE := 16384

## Escala de los animados para que midan como los de Essentials (192 px = 96 de la DS ×2).
static var animated_scale := 2.0
## Segundos por fotograma (sprite_animator.gd: 120 ms).
static var frame_time := 0.12
## Preferir los animados cuando existen.
static var use_animated := true

static var _info := {}


## Lado de cada fotograma de las hojas animadas (propiedad del proyecto; por defecto 160).
static func frame_size() -> int:
	return maxi(1, int(ProjectSettings.get_setting(FRAME_SIZE_SETTING, DEFAULT_FRAME_SIZE)))


## Hoja animada de una especie (o "" si no hay). Prueba hembra, variocolor y la especie base.
static func animated_path(species: String, back: bool, shiny := false, female := false) -> String:
	if not use_animated:
		return ""
	var ids := [BattleStageView.sprite_id(species)]
	if species.contains("-"):
		ids.append(BattleStageView.sprite_id(species.get_slice("-", 0)))
	var side := "back" if back else "front"
	for id in ids:
		var names: Array = []
		if female:
			names.append("%s_female%s.png" % [side, "_shiny" if shiny else ""])
		names.append("%s%s.png" % [side, "_shiny" if shiny else ""])
		if shiny:
			names.append(side + ".png")
		for n in names:
			var p := ANIMATED_DIR.path_join(id).path_join(n)
			if ResourceLoader.exists(p):
				return p
	return ""


## La hoja animada o, si no hay, el sprite estático (o null).
static func texture(species: String, back: bool, shiny := false, female := false) -> Texture2D:
	var p := animated_path(species, back, shiny, female)
	if not p.is_empty():
		return load(p)
	return BattleStageView.species_texture(species, back, shiny, female)


## Icono de menú de la especie (res://graphics/pokemon/icons/<id>.png: 2 fotogramas cuadrados en
## fila, como los de Essentials), con sus variantes _female, _shiny y _female_shiny. null si no hay.
const ICONS_DIR := "res://graphics/pokemon/icons"


static func icon(species: String, shiny := false, female := false) -> Texture2D:
	var ids := [BattleStageView.sprite_id(species)]
	if species.contains("-"):
		ids.append(BattleStageView.sprite_id(species.get_slice("-", 0)))
	var suffixes: Array = []
	if female:
		suffixes.append("_female_shiny" if shiny else "_female")
	if shiny:
		suffixes.append("_shiny")
	suffixes.append("")
	for id in ids:
		for suf in suffixes:
			var p: String = ICONS_DIR.path_join(id + suf + ".png")
			if ResourceLoader.exists(p):
				return load(p)
	return null


static func is_animated(tex: Texture2D) -> bool:
	return tex != null and tex.resource_path.begins_with(ANIMATED_DIR)


## {hframes, vframes, frames (los que tienen algo), size (del fotograma), used (Rect2i: dónde
## está el Pokémon dentro del fotograma), scale; con el .json de B2W2 también origin (Vector2i: el
## origen de MCSS en la celda, el punto del suelo) y la línea de tiempo}. Se calcula una vez por hoja.
static func sheet_info(tex: Texture2D) -> Dictionary:
	if tex == null:
		return {}
	var key := tex.resource_path if not tex.resource_path.is_empty() else str(tex.get_instance_id())
	if _info.has(key):
		return _info[key]
	var w := tex.get_width()
	var h := tex.get_height()
	var info := {"hframes": 1, "vframes": 1, "frames": 1, "size": Vector2i(w, h), "used": Rect2i(0, 0, w, h),
		"scale": 1.0, "animated": false}
	if is_animated(tex):
		# Fotogramas de frame_size() de izquierda a derecha y de arriba abajo; una imagen que no se
		# puede dividir así es un solo fotograma.
		var fs := frame_size()
		var hf := w / fs
		var vf := h / fs
		if w % fs != 0 or h % fs != 0 or hf < 1 or vf < 1:
			fs = mini(w, h)
			hf = 1
			vf = 1
		var fsz := Vector2i(fs, fs)
		var meta := sheet_meta(tex.resource_path)
		if not meta.is_empty():
			var mfs: Array = meta.get("frame_size", [fs, fs])
			fsz = Vector2i(int(mfs[0]), int(mfs[1]))
			hf = maxi(1, int(meta.get("columns", 1)))
			vf = maxi(1, ceili(float(meta.get("frame_count", 1)) / hf))
			# El origen de MCSS dentro de cada celda: el punto del suelo de B2W2 (los voladores
			# quedan por encima de él).
			var o: Array = meta.get("origin", [])
			if o.size() == 2:
				info["origin"] = Vector2i(int(o[0]), int(o[1]))
			var seqs: Array = meta.get("sequences", [])
			if not seqs.is_empty():
				var seq: Dictionary = seqs[0]
				info["timeline"] = seq.get("frames", [])
				info["loop"] = bool(seq.get("loop", true))
				info["loop_start"] = int(seq.get("loop_start", 0))
				info["fps"] = float(meta.get("fps", 60))
		info["hframes"] = hf
		info["vframes"] = vf
		info["size"] = fsz
		info["scale"] = animated_scale
		info["animated"] = true
		var img := tex.get_image()
		if img != null:
			if img.is_compressed():
				img.decompress()
			var used := Rect2i()
			var last := 0
			for i in hf * vf:
				var r := Rect2i((i % hf) * fsz.x, (i / hf) * fsz.y, fsz.x, fsz.y)
				var u := img.get_region(r).get_used_rect()
				if u.size.x > 0:
					last = i
					used = u if used.size.x == 0 else used.merge(u)
			info["frames"] = last + 1
			if used.size.x > 0:
				info["used"] = used
	_info[key] = info
	return info


## El .json de una hoja de B2W2 (front.json para front.png, front_shiny.png, front_female.png...), o {}.
static func sheet_meta(sheet_path: String) -> Dictionary:
	if sheet_path.is_empty() or not sheet_path.begins_with(ANIMATED_DIR):
		return {}
	var side := sheet_path.get_file().get_basename().get_slice("_", 0)
	var p := sheet_path.get_base_dir().path_join(side + ".json")
	if not FileAccess.file_exists(p):
		return {}
	var data = JSON.parse_string(FileAccess.get_file_as_string(p))
	return data if data is Dictionary else {}


## El fotograma que se ve a los `t` segundos de empezar: con la línea de tiempo de B2W2 (en bucle
## desde `loop_start`), o uno cada `frame_time` si la hoja no la trae.
static func frame_at(info: Dictionary, t: float) -> int:
	var n := int(info.get("frames", 1))
	if n <= 1:
		return 0
	var tl: Array = info.get("timeline", [])
	if tl.is_empty():
		return int(t / maxf(0.001, frame_time)) % n
	var tick := int(t * float(info.get("fps", 60.0)) + 0.0001)   # sin que 0.1 × 60 = 5.9999 se quede atrás
	var total := 0
	for f in tl:
		total += int(f[1])
	if total <= 0:
		return int(tl[0][0])
	if tick >= total:
		if not info.get("loop", true):
			return int(tl[-1][0])
		var start := 0
		for i in int(info.get("loop_start", 0)):
			start += int(tl[i][1])
		var span := total - start
		tick = start + (tick - start) % span if span > 0 else total - 1
	for f in tl:
		tick -= int(f[1])
		if tick < 0:
			return int(f[0])
	return int(tl[-1][0])


## Segundos de una vuelta de la animación (la línea de tiempo entera, o frames × frame_time).
static func cycle_time(info: Dictionary) -> float:
	var tl: Array = info.get("timeline", [])
	if tl.is_empty():
		return int(info.get("frames", 1)) * frame_time
	var total := 0
	for f in tl:
		total += int(f[1])
	return total / float(info.get("fps", 60.0))


## El punto del suelo dentro de la celda: el origen de MCSS (hojas de B2W2) o, si la hoja no lo trae,
## abajo en el centro de lo usado.
static func ground_point(info: Dictionary) -> Vector2:
	if info.has("origin"):
		return Vector2(info["origin"])
	var u: Rect2i = info.get("used", Rect2i())
	return Vector2(u.position.x + u.size.x / 2.0, u.position.y + u.size.y)


## Rect del fotograma `i` en la hoja (en píxeles de la textura).
static func frame_rect(info: Dictionary, i: int) -> Rect2:
	var fs: Vector2i = info["size"]
	var hf: int = info["hframes"]
	return Rect2((i % hf) * fs.x, (i / hf) * fs.y, fs.x, fs.y)
