class_name BattleEscape
extends RefCounted
## Huir de un combate salvaje como en Black 2 / White 2 (pokebw2 src/ov167):
## - Al elegir HUIR (BattleClient_ActionSelectEscape → CheckEscapeBlocked / IsMonTrapped,
##   btl_client.c) se mira si algún Pokémon del jugador está atrapado: Sombra Trampa, Trampa Arena
##   (si toca el suelo), Imán (si es de tipo Acero), Mal de Ojo / Bloqueo / Telaraña, los ataques que
##   atrapan (Atadura, Constricción, Giro Fuego, Torbellino, Tenaza, Bucle Arena...) y Arraigo. Si lo
##   está, sale el mensaje (0x365 con la habilidad, 0x4a sin ella) y vuelve el menú sin gastar el
##   turno. La Bola de Humo o Fuga de cualquier Pokémon propio en el campo lo evitan.
## - Al huir (ServerControl_EscapeSub, btl_server_flow.c): con Bola de Humo o Fuga se huye seguro
##   (con su mensaje); si no, si el Pokémon es más rápido que el primer rival se huye; si no, la
##   probabilidad sobre 256 es (vel · 128 / vel_rival) + 30 · intentos fallidos. Las velocidades
##   son las de la ficha, sin cambios de características (RawBattleMonStat). Cada fallo suma un
##   intento (hasta 30) y gasta el turno: «¡No has podido escapar!» (0x49).
##
##   var r := BattleEscape.try_escape(battle, mon, attempts, func(n): return battle.random(n))
##   # r = {result: "escaped" | "failed" | "blocked", message, popup_mon, popup_ability, ...}

## Los textos (res/text/system 0017/0018 de pokebw2: GotAwaySafely, CouldntGetAway, CantEscape,
## PreventsEscape y FledUsingIts), en castellano.
const ESCAPED_TEXT := "¡Escapaste sin problemas!"
const FAILED_TEXT := "¡No has podido escapar!"
const CANT_ESCAPE_TEXT := "¡No puedes escapar!"
const PREVENTS_TEXT := "¡{nombre} impide la huida con {habilidad}!"
const SMOKE_BALL_TEXT := "¡{nombre} ha huido gracias a su {objeto}!"

## Tope de los intentos fallidos (ServerControl_Escape: escapeAttempts ≤ 30).
const MAX_ATTEMPTS := 30

## Volátiles del simulador que dejan atrapado como las condiciones de B2W2 (CONDITION_MEAN_LOOK,
## CONDITION_BIND, CONDITION_INGRAIN). Los de generaciones posteriores (Bastión Final, Pulpoder,
## Presa Firme) no existen en B2W2, pero el simulador los tiene y también atrapan.
const TRAP_VOLATILES := ["trapped", "partiallytrapped", "ingrain", "noretreat", "octolock", "jawlock"]


## El objeto del Pokémon fuera del combate (Callable(PSPokemon) -> id), para los que el simulador no
## tiene porque no hacen nada en el combate de Showdown (la Bola de Humo): lo pone el puente.
static var held_item_of: Callable


## El objeto equipado: el del simulador o, si allí no hay ninguno y no lo ha perdido en el combate,
## el de la partida (held_item_of).
static func held_item(mon: PSPokemon) -> String:
	var it := String(mon.item) if mon.item != null else ""
	if it.is_empty() and held_item_of.is_valid() and not JS.truthy(mon.lastItem):
		it = String(held_item_of.call(mon))
	return it


## ¿Puede usar su objeto? (CanMonUseHeldItem: Zoquete, Embargo, Zona Mágica).
static func _item_usable(mon: PSPokemon) -> bool:
	return not JS.truthy(mon.ignoringItem())


## La habilidad que cuenta (BATTLEMON_EFFECTIVE_ABILITY): ninguna si está anulada.
static func _ability(mon: PSPokemon) -> String:
	if JS.truthy(mon.ignoringAbility()):
		return ""
	return String(mon.ability)


static func _has_volatile(mon: PSPokemon, id: String) -> bool:
	return JS.truthy(JS.getp(mon.volatiles, id))


## Los Pokémon del jugador en el campo y en pie (los numCoverPos del cliente).
static func _actives(side: PSSide) -> Array:
	var out := []
	for s in side.active:
		if s != null and not s.fainted:
			out.append(s)
	return out


## Bola de Humo o Fuga en algún Pokémon propio en el campo: el que la tiene (o null).
## Devuelve {mon, kind: "item" | "ability"}.
static func sure_escape(side: PSSide) -> Dictionary:
	for s in _actives(side):
		if _item_usable(s) and held_item(s) == "smokeball":
			return {"mon": s, "kind": "item"}
		if _ability(s) == "runaway":
			return {"mon": s, "kind": "ability"}
	return {}


