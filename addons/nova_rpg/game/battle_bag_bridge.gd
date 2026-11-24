class_name BattleBagBridge
extends RefCounted
## La mochila en un combate de Showdown (PSBattleRunner). Showdown no tiene la acción «usar
## objeto», así que se hace como en los juegos: el objeto se aplica al Pokémon (con su mensaje
## en el log del combate) y el jugador gasta su turno (elige «pass»; el rival actúa igual).
##
## También pasa el estado del equipo entre la partida y el combate: PS, estado y PP del
## PlayerData entran al combate (apply_party_state) y salen al terminar (sync_to_party).
##
## PP: Showdown da a todos los movimientos 3 Más PP (PP × 8/5, `ppUps = 3` en el constructor de
## PSPokemon). En B2W2 un Pokémon salvaje o de entrenador tiene los PP del movimiento sin Más PP
## (PokeParty_CreatePkm / PokeParty_SetDefaultMoves) y los del jugador, los suyos con sus Más PP.
## Por eso, al crearse, el puente cambia `calculatePP` del combate para que no sume Más PP (afecta a
## los Pokémon que se creen después: el rival) y apply_party_state pone a los del jugador los PP
## máximos de su PartyPokemon. Al volver a la partida o al capturar, los PP nunca pasan del máximo.
##
##   var bridge := BattleBagBridge.new(runner, party_indices)   # tras procesar ">player p1"
##   var r := bridge.use_item(item, party_index, move_index)
##   if r.ok: bridge.end_turn()

## Combate contra un Pokémon salvaje (Poké Balls y Poké Muñeco solo en ese caso).
var wild := false
## No se pueden lanzar Poké Balls (BTL_SETUP_FLAG_NO_BALLS de B2W2, el aparato de Ghechis): la
## mochila lo dice y la Ball no se usa, ni contra salvajes ni contra entrenadores. Lo pone la escena
## del combate (su `no_balls` o la bandera `FLAG_NO_BALLS` de los scripts).
var no_balls := false
## Captura propia (combates salvajes): Callable(item: GameItem) -> Dictionary {ok, message, consume,
## capture}. Si no hay, la de B2W2 (throw_ball).
var catch_handler: Callable
## Lo que la fórmula de captura no saca del combate (CaptureCalc): "dark_grass", "fishing",
## "dark_place", "night"...
var capture_context: Dictionary = {}
## Los Pokémon salvajes como PartyPokemon, en el orden del equipo rival (opcional): al capturar uno
## se usa el suyo (personalidad, fecha...). Si no hay, se crea desde el combate (caught_pokemon).
var wild_party: Array = []
## Intentos de huida fallidos de este combate (flow->escapeAttempts de B2W2; ver BattleEscape).
var escape_attempts := 0

## Los mensajes de BBagMain_CheckUse (res/text/system/battle_bag.txt de pokebw2).
const BALL_BOXES_FULL := "¡No queda sitio en el PC!"
const BALL_TWO_TARGETS := "¡No es posible! ¡No se puede apuntar\ncuando hay dos Pokémon!"
const BALL_HIDDEN := "¡No es posible! ¡No se puede apuntar\na un Pokémon que no está a la vista!"
## Mensaje 0x43 (TrainerBlockedBallDont, res/text/system/0017.txt) tras desviar la Ball.
const BALL_DEFLECTED := "¡El Entrenador ha bloqueado la Poké Ball!\n¡No seas ladrón!"
const BALL_BLOCKED := "¡No se pueden usar Poké Balls\npor el aparato que ha creado Ghechis!"

var runner: PSBattleRunner
var party: Array[PartyPokemon] = []
## Pokémon del combate en el orden del equipo (side.pokemon cambia de orden al cambiar).
var sim_team: Array = []
## Índice en `party` de cada miembro del equipo de combate.
var party_index_of: PackedInt32Array = []


## `indices`: posición en PlayerData.party de cada Pokémon enviado al combate, en orden.
func _init(r: PSBattleRunner, team_party: Array[PartyPokemon] = [], indices: PackedInt32Array = []) -> void:
	runner = r
	party = team_party
	party_index_of = indices
	var side := get_side()
	if side != null:
		sim_team = Array(side.pokemon).duplicate()
	var b := get_battle()
	if b != null:
		b._dyn["calculatePP"] = base_pp


