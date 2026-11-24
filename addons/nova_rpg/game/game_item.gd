@tool
class_name GameItem
extends Resource
## Objeto de la mochila (datos de juego: nombre, bolsillo, precio, usos, efecto). Uno por
## archivo en res://data/items/<id>.tres (generados desde PBS/items.txt de Essentials con
## tools/rpg/build_items.py). Se cargan solo los que se usan: GameItem.get_item("potion").
##
## No es el objeto de combate: si el objeto tiene efecto en el motor de Showdown (Restos, bayas,
## Cinta Elección...), `battle_item` es su id en el Dex de combate (BattleDex.get_item) y es lo
## que lleva equipado el Pokémon en combate.
##
## El efecto al usarlo es `effect` + `effect_params` (ver ItemEffects): por ejemplo Poción =
## heal_hp {amount: 20}. Para un objeto con comportamiento propio, deja `effect` vacío o pon un id
## nuevo y regístralo con ItemEffects.register(id, callable).

const DIR := "res://data/items"

## Uso fuera de combate (FieldUse de Essentials).
enum FieldUse { NONE, ON_POKEMON, DIRECT, TM, HM, TR }
## Uso en combate (BattleUse de Essentials).
enum BattleUse { NONE, ON_POKEMON, ON_MOVE, ON_BATTLER, ON_FOE, DIRECT }

## Bolsillos por defecto (Settings.bag_pocket_names de Essentials). PlayerBag.POCKET_COUNT.
const POCKET_ITEMS := 1
const POCKET_MEDICINE := 2
const POCKET_BALLS := 3
const POCKET_MACHINES := 4
const POCKET_BERRIES := 5
const POCKET_MAIL := 6
const POCKET_BATTLE := 7
const POCKET_KEY := 8

@export var id: StringName
@export var name := ""
@export var name_plural := ""
## Bolsillo (1-8, ver POCKET_*).
@export_range(1, 8) var pocket := 1
@export var price := 0
## Precio de venta (-1 = la mitad del precio).
@export var sell_price := -1
@export_multiline var description := ""
## Icono. Si está vacío se usa res://graphics/items/<id>.png (lo que deja el importador de Nova).
@export var icon: Texture2D

@export_group("Usos")
@export var field_use: FieldUse = FieldUse.NONE
@export var battle_use: BattleUse = BattleUse.NONE
## Se gasta al usarlo (las MT, MO y objetos clave no).
@export var consumable := true
## Movimiento que enseña (MT/MO/DT), id de Showdown.
@export var move: StringName
## Etiquetas de Essentials: KeyItem, Berry, PokeBall, Healing, EvolutionStone, Mail...
@export var flags: PackedStringArray = []

@export_group("Efecto")
## Id del efecto (ItemEffects): heal_hp, cure_status, revive, restore_pp, teach_move...
@export var effect: StringName
@export var effect_params: Dictionary = {}

@export_group("Combate")
## Id del objeto en el Dex de combate (para llevarlo equipado en un combate de Showdown).
@export var battle_item: StringName

static var _cache: Dictionary = {}


static func get_item(item_id: StringName) -> GameItem:
	if item_id == &"":
		return null
	if _cache.has(item_id):
		return _cache[item_id]
	var path := DIR.path_join(String(item_id) + ".tres")
	var it: GameItem = load(path) as GameItem if ResourceLoader.exists(path) else null
	_cache[item_id] = it
	return it


static func clear_cache() -> void:
	_cache.clear()


## Ids de todos los objetos del proyecto (ordenados).
static func list_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for f in DirAccess.get_files_at(DIR):
		f = f.trim_suffix(".remap")
		if f.ends_with(".tres") and not ids.has(f.get_basename()):
			ids.append(f.get_basename())
	ids.sort()
	return ids


static var _mo: Dictionary = {}
static var _mo_leidas := false


## ¿Lo enseña una MO del proyecto? (isPkmMoveHmMove de B2W2: esos no se olvidan al aprender otro).
## Mira los objetos `hm*.tres` con FieldUse.HM; se lee una vez.
static func es_movimiento_mo(move_id: String) -> bool:
	if not _mo_leidas:
		_mo_leidas = true
		for f in DirAccess.get_files_at(DIR):
			f = f.trim_suffix(".remap")
			if f.begins_with("hm") and f.ends_with(".tres"):
				var it := get_item(StringName(f.get_basename()))
				if it != null and it.is_hm() and it.move != &"":
					_mo[BattleUtils.to_id(String(it.move))] = true
	return _mo.has(BattleUtils.to_id(move_id))


func has_flag(flag: String) -> bool:
	return flags.has(flag)


func is_key_item() -> bool:
	return has_flag("KeyItem") or pocket == POCKET_KEY


func is_machine() -> bool:
	return field_use in [FieldUse.TM, FieldUse.HM, FieldUse.TR]


func is_hm() -> bool:
	return field_use == FieldUse.HM


func is_berry() -> bool:
	return has_flag("Berry")


func is_poke_ball() -> bool:
	return has_flag("PokeBall")


func is_mail() -> bool:
	return has_flag("Mail") or has_flag("IconMail")


## Objetos que no se pueden tirar ni dar (Essentials: is_important?).
func is_important() -> bool:
	return is_key_item() or field_use == FieldUse.HM or field_use == FieldUse.TM


## ¿Se puede equipar a un Pokémon?
func can_hold() -> bool:
	return not is_important()


func get_sell_price() -> int:
	return sell_price if sell_price >= 0 else price / 2


func can_use_in_field() -> bool:
	return field_use != FieldUse.NONE


func can_use_in_battle() -> bool:
	return battle_use != BattleUse.NONE


## Nombre en singular o plural.
func display_name(quantity: int = 1) -> String:
	return name_plural if quantity != 1 and not name_plural.is_empty() else name


const ICONS_DIR := "res://graphics/items"


## El icono del objeto: el del recurso o, si no tiene, res://graphics/items/<id>.png.
func get_icon() -> Texture2D:
	if icon != null:
		return icon
	var p := ICONS_DIR.path_join(String(id) + ".png")
	return load(p) if ResourceLoader.exists(p) else null
