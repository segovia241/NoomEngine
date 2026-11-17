class_name OverworldSprites
extends RefCounted
## Hojas de los Pokémon en el mapa (seguidores): res://graphics/pokemon/overworld/<id>/ con las
## mismas variantes que sus sprites de combate (tools/rpg/import_overworld_sprites.py):
##   ow.png, ow_shiny.png, ow_female.png, ow_female_shiny.png
## Cada hoja son 6 fotogramas cuadrados en fila (32×32, o 64×64 los grandes):
##   abajo 0, abajo 1, arriba 0, arriba 1, izquierda 0, izquierda 1  (derecha = izquierda volteada)

const DIR := "res://graphics/pokemon/overworld"
## Imágenes de la tabla STANDARD de pokeemerald -> fotograma de la hoja:
##   0 mira S, 1 mira N, 2 mira O, 3-4 anda S, 5-6 anda N, 7-8 anda O
const FRAME_MAP := [0, 2, 4, 1, 1, 3, 3, 5, 5]

static var _cache := {}


static func sprite_id(species: String) -> String:
	var out := ""
	for ch in species.to_lower():
		if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9"):
			out += ch
	return out


## Ruta de la hoja (o ""): hembra/variocolor si la hay, si no la más cercana; sin forma, la especie base.
static func path(species: String, shiny := false, female := false) -> String:
	var ids := [sprite_id(species)]
	if species.contains("-"):
		ids.append(sprite_id(species.get_slice("-", 0)))
	var names: Array = []
	if female:
		names.append("ow_female_shiny.png" if shiny else "ow_female.png")
		if shiny:
			names.append("ow_female.png")
	if shiny:
		names.append("ow_shiny.png")
	names.append("ow.png")
	for id in ids:
		for n in names:
			var p := DIR.path_join(id).path_join(n)
			if ResourceLoader.exists(p):
				return p
	return ""


static func graphics(species: String, shiny := false, female := false) -> RpgObjectGraphics:
	var p := path(species, shiny, female)
	if p.is_empty():
		return null
	if _cache.has(p):
		return _cache[p]
	var tex: Texture2D = load(p)
	var g := from_texture(tex)
	_cache[p] = g
	return g


## Gráfico de una hoja de Pokémon (6 fotogramas cuadrados).
static func from_texture(tex: Texture2D) -> RpgObjectGraphics:
	var g := RpgObjectGraphics.new()
	g.texture = tex
	var h := int(tex.get_height())
	g.frame_size = Vector2i(h, h)
	g.frame_map = PackedInt32Array(FRAME_MAP)
	g.anim_table = RpgObjectGraphics.AnimTable.STANDARD
	g.shadow_size = RpgObjectGraphics.ShadowSize.L if h > 32 else RpgObjectGraphics.ShadowSize.M
	return g


static func for_pokemon(p: PartyPokemon) -> RpgObjectGraphics:
	return graphics(p.species, p.shiny, p.gender == "F")