## PP de un movimiento en el combate sin Más PP (los de B2W2 para salvajes y entrenadores); sustituye
## a PSBattle.calculatePP, que suponía 3. `_pp_ups` se ignora: Showdown siempre pasa 3.
static func base_pp(move: Variant, _pp_ups: Variant = null) -> int:
	return int(JS.getp(move, "pp"))


func get_battle() -> PSBattle:
	return runner.stream.battle if runner != null else null


func get_side() -> PSSide:
	var b := get_battle()
	return b.p1 if b != null else null


## Pokémon del combate de un índice del equipo de la partida (o null si no combate).
func sim_of(party_index: int) -> PSPokemon:
	var i := party_index_of.find(party_index)
	return sim_team[i] if i >= 0 and i < sim_team.size() else null


## Índice en la partida del Pokémon del combate con ese nombre (como sale en el registro), o -1.
func party_index_for_name(name: String) -> int:
	for i in mini(sim_team.size(), party_index_of.size()):
		var s: PSPokemon = sim_team[i]
		if String(s.name) == name:
			return party_index_of[i]
	return -1


## Subida de nivel a mitad de combate (experiencia): el Pokémon del combate toma el nivel y los
## EV de la partida, recalcula sus estadísticas y suma a sus PS lo que crecen los PS máximos.
func apply_level_up(party_index: int) -> void:
	var s := sim_of(party_index)
	if s == null:
		return
	var p := party[party_index]
	s.level = p.level
	JS.setp(s.set_, "level", p.level)
	var evs: Variant = JS.getp(s.set_, "evs")
	if evs != null:
		for k in p.evs:
			JS.setp(evs, k, int(p.evs[k]))
	var battle := get_battle()
	var stats: Variant = battle.spreadModify(JS.getp(s.species, "baseStats"), s.set_)
	var new_max := int(JS.getp(stats, "hp"))
	if JS.truthy(JS.getp(s.species, "maxHP")):
		new_max = int(JS.getp(s.species, "maxHP"))
	var grow := new_max - int(s.baseMaxhp)
	s.setSpecies(s.species)
	if grow > 0 and not s.fainted:
		s.baseMaxhp = new_max
		s.maxhp = new_max
		s.hp = mini(int(s.hp) + grow, new_max)
	if s.has_method("getUpdatedDetails"):
		s.details = s.getUpdatedDetails()


## Evolución a mitad de combate (flag battle_evolution): el Pokémon del combate pasa a la nueva
## especie (tipos, estadísticas, habilidad y PS máximos) y, si no tiene mote, a su nombre.
## Devuelve el nombre que usa ahora en el registro.
func apply_evolution(party_index: int) -> String:
	var s := sim_of(party_index)
	if s == null:
		return ""
	var p := party[party_index]
	var battle := get_battle()
	var species: Variant = battle.dex.species.get_(p.species)
	if not JS.truthy(species):
		return String(s.name)
	JS.setp(s.set_, "species", JS.getp(species, "name"))
	s.baseSpecies = species
	var old_base := int(s.baseMaxhp)
	var stats: Variant = battle.spreadModify(JS.getp(species, "baseStats"), s.set_)
	var new_max := int(JS.getp(stats, "hp"))
	s.setSpecies(species)
	if not s.fainted:
		s.baseMaxhp = new_max
		s.maxhp = new_max
		s.hp = clampi(int(s.hp) + new_max - old_base, 1, new_max)
	var ab := BattleUtils.to_id(p.ability)
	if not ab.is_empty():
		s.baseAbility = ab
		s.ability = ab
	if p.nickname.is_empty():
		s.name = String(JS.getp(species, "baseSpecies"))
		s.fullname = String(s.side.id) + ": " + String(s.name)
	if s.has_method("getUpdatedDetails"):
		s.details = s.getUpdatedDetails()
	return String(s.name)


