@tool
class_name StorageInfoPanel
extends PanelContainer
## Datos del Pokémon bajo el cursor (scenes/storage/storage_info_panel.tscn): sprite (%Sprite),
## nombre (%NameLabel), número (%NumberLabel), nivel (%LevelLabel), sexo (%GenderLabel), tipos
## (%TypesLabel), habilidad (%AbilityValue), objeto (%ItemValue) y naturaleza (%NatureValue). Los
## títulos y los nombres de tipos salen del CSV de idiomas. `format_callback` (func(pkmn, info) ->
## void) puede cambiar o añadir datos antes de enseñarlos.

## func(pkmn: PartyPokemon, info: Dictionary) -> void: retoca los textos (claves de `info`).
var format_callback: Callable

@export var sprite_scale := 1.0

var pokemon: PartyPokemon


func _ready() -> void:
	_captions()
	show_pokemon(null)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_captions()
		show_pokemon(pokemon)


func _captions() -> void:
	(%AbilityCaption as Label).text = tr("INFO_ABILITY")
	(%ItemCaption as Label).text = tr("INFO_ITEM")
	(%NatureCaption as Label).text = tr("INFO_NATURE")


## Enseña un Pokémon (o la casilla vacía con null).
func show_pokemon(p: PartyPokemon) -> void:
	pokemon = p
	var info := info_for(p)
	if format_callback.is_valid():
		format_callback.call(p, info)
	(%NameLabel as Label).text = info["name"]
	(%NumberLabel as Label).text = info["number"]
	(%LevelLabel as Label).text = info["level"]
	(%GenderLabel as Label).text = info["gender"]
	(%GenderLabel as Label).modulate = Color(0.55, 0.75, 1) if info["gender"] == "♂" else Color(1, 0.6, 0.7)
	(%TypesLabel as Label).text = info["types"]
	(%AbilityValue as Label).text = info["ability"]
	(%ItemValue as Label).text = info["item"]
	(%NatureValue as Label).text = info["nature"]
	(%Details as Control).visible = p != null
	var spr: AnimatedSpeciesRect = %Sprite
	if p == null:
		spr.set_sheet(null)
		return
	spr.display_scale = sprite_scale
	spr.set_species(p.species, false, p.shiny, p.gender == "F")
	var area := (%SpriteArea as Control).size
	spr.position = Vector2(area.x / 2.0, area.y) - Vector2(spr.size.x * spr.scale.x / 2.0, spr.size.y * spr.scale.y)
	spr.pivot_offset = Vector2.ZERO


## Textos de un Pokémon (claves: name, number, level, gender, types, ability, item, nature).
func info_for(p: PartyPokemon) -> Dictionary:
	if p == null:
		return {"name": tr("INFO_EMPTY"), "number": "", "level": "", "gender": "", "types": "", "ability": "",
			"item": "", "nature": ""}
	var sp := p.get_species()
	var types: Array = []
	if sp != null:
		for t in sp.get_type_names():
			types.append(tr("TYPE_" + String(t).to_upper()))
	var ability := p.ability
	var ab := BattleDex.get_ability(p.ability) if not p.ability.is_empty() else null
	if ab != null:
		ability = ab.name
	var item := tr("INFO_NONE")
	if not String(p.item).is_empty():
		var it := GameItem.get_item(p.item)
		item = it.name if it != null else String(p.item)
	return {"name": p.display_name(), "number": tr("INFO_NUMBER") % (sp.num if sp != null else 0),
		"level": tr("INFO_LEVEL") % p.level, "gender": {"M": "♂", "F": "♀"}.get(p.gender, ""),
		"types": " / ".join(types), "ability": ability, "item": item, "nature": p.nature}
