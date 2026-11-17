class_name SpeciesSprites
extends RefCounted
## Sprites de las especies: los animados (res://graphics/pokemon/animated/<id>/front.png, back.png,
## front_shiny.png..., importados con tools/rpg/import_animated_sprites.py) y, si no hay, los
## estáticos de Essentials (res://graphics/pokemon/front|back/<id>.png).
##
## Una hoja animada son fotogramas de 160×160 en fila o en cuadrícula, como los anima
## sprite_animator.gd de PokemonGodotPersonal: hframes = ancho / 160, vframes = alto / 160, a
## 0,12 s por fotograma. Aquí además se mira con la imagen qué fotogramas tienen algo (la última
## fila de una cuadrícula puede venir a medias) y dónde está el Pokémon dentro del fotograma
## (unión de los píxeles usados de todos): sus pies van al suelo y se puede recortar el hueco.
## Los animados son de píxel ×1 (estilo DS) y los de Essentials ×2: `animated_scale` los iguala.

const ANIMATED_DIR := "res://graphics/pokemon/animated"
const FRAME := 160

## Escala de los animados para que midan como los de Essentials (192 px = 96 de la DS ×2).
static var animated_scale := 2.0
## Segundos por fotograma (sprite_animator.gd: 120 ms).
static var frame_time := 0.12
## Preferir los animados cuando existen.
static var use_animated := true

static var _info := {}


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
## está el Pokémon dentro del fotograma), scale}. Se calcula una vez por hoja.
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
		var fs := FRAME if w % FRAME == 0 and h % FRAME == 0 else h
		var hf := maxi(1, w / fs)
		var vf := maxi(1, h / fs)
		info["hframes"] = hf
		info["vframes"] = vf
		info["size"] = Vector2i(fs, fs)
		info["scale"] = animated_scale
		info["animated"] = true
		var img := tex.get_image()
		if img != null:
			if img.is_compressed():
				img.decompress()
			var used := Rect2i()
			var last := 0
			for i in hf * vf:
				var r := Rect2i((i % hf) * fs, (i / hf) * fs, fs, fs)
				var u := img.get_region(r).get_used_rect()
				if u.size.x > 0:
					last = i
					used = u if used.size.x == 0 else used.merge(u)
			info["frames"] = last + 1
			if used.size.x > 0:
				info["used"] = used
	_info[key] = info
	return info


## Rect del fotograma `i` en la hoja (en píxeles de la textura).
static func frame_rect(info: Dictionary, i: int) -> Rect2:
	var fs: Vector2i = info["size"]
	var hf: int = info["hframes"]
	return Rect2((i % hf) * fs.x, (i / hf) * fs.y, fs.x, fs.y)