## PS, estado y PP de la partida -> combate (al empezar, antes del primer turno).
func apply_party_state() -> void:
	for i in mini(sim_team.size(), party_index_of.size()):
		var p := party[party_index_of[i]]
		var s: PSPokemon = sim_team[i]
		s.hp = clampi(p.hp, 0, int(s.maxhp))
		# Nivel Dinamax (PS ×1,5 + 0,05 × nivel al dinamizar). Con 0 (sin dato) se queda el 10 de
		# Showdown (×2). El importador de sets no lee «Dynamax Level:», así que va aquí.
		if p.dynamax_level > 0:
			s.dynamaxLevel = clampi(p.dynamax_level, 0, 10)
		if not p.status.is_empty():
			_set_status(s, p.status)
		_pp_to_sim(p, s)


## Combate -> partida (al abrir la mochila y al terminar).
func sync_to_party() -> void:
	for i in mini(sim_team.size(), party_index_of.size()):
		var p := party[party_index_of[i]]
		var s: PSPokemon = sim_team[i]
		# Dinamizado al acabar: los PS sin el multiplicador del Dinamax.
		p.hp = int(s.getUndynamaxedHP()) if not s.fainted else 0
		p.status = "" if s.fainted or s.status == null else String(s.status)
		for slot in s.baseMoveSlots:
			var k := p.moves.find(String(slot["id"]))
			if k >= 0:
				p.move_pp[k] = clampi(int(slot["pp"]), 0, p.move_max_pp(k))


## Por qué no se puede lanzar una Poké Ball ahora ("" si se puede): BtlvCore_StartItemSelect
## (btlv_core.c, BBagParam.ballError) y sus mensajes de BBagMain_CheckUse (b_bag_main.c). En ese
## orden: equipo y cajas llenos; en salvajes, dos rivales o el rival fuera de la vista (Vuelo,
## Excavar...); y en cualquier combate, BTL_SETUP_FLAG_NO_BALLS. Contra un entrenador sin esa
## bandera sí se lanza (y la desvía: ThrowBall).
func ball_error() -> String:
	var pd := PlayerData.current
	if pd != null and pd.party.size() >= PlayerData.MAX_PARTY and pd.storage.first_free().x < 0:
		return BALL_BOXES_FULL
	if wild:
		var foes := 0
		var b := get_battle()
		if b != null:
			for s in b.p2.active:
				if s != null and not s.fainted:
					foes += 1
		if foes > 1:
			return BALL_TWO_TARGETS
		var target := capture_target()
		if target != null and JS.truthy(target.isSemiInvulnerable()):
			return BALL_HIDDEN
	if no_balls:
		return BALL_BLOCKED
	return ""


## ¿Se puede usar ahora? "" si sí; si no, el motivo.
func check(item: GameItem, party_index: int = -1, move_index: int = -1) -> String:
	var why := ItemEffects.usable_in(item, ItemEffects.Context.BATTLE)
	if not why.is_empty():
		return why
	var e := ItemEffects.effect_of(item)
	match e:
		&"poke_ball":
			return ball_error()
		&"escape_battle":
			return "" if wild else "¡No puedes usar eso aquí!"
		&"poke_flute":
			return ""
		&"guard_spec":
			var side := get_side()
			return ItemEffects.NO_EFFECT if JS.truthy(JS.getp(side.sideConditions, "mist")) else ""
		&"x_item", &"dire_hit":
			var s := _active()
			if s == null:
				return ItemEffects.NO_EFFECT
			if e == &"dire_hit":
				return ItemEffects.NO_EFFECT if JS.truthy(JS.getp(s.volatiles, "focusenergy")) else ""
			var stat: String = item.effect_params.get("stat", "atk")
			return ItemEffects.NO_EFFECT if int(JS.getp(s.boosts, stat)) >= 6 else ""
	if party_index < 0 or party_index >= party.size():
		return ItemEffects.NO_EFFECT
	return ItemEffects.check_on(item, party[party_index], ItemEffects.Context.BATTLE, move_index)


