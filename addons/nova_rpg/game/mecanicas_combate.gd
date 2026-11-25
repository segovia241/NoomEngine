class_name MecanicasCombate
## Flags de las mecánicas de combate: Megaevolución, Ultraexplosión, Movimientos Z, Dinamax y
## Teracristalización. Cada una tiene un modo (GameFlags «mecanica_<tipo>», en DEBUG > Combate y en
## los .pks con `setvar(VAR_MECANICA_<TIPO>, modo)`):
##   0 NO       no se ofrece nunca;
##   1 NORMAL   como en los juegos: hace falta su objeto clave en la mochila (Mega Aro, Pulsera Z,
##              Maximuñequera, Teraorbe); el Dinamax, además, solo en una zona Dinamax (Espada y
##              Escudo: estadios, guaridas) y la Teracristalización con el Teraorbe cargado (Escarlata
##              y Púrpura: se gasta al usarla y se recarga al curar en un Centro Pokémon);
##   2 FORZADA  se ofrece sin objeto, zona ni carga.
## En todos los modos manda Showdown: el Pokémon tiene que poder (la Megapiedra, el Cristal Z, la
## especie…), cada mecánica una vez por combate y lado, y un mismo Pokémon no combina dos (no se
## dinamiza un Mega ni uno con Cristal Z; no teracristaliza con Cristal Z o si puede megaevolucionar).
## Varias mecánicas distintas en un mismo combate con Pokémon distintos, sí (como National Dex).
## Solo filtran lo que se ofrece al jugador: el rival no usa mecánicas (su bot va con probabilidad 0).

enum Modo { NO = 0, NORMAL = 1, FORZADA = 2 }

## Tipo de mecánica (el de BattleScene.mechanic_kinds sin X/Y) -> GameFlags.
const FLAGS := {"mega": "mecanica_mega", "ultra": "mecanica_ultra", "zmove": "mecanica_zmove",
	"dynamax": "mecanica_dynamax", "tera": "mecanica_tera"}
## La var de los .pks de cada flag (NovaScript las redirige a GameFlags).
const VARS := {"VAR_MECANICA_MEGA": "mecanica_mega", "VAR_MECANICA_ULTRA": "mecanica_ultra",
	"VAR_MECANICA_Z": "mecanica_zmove", "VAR_MECANICA_DINAMAX": "mecanica_dynamax",
	"VAR_MECANICA_TERA": "mecanica_tera"}
## Objeto clave de cada mecánica en modo normal (data/items).
const OBJETOS := {"mega": "megaring", "ultra": "zring", "zmove": "zring", "dynamax": "dynamaxband",
	"tera": "teraorb"}
const NOMBRES := {"mega": "Megaevolución", "ultra": "Ultraexplosión", "zmove": "Movimientos Z",
	"dynamax": "Dinamax", "tera": "Teracristalización"}

## Puesto por un script antes de un combate en un estadio o una guarida: cuenta como zona Dinamax.
const FLAG_ZONA_DINAMAX := "FLAG_ZONA_DINAMAX"
## El Teraorbe está gastado (se pone al teracristalizar en modo normal; HealPlayerParty lo quita).
const FLAG_TERAORBE_SIN_CARGA := "FLAG_TERAORBE_SIN_CARGA"

## Lo pone el mapa al entrar: RpgMap.dynamax_zone (2D) o «zona_dinamax» del JSON (3D).
static var zona_dinamax_mapa := false


## "megax" / "megay" -> "mega".
static func base(kind: String) -> String:
	return "mega" if kind.begins_with("mega") else kind


static func modo(kind: String) -> int:
	var f: String = FLAGS.get(base(kind), "")
	return GameFlags.value(f) if not f.is_empty() else Modo.NORMAL


static func set_modo(kind: String, m: int) -> void:
	var f: String = FLAGS.get(base(kind), "")
	if not f.is_empty():
		GameFlags.set_value(f, m)


static func en_zona_dinamax() -> bool:
	return zona_dinamax_mapa or NovaScript.get_flag(FLAG_ZONA_DINAMAX)


static func teraorbe_cargado() -> bool:
	return not NovaScript.get_flag(FLAG_TERAORBE_SIN_CARGA)


static func recargar_teraorbe() -> void:
	NovaScript.set_flag(FLAG_TERAORBE_SIN_CARGA, false)


## Tras teracristalizar el jugador: en modo normal se gasta la carga.
static func usada(kind: String) -> void:
	if base(kind) == "tera" and modo("tera") == Modo.NORMAL:
		NovaScript.set_flag(FLAG_TERAORBE_SIN_CARGA, true)


## Por qué no se ofrece (vacío = sí se ofrece, si Showdown deja). `objetos`: el objeto clave de cada
## tipo (BattleScene.key_items); `tiene`: (StringName) -> bool, la mochila por defecto.
static func motivo(kind: String, objetos: Dictionary = OBJETOS, tiene: Callable = Callable()) -> String:
	var k := base(kind)
	match modo(k):
		Modo.NO:
			return "%s desactivada" % NOMBRES.get(k, k)
		Modo.FORZADA:
			return ""
	var item := String(objetos.get(k, OBJETOS.get(k, "")))
	if not item.is_empty():
		var ok: bool = bool(tiene.call(StringName(item))) if tiene.is_valid() \
				else (PlayerData.current != null and PlayerData.current.bag.has(StringName(item)))
		if not ok:
			return "falta %s" % _nombre_objeto(item)
	if k == "dynamax" and not en_zona_dinamax():
		return "fuera de una zona Dinamax"
	if k == "tera" and not teraorbe_cargado():
		return "Teraorbe sin carga"
	return ""


static func permitida(kind: String, objetos: Dictionary = OBJETOS, tiene: Callable = Callable()) -> bool:
	return motivo(kind, objetos, tiene).is_empty()


static func _nombre_objeto(id: String) -> String:
	var it: Variant = GameItem.get_item(StringName(id))
	return String(it.name) if it != null else id