## IsMonTrappedByArenaTrap: ¿toca el suelo? (Gravedad, Antiaéreo, Arraigo, Bola Férrea lo atan;
## Levitación, tipo Volador, Levitón, Telequinesis y Globo lo libran).
static func _grounded(battle: PSBattle, mon: PSPokemon) -> bool:
	var usable := _item_usable(mon)
	if JS.truthy(battle.field.getPseudoWeather("gravity")):
		return true
	if _has_volatile(mon, "smackdown") or _has_volatile(mon, "ingrain"):
		return true
	if usable and String(mon.item) == "ironball":
		return true
	if _ability(mon) == "levitate" or JS.truthy(mon.hasType("Flying")):
		return false
	if _has_volatile(mon, "magnetrise") or _has_volatile(mon, "telekinesis"):
		return false
	if usable and String(mon.item) == "airballoon":
		return false
	return true


## IsMonTrapped: {trapper: PSPokemon, ability: id} si una habilidad de un rival adyacente lo
## atrapa; {trapper: mon, ability: ""} si es una condición; {} si no está atrapado.
static func trapped_by(battle: PSBattle, mon: PSPokemon) -> Dictionary:
	for foe in mon.adjacentFoes():
		if foe == null or foe.fainted:
			continue
		var ab := _ability(foe)
		if ab == "shadowtag" and _ability(mon) != "shadowtag":
			return {"trapper": foe, "ability": ab}
		if ab == "arenatrap" and _grounded(battle, mon):
			return {"trapper": foe, "ability": ab}
		if ab == "magnetpull" and JS.truthy(mon.hasType("Steel")):
			return {"trapper": foe, "ability": ab}
	for v in TRAP_VOLATILES:
		if _has_volatile(mon, v):
			return {"trapper": mon, "ability": ""}
	return {}


## CheckEscapeBlocked: el primer Pokémon propio atrapado (con quién y cómo), o {} si se puede huir.
static func check_blocked(battle: PSBattle, side: PSSide) -> Dictionary:
	if not sure_escape(side).is_empty():
		return {}
	for s in _actives(side):
		var t := trapped_by(battle, s)
		if not t.is_empty():
			t["mon"] = s
			return t
	return {}


## La probabilidad de huir sobre 256 (ServerControl_EscapeSub), o 256 si es más rápido.
static func chance(speed: int, foe_speed: int, attempts: int) -> int:
	if foe_speed <= 0 or speed > foe_speed:
		return 256
	return (((speed << 12) / foe_speed) * 128 >> 12) + mini(attempts, MAX_ATTEMPTS) * 30


## Velocidad de la ficha, sin cambios de características (RawBattleMonStat).
static func raw_speed(mon: PSPokemon) -> int:
	return int(JS.getp(mon.storedStats, "spe"))


## El rival con el que se compara la velocidad: el primero del lado rival (GetClientMonData(1, 0)).
static func first_foe(battle: PSBattle) -> PSPokemon:
	var foes: Array = battle.p2.active
	return foes[0] if foes.size() > 0 else null


## Intenta huir con `mon` (el Pokémon que elige HUIR). `attempts`: los intentos fallidos de antes.
## `rand`: Callable(n) -> 0..n-1 (BattleRandom). Devuelve:
##   result: "blocked" (atrapado: no gasta el turno), "escaped" o "failed" (gasta el turno);
##   message: el texto que se enseña; name_of: Callable para los nombres, opcional;
##   popup_mon / popup_ability: la ventana de habilidad que va antes del mensaje (Fuga, Sombra
##   Trampa...), si la hay.
static func try_escape(battle: PSBattle, mon: PSPokemon, attempts: int, rand: Callable, name_of := Callable()) -> Dictionary:
	var side: PSSide = mon.side
	var nm := func(p: PSPokemon) -> String:
		return String(name_of.call(p)) if name_of.is_valid() else String(p.name)
	var blocked := check_blocked(battle, side)
	if not blocked.is_empty():
		var ab := String(blocked["ability"])
		if ab.is_empty():
			return {"result": "blocked", "message": CANT_ESCAPE_TEXT}
		var trapper: PSPokemon = blocked["trapper"]
		var ab_name := ItemEffects.ability_name(ab)
		return {"result": "blocked", "popup_mon": trapper, "popup_ability": ab,
			"message": PREVENTS_TEXT.format({"nombre": nm.call(trapper), "habilidad": ab_name})}
	var sure := sure_escape(side)
	if not sure.is_empty():
		var holder: PSPokemon = sure["mon"]
		if sure["kind"] == "ability":
			return {"result": "escaped", "popup_mon": holder, "popup_ability": "runaway", "message": ESCAPED_TEXT}
		var item := GameItem.get_item(&"smokeball")
		var item_name := item.name if item != null else "Bola de Humo"
		return {"result": "escaped", "message": SMOKE_BALL_TEXT.format({"nombre": nm.call(holder), "objeto": item_name})}
	var foe := first_foe(battle)
	if foe != null:
		var c := chance(raw_speed(mon), raw_speed(foe), attempts)
		if c < 256 and int(rand.call(256)) >= c:
			return {"result": "failed", "message": FAILED_TEXT, "chance": c}
	return {"result": "escaped", "message": ESCAPED_TEXT}