## Usa el objeto. Devuelve {ok, message, consume, flee}. Si ok, falta end_turn().
func use_item(item: GameItem, party_index: int = -1, move_index: int = -1) -> Dictionary:
	sync_to_party()
	var why := check(item, party_index, move_index)
	if not why.is_empty():
		return {"ok": false, "message": why, "consume": false}
	var b := get_battle()
	var e := ItemEffects.effect_of(item)
	var used := "Has usado %s." % item.name
	match e:
		&"poke_ball":
			# ThrowBall (pokebw2 btl_server_flow_sub.c): contra un entrenador la Ball no se gasta
			# (solo se resta si ThrowBall devuelve TRUE, que es en los combates salvajes).
			# El entrenador la desvía (SC_BALL_THROW_TRAINER): la escena hace la animación y el mensaje
			# (BALL_DEFLECTED); la mochila se cierra sin mensaje. Se gasta el turno.
			if not wild:
				return {"ok": true, "consume": false, "message": "", "deflected": true, "target": capture_target()}
			if catch_handler.is_valid():
				return catch_handler.call(item)
			return throw_ball(item)
		&"escape_battle":
			return {"ok": true, "consume": true, "flee": true, "message": "¡Escapaste sin problemas!"}
		&"poke_flute":
			for side in [b.p1, b.p2]:
				for s in side.active:
					if s != null and s.status == "slp":
						s.cureStatus()
			return {"ok": true, "consume": item.consumable, "message": "Has tocado la %s.\n¡Todos los Pokémon se han despertado!" % item.name}
		&"guard_spec":
			b.p1.addSideCondition("mist")
			return {"ok": true, "consume": true, "message": used + "\n¡Tu equipo se ha envuelto en neblina!"}
		&"dire_hit":
			var s := _active()
			s.addVolatile("focusenergy")
			return {"ok": true, "consume": true, "message": used + "\n¡%s se está preparando para luchar!" % s.name}
		&"x_item":
			var s := _active()
			var stat: String = item.effect_params.get("stat", "atk")
			var stages := mini(int(item.effect_params.get("stages", 2)), 6 - int(JS.getp(s.boosts, stat)))
			JS.setp(s.boosts, stat, int(JS.getp(s.boosts, stat)) + stages)
			b.add("-boost", s.toString(), stat, str(stages), "[from] item: " + item.name)
			return {"ok": true, "consume": true, "message": used}
	# Sobre un Pokémon del equipo: se aplica en la partida y se pasa al combate.
	var p := party[party_index]
	var before_hp := p.hp
	var before_status := p.status
	var r := ItemEffects.use_on(item, p, ItemEffects.Context.BATTLE, move_index)
	if not r["ok"]:
		return r
	var s := sim_of(party_index)
	if s != null:
		_push(item, p, s, before_hp, before_status)
	r["message"] = used + "\n" + String(r["message"])
	return r


# ---------------------------------------------------------------------------
# Captura (pokebw2 ThrowBall / CheckBallCapture)
# ---------------------------------------------------------------------------

## El Pokémon al que va la Ball: el primer rival en pie (ThrowBall: BTL_EXPOS_ALL_FOES).
func capture_target() -> PSPokemon:
	var b := get_battle()
	if b == null:
		return null
	for s in b.p2.active:
		if s != null and not s.fainted:
			return s
	return null


## Lanza la Ball contra el salvaje: la fórmula de B2W2 con el PRNG del combate (BattleRandom).
## Devuelve {ok, consume, message: "", capture: {caught, shakes, critical, ball, target, is_new}}:
## la escena del combate hace la animación, los mensajes y, si lo atrapa, lo guarda.
func throw_ball(item: GameItem) -> Dictionary:
	var target := capture_target()
	if target == null:
		return {"ok": true, "consume": true, "message": "Has usado %s.\n¡Pero no había objetivo!" % item.name}
	var ctx := capture_context_for(target, item.id)
	var b := get_battle()
	var r := CaptureCalc.attempt(ctx, func(n: int) -> int: return int(b.random(n)))
	r["ball"] = item.id
	r["target"] = target
	r["is_new"] = r["caught"] and not ctx["already_caught"]
	return {"ok": true, "consume": true, "message": "", "capture": r}


## Lo que la fórmula de captura necesita del objetivo y de la partida.
func capture_context_for(target: PSPokemon, ball: StringName) -> Dictionary:
	var b := get_battle()
	var species := String(JS.getp(target.species, "name"))
	var dex: PokedexState = PlayerData.current.pokedex if PlayerData.current != null else null
	var ctx := capture_context.duplicate()
	ctx.merge({
		"ball": ball,
		"species": species,
		"max_hp": int(target.maxhp),
		"hp": int(target.hp),
		"status": String(target.status) if target.status != null else "",
		"level": int(target.level),
		"types": PackedStringArray(Array(target.getTypes())),
		"turn": maxi(0, int(b.turn) - 1),   # Showdown empieza en el turno 1; flow->turnCount en 0
		"already_caught": dex != null and dex.is_caught(species),
		"dex_caught": dex.caught_count() if dex != null else 0,
	}, true)
	return ctx


## El Pokémon atrapado como PartyPokemon: el de `wild_party` si lo hay; si no, uno nuevo con lo
## que tiene en el combate (especie, nivel, sexo, naturaleza, habilidad, movimientos con sus PP,
## IV, EV, objeto, PS y estado). Lleva la Ball con que se atrapó.
func caught_pokemon(target: PSPokemon, ball: StringName) -> PartyPokemon:
	var b := get_battle()
	var p: PartyPokemon = null
	var i: int = Array(b.p2.pokemon).find(target)
	# side.pokemon cambia de orden con los cambios: si no coincide la especie, se busca por especie y nivel.
	var sp_id := BattleUtils.to_id(String(JS.getp(target.species, "name")))
	if not (i >= 0 and i < wild_party.size() and wild_party[i] is PartyPokemon
			and BattleUtils.to_id(wild_party[i].species) == sp_id):
		i = -1
		for k in wild_party.size():
			if wild_party[k] is PartyPokemon and BattleUtils.to_id(wild_party[k].species) == sp_id \
					and wild_party[k].level == int(target.level):
				i = k
				break
	if i >= 0:
		p = wild_party[i]
	else:
		p = PartyPokemon.new()
		p.species = String(JS.getp(target.species, "name"))
		p.level = int(target.level)
		p.experience = GrowthRate.exp_for(GrowthRate.curve_of(p.species), p.level)
		p.gender = String(target.gender) if target.gender != null and String(target.gender) != "" else "N"
		p.shiny = JS.truthy(JS.getp(target.set_, "shiny"))
		var nature: Variant = JS.getp(target.set_, "nature")
		if JS.truthy(nature):
			p.nature = String(nature)
		p.ability = String(target.baseAbility)
		for k in ["ivs", "evs"]:
			var src: Variant = JS.getp(target.set_, k)
			if src != null:
				var d: Dictionary = p.get(k)
				for st in d:
					var v: Variant = JS.getp(src, st)
					if v != null:
						d[st] = int(v)
		var hap: Variant = target.happiness
		if hap != null:
			p.happiness = int(hap)
		p.personality = randi()
		p.moves = PackedStringArray()
		p.move_pp = PackedInt32Array()
		for slot in target.baseMoveSlots:
			p.moves.append(String(slot["id"]))
		p.reset_pp()
		var held := String(target.item) if target.item != null else ""
		if not held.is_empty() and GameItem.get_item(StringName(held)) != null:
			p.item = StringName(held)
	# Lo que le queda del combate: PS, estado y PP.
	p.hp = clampi(int(target.hp), 0, p.max_hp())
	p.status = String(target.status) if target.status != null and not target.fainted else ""
	for slot in target.baseMoveSlots:
		var k := p.moves.find(String(slot["id"]))
		if k >= 0 and k < p.move_pp.size():
			p.move_pp[k] = clampi(int(slot["pp"]), 0, p.move_max_pp(k))
	p.poke_ball = ball
	# Lo que hacen algunas Balls al atraparlo (4.ª y 5.ª generación): la Sana Ball lo cura y la Amigo
	# Ball le da 200 de amistad.
	match ball:
		&"healball":
			p.heal_full()
		&"friendball":
			p.happiness = 200
	return p


## HUIR con el Pokémon del puesto `slot` (BattleEscape.try_escape, la fórmula de B2W2). Si falla,
## suma un intento (hasta 30); el que llama gasta el turno con «pass». `name_of`: Callable(PSPokemon)
## -> String para los mensajes.
func try_escape(slot: int = 0, name_of := Callable()) -> Dictionary:
	var b := get_battle()
	var side := get_side()
	if b == null or side == null:
		return {"result": "escaped", "message": BattleEscape.ESCAPED_TEXT}
	var mon: PSPokemon = side.active[slot] if slot < side.active.size() and side.active[slot] != null else _active()
	BattleEscape.held_item_of = func(s: PSPokemon) -> String:
		var i := sim_team.find(s)
		return String(party[party_index_of[i]].item) if i >= 0 and i < party_index_of.size() and party_index_of[i] < party.size() else ""
	var r := BattleEscape.try_escape(b, mon, escape_attempts, func(n: int) -> int: return int(b.random(n)), name_of)
	BattleEscape.held_item_of = Callable()
	if r["result"] == "failed":
		escape_attempts = mini(escape_attempts + 1, BattleEscape.MAX_ATTEMPTS)
	return r


## Contadores de evolución de este combate, leídos del registro del simulador (battle.log): cada
## Pokémon del jugador suma las veces que usa cada movimiento ("move:<id>"), los PS que pierde por
## retroceso ("recoil") y los rivales de su especie con su mismo objeto que debilita
## ("crest:<objeto>") a PartyPokemon.evo_counters (Evolutions.count). Devuelve lo que solo vale para
## este combate, {índice en la partida: {"crits": golpes críticos que da, "damage": PS que pierde}},
## para Evolutions.after_battle_target. Se llama una vez, al terminar.
func record_battle_counters() -> Dictionary:
	var b := get_battle()
	var out := {}
	if b == null or b.log == null:
		return out
	var hp := {}           # "p1a: Nombre" -> PS (exactos los del jugador)
	var last_p1 := ""      # el último Pokémon del jugador que usó un movimiento
	var skip := false
	var lines: Array = Array(b.log)
	for li in lines.size():
		var line := String(lines[li])
		if skip:
			skip = false
			continue
		if line.begins_with("|split|"):
			skip = false
			# Tras «split» van la línea secreta (PS exactos) y la pública: se usa la primera.
			if li + 2 < lines.size():
				var secret := String(lines[li + 1])
				_count_line(secret, hp, out, b)
				if secret.begins_with("|move|p1"):
					last_p1 = secret.split("|")[2]
				skip = true
			continue
		var parts := line.split("|")
		if parts.size() < 3:
			continue
		if parts[1] == "move" and parts[2].begins_with("p1"):
			last_p1 = parts[2]
			var idx := party_index_for_name(_name_in(parts[2]))
			if idx >= 0 and parts.size() > 3:
				Evolutions.count(party[idx], "move:" + BattleUtils.to_id(parts[3]))
		elif parts[1] == "move":
			last_p1 = ""
		elif parts[1] == "-crit" and parts[2].begins_with("p2") and not last_p1.is_empty():
			var idx := party_index_for_name(_name_in(last_p1))
			if idx >= 0:
				out[idx] = out.get(idx, {"crits": 0, "damage": 0})
				out[idx]["crits"] += 1
		elif parts[1] == "faint" and parts[2].begins_with("p2") and not last_p1.is_empty():
			var idx := party_index_for_name(_name_in(last_p1))
			var foe := _sim_by_ident(b.p2, parts[2])
			var me := sim_of(idx) if idx >= 0 else null
			if foe != null and me != null and BattleUtils.to_id(String(foe.species.name)) == BattleUtils.to_id(String(me.species.name)) \
					and String(foe.item) != "" and String(foe.item) == String(party[idx].item):
				Evolutions.count(party[idx], "crest:" + String(foe.item))
		else:
			_count_line(line, hp, out, b)
	return out


## PS de una línea de cambio, daño o curación; el daño al jugador va a "damage" (y a "recoil" si
## es retroceso).
func _count_line(line: String, hp: Dictionary, out: Dictionary, _b: PSBattle) -> void:
	var parts := line.split("|")
	if parts.size() < 4:
		return
	var who := parts[2]
	var pos := who.substr(0, 3) + ": " + _name_in(who)
	match parts[1]:
		"switch", "drag", "replace":
			if parts.size() > 4:
				hp[pos] = int(parts[4].split("/")[0])
		"-heal", "-sethp":
			hp[pos] = int(parts[3].split("/")[0])
		"-damage":
			var now := int(parts[3].split(" ")[0].split("/")[0])
			var before := int(hp.get(pos, now))
			hp[pos] = now
			if not who.begins_with("p1") or before <= now:
				return
			var idx := party_index_for_name(_name_in(who))
			if idx < 0:
				return
			out[idx] = out.get(idx, {"crits": 0, "damage": 0})
			out[idx]["damage"] += before - now
			if "[from] Recoil" in line or "[from] recoil" in line:
				Evolutions.count(party[idx], "recoil", before - now)


func _name_in(ident: String) -> String:
	var i := ident.find(": ")
	return ident.substr(i + 2) if i >= 0 else ident


func _sim_by_ident(side: PSSide, ident: String) -> PSPokemon:
	var nm := _name_in(ident)
	for s in side.pokemon:
		if s != null and String(s.name) == nm:
			return s
	return null


## Gasta el turno del jugador sin hacer nada (como al usar un objeto en los juegos).
func end_turn() -> void:
	choose_with_pass("pass")


## Manda la elección del jugador dejando que «pass» valga para un Pokémon que podría actuar (el
## que ha usado un objeto: su turno ya se gastó). En dobles va junto a lo de los otros, p. ej.
## «pass, move 1 2».
func choose_with_pass(choice: String) -> void:
	var side := get_side()
	side._dyn["choosePass"] = func() -> bool:
		JS.getp(side.choice, "actions").append({"choice": "pass"})
		return true
	runner.choose("p1", choice)
	side._dyn.erase("choosePass")


func _active() -> PSPokemon:
	var side := get_side()
	return side.active[0] if side != null and side.active.size() > 0 else null


## Lleva al combate lo que ha cambiado en `p`, con los mensajes que verá el jugador.
func _push(item: GameItem, p: PartyPokemon, s: PSPokemon, before_hp: int, before_status: String) -> void:
	var b := get_battle()
	var was_fainted := bool(s.fainted)
	if was_fainted and p.hp > 0:   # Revivir: vuelve al equipo
		s.fainted = false
		s.faintQueued = false
		s.hp = clampi(p.hp, 1, int(s.maxhp))
		s.status = ""
		s.side.pokemonLeft = int(s.side.pokemonLeft) + 1
		return
	if p.hp != before_hp:
		s.hp = clampi(p.hp, 0, int(s.maxhp))
		if s.isActive:
			b.add("-heal", s.toString(), "%d/%d%s" % [int(s.hp), int(s.maxhp), (" " + p.status) if not p.status.is_empty() else ""], "[from] item: " + item.name)
	if p.status != before_status and p.status.is_empty() and JS.truthy(s.status):
		if s.isActive:
			s.cureStatus()          # con su mensaje
		else:
			s.setStatus("")
	_pp_to_sim(p, s)


## PP de la partida al combate: el máximo, el del PartyPokemon (con sus Más PP), y los actuales,
## sin pasar de él.
func _pp_to_sim(p: PartyPokemon, s: PSPokemon) -> void:
	for slots in [s.baseMoveSlots, s.moveSlots]:
		for slot in slots:
			var k := p.moves.find(String(slot["id"]))
			if k >= 0 and k < p.move_pp.size():
				var mx := p.move_max_pp(k)
				if mx > 0:
					slot["maxpp"] = mx
				slot["pp"] = clampi(p.move_pp[k], 0, int(slot["maxpp"]))


## Estado al empezar el combate (sin mensaje). El sueño dura 1-3 turnos como en Showdown.
func _set_status(s: PSPokemon, status: String) -> void:
	s.status = status
	var st: Dictionary = get_battle().initEffectState({"id": status, "target": s})
	if status == "slp":
		st["startTime"] = 2
		st["time"] = 2
	elif status == "tox":
		st["stage"] = 0
	s.statusState = st
