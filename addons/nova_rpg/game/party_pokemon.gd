@tool
class_name PartyPokemon
extends Resource
## Un Pokémon del jugador (equipo o caja), con su estado entre combates: PS, problema de estado,
## PP de cada movimiento, objeto equipado, experiencia... Las stats salen del Dex de combate
## (BattleDex) con la misma fórmula que Showdown, así que en combate tiene los mismos PS.
##
## Crear uno: PartyPokemon.create("pikachu", 25) (movimientos por nivel, habilidad, naturaleza,
## género e IVs aleatorios, como PokeParty_CreatePkm con PKM_IVS_RANDOM). Para combatir: to_showdown_set() (formato de exportación de Showdown).

const MAX_LEVEL := 100
const MAX_EV_TOTAL := 510
const MAX_EV_STAT := 252
const STATS := ["hp", "atk", "def", "spa", "spd", "spe"]
## Los IVs van de 0 a 31: GFL_RandomMTRange(IV_RANGE) en PokeParty_CreatePkm (poke_tool.c).
const IV_RANGE := 32
const NATURES := ["Hardy", "Lonely", "Brave", "Adamant", "Naughty", "Bold", "Docile", "Relaxed",
	"Impish", "Lax", "Timid", "Hasty", "Serious", "Jolly", "Naive", "Modest", "Mild", "Quiet",
	"Bashful", "Rash", "Calm", "Gentle", "Sassy", "Careful", "Quirky"]

## Especie (id o nombre de Showdown: "pikachu", "Rotom-Wash").
@export var species: String = ""
## Mote ("" = nombre de la especie).
@export var nickname: String = ""
@export_range(1, 100) var level: int = 5
## Experiencia total (curva media-rápida: nivel³).
@export var experience: int = 0
@export_enum("M", "F", "N") var gender: String = "N"
@export var shiny: bool = false
@export var nature: String = "Hardy"
## Id de la habilidad (Showdown).
@export var ability: String = ""
## Índice de la habilidad: "0", "1" o "H" (para la Cápsula/Parche Habilidad).
@export var ability_slot: String = "0"
## Objeto equipado (id de GameItem).
@export var item: StringName
## Ids de los movimientos (hasta 4).
@export var moves: PackedStringArray = []
## PP actuales y Más PP usados de cada movimiento (mismo orden que `moves`).
@export var move_pp: PackedInt32Array = []
@export var pp_ups: PackedInt32Array = []
## IVs (0-31). Los que crea create() son aleatorios (salvajes, regalos...); los de los entrenadores,
## todos iguales según su dificultad (trainer_iv). El valor por defecto (31) solo queda en los
## creados con new() o en partidas guardadas sin IVs.
@export var ivs: Dictionary = {"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}
@export var evs: Dictionary = {"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0}
## PS actuales (-1 = llenos; se fija al crear).
@export var hp: int = -1
## Problema de estado de Showdown: "", "brn", "par", "slp", "frz", "psn", "tox".
@export var status: String = ""
## Pokérus como lo guarda B2W2 (PKM_PARAM_POKERUS, src/system/pokerus.c): un byte con la cepa en el
## nibble alto y los días que le quedan en el bajo. 0 = nunca lo ha tenido; cepa con días = lo tiene;
## cepa sin días = ya lo pasó (la carita de la ficha). Ver `dar_pokerus`, `pokerus_activo`, `pokerus_curado`.
@export_range(0, 255) var pokerus: int = 0
@export var happiness: int = 70
## Tipo Teracristal (Gen 9; "" = el primer tipo de la especie, como en Showdown).
@export var tera_type: String = ""
## Factor Gigamax (Gen 8): al dinamizarse usa su forma Gigamax si la tiene.
@export var gigantamax := false
## Poké Ball en la que vive (id de GameItem: &"pokeball", &"greatball"...). Se ve al sacarlo en
## combate: el gráfico de la Ball, su destello y el color del Pokémon al salir (BallBurst).
@export var poke_ball: StringName = &"pokeball"

@export_group("Origen")
## Entrenador original (nombre, ID 0-65535 y sexo) y su idioma («ES», «EN»...). Los pone
## PlayerData.marcar_origen al recibirlo si están vacíos.
@export var ot_name := ""
@export var ot_id := 0
@export_enum("M", "F") var ot_gender := "M"
@export var language := "ES"
## Dónde, a qué nivel y cuándo («AAAA-MM-DD») se obtuvo.
@export var met_location := ""
@export var met_level := 0
@export var met_date := ""
## Juego y región de origen (p. ej. «B2», «Teselia»).
@export var origin_game := ""
@export var origin_region := ""
## Si nació de un Huevo: dónde y cuándo se recibió el Huevo (vacío = no).
@export var egg_location := ""
@export var egg_date := ""
## Valor de personalidad (desempata la característica, como el PID; 0 = sin sortear).
@export var personality := 0

@export_group("Marcas y cintas")
## Marcas de la caja: bit 0 círculo, 1 triángulo, 2 cuadrado, 3 corazón, 4 estrella, 5 rombo.
@export var markings := 0
## Cintas y emblemas obtenidos (número de graphics/ui/resumen/cintas.json).
@export var ribbons: PackedInt32Array = []
## Título activo (el de una cinta o emblema; "" = ninguno).
@export var title := ""

@export_group("Especiales")
## Nivel Dinamax (Gen 8), 0-10.
@export_range(0, 10) var dynamax_level := 0
## Pokémon alfa (Leyendas: Arceus).
@export var alpha := false
## Condiciones de concurso (Gen 3-4, 6) y lustre.
@export var contest := {"cool": 0, "beauty": 0, "cute": 0, "smart": 0, "tough": 0, "sheen": 0}
## Contadores de los métodos de evolución que no son de B2W2 (Evolutions.count): "steps" (pasos
## en el equipo, LevelWalk), "move:<id>" (veces que ha usado el movimiento, LevelUseMoveCount),
## "recoil" (PS perdidos por retroceso, LevelRecoilDamage), "crest:<objeto>" (de su especie con ese
## objeto vencidos, LevelDefeatItsKindWithItem). Se guardan con la partida.
@export var evo_counters: Dictionary = {}


## Nuevo Pokémon con lo que tendría uno salvaje: los últimos 4 movimientos aprendidos por nivel,
## habilidad y naturaleza aleatorias.
static func create(species_id: String, lvl: int = 5, rng: RandomNumberGenerator = null) -> PartyPokemon:
	var sp := BattleDex.get_species(species_id)
	if sp == null:
		return null
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var p := PartyPokemon.new()
	p.species = sp.name
	p.level = clampi(lvl, 1, MAX_LEVEL)
	p.experience = GrowthRate.exp_for(GrowthRate.curve_of(sp.name), p.level)
	p.nature = NATURES[rng.randi() % NATURES.size()]
	var slots: Array = []
	for k in ["0", "1"]:
		if sp.abilities.has(k) and sp.abilities[k] != null:
			slots.append(k)
	p.ability_slot = slots[rng.randi() % slots.size()] if not slots.is_empty() else "0"
	p.ability = String(sp.abilities[p.ability_slot].id) if sp.abilities.has(p.ability_slot) else ""
	if not sp.gender.is_empty():
		p.gender = sp.gender
	else:
		var male: float = sp.gender_ratio.get("M", 0.5)
		p.gender = "M" if rng.randf() < male else "F"
	p.shiny = rng.randi() % 4096 == 0
	# IVs aleatorios, uno por estadística (PokeParty_CreatePkm con PKM_IVS_RANDOM, poke_tool.c): así
	# nacen los salvajes (FieldEncount_CreateWildPkm), los regalos y los intercambios de B2W2.
	p.ivs = random_ivs(rng)
	# Con el aleatorio global, no con `rng`: no cambia lo que salga después con la misma semilla.
	p.personality = randi()
	p.moves = level_up_moves(sp, p.level)
	p.reset_pp()
	p.hp = p.max_hp()
	return p


## Seis IVs al azar de 0 a 31 (PKM_IVS_RANDOM).
static func random_ivs(rng: RandomNumberGenerator = null) -> Dictionary:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var out := {}
	for s in STATS:
		out[s] = rng.randi() % IV_RANGE
	return out


## IV de los Pokémon de un entrenador según la dificultad de su ficha (0-255): el mismo en las seis
## estadísticas, `difficulty * 31 / 255` (tr_tool.c, PACK_IVS(iv, iv, iv, iv, iv, iv)).
static func trainer_iv(difficulty: int) -> int:
	return clampi(difficulty, 0, 255) * 31 / 255


## Pone el mismo IV en las seis estadísticas (Pokémon de entrenador) y recalcula los PS.
func set_all_ivs(iv: int) -> void:
	var full := hp >= max_hp() if hp >= 0 else true
	for s in STATS:
		ivs[s] = clampi(iv, 0, IV_RANGE - 1)
	if full:
		hp = max_hp()


## Movimientos aprendidos por nivel hasta `lvl` (los 4 últimos, como un Pokémon salvaje).
static func level_up_moves(sp: BattleSpecies, lvl: int) -> PackedStringArray:
	var learned: Array = []   # [nivel, id]
	var ls := sp.get_learnset()
	for gen in range(9, 0, -1):
		learned.clear()
		var prefix := "%dL" % gen
		for move_id in ls:
			for src in ls[move_id]:
				if String(src).begins_with(prefix):
					var at := int(String(src).substr(prefix.length()))
					if at <= lvl:
						learned.append([at, String(move_id)])
					break
		if not learned.is_empty():
			break
	learned.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	var out := PackedStringArray()
	for e in learned:
		if out.has(e[1]):
			out.remove_at(out.find(e[1]))
		out.append(e[1])
	while out.size() > 4:
		out.remove_at(0)
	if out.is_empty():
		out.append("tackle")
	return out


## Movimientos que aprende justo al llegar a `lvl` (la generación más reciente con datos).
func moves_learned_at(lvl: int) -> PackedStringArray:
	var out := PackedStringArray()
	var sp := get_species()
	if sp == null:
		return out
	var ls := sp.get_learnset()
	for gen in range(9, 0, -1):
		var any := false
		for move_id in ls:
			for src in ls[move_id]:
				var t := String(src)
				if t.begins_with("%dL" % gen):
					any = true
					if int(t.substr(("%dL" % gen).length())) == lvl and not out.has(move_id):
						out.append(move_id)
		if any:
			break
	return out


## Experiencia total para `lvl` con la curva media (n³). Para un Pokémon concreto usa exp_at(),
## que tiene en cuenta la curva de su especie (GrowthRate).
static func exp_for_level(lvl: int) -> int:
	return 0 if lvl <= 1 else lvl * lvl * lvl


## Curva de crecimiento de la especie ("medium", "slow"...).
func growth_curve() -> String:
	return GrowthRate.curve_of(species)


## Experiencia total para estar en `lvl` con la curva de su especie.
func exp_at(lvl: int) -> int:
	return GrowthRate.exp_for(growth_curve(), lvl)


## 0..1: lo que lleva del nivel actual hacia el siguiente (barra de experiencia).
func exp_progress() -> float:
	if level >= MAX_LEVEL:
		return 0.0
	var lo := exp_at(level)
	var hi := exp_at(level + 1)
	return clampf(float(experience - lo) / maxf(1.0, float(hi - lo)), 0.0, 1.0)


func get_species() -> BattleSpecies:
	return BattleDex.get_species(species)


func display_name() -> String:
	if not nickname.is_empty():
		return nickname
	var sp := get_species()
	return sp.name if sp else species


func stats() -> Dictionary:
	var sp := get_species()
	if sp == null:
		return {"hp": 1, "atk": 1, "def": 1, "spa": 1, "spd": 1, "spe": 1}
	return BattleStats.calculate_all(sp.base_stats, ivs, evs, level, BattleDex.get_nature(nature))


func max_hp() -> int:
	var sp := get_species()
	if sp != null and sp.base_stats.get("hp", 0) == 1:   # Shedinja
		return 1
	return int(stats()["hp"])


func is_fainted() -> bool:
	return hp <= 0


func is_egg() -> bool:
	return false


## PP máximos de un movimiento, con los Más PP usados.
func move_max_pp(index: int) -> int:
	var mv := BattleDex.get_move(moves[index]) if index < moves.size() else null
	if mv == null:
		return 0
	var base := mv.pp
	var ups := pp_ups[index] if index < pp_ups.size() else 0
	return base + base * ups / 5


## Deja los PP de cada movimiento entre 0 y su máximo (con sus Más PP). Arregla partidas en las que
## un Pokémon atrapado se guardó con los PP del simulador (que suponía 3 Más PP).
func clamp_pp() -> void:
	move_pp.resize(moves.size())
	pp_ups.resize(moves.size())
	for i in moves.size():
		pp_ups[i] = clampi(pp_ups[i], 0, 3)
		move_pp[i] = clampi(move_pp[i], 0, move_max_pp(i))


func reset_pp() -> void:
	move_pp.resize(moves.size())
	pp_ups.resize(moves.size())
	for i in moves.size():
		move_pp[i] = move_max_pp(i)


## Cura del todo (Centro Pokémon).
func heal_full() -> void:
	hp = max_hp()
	status = ""
	reset_pp()


## La cepa del Pokérus (1-15; 0 = nunca lo ha tenido).
func pokerus_cepa() -> int:
	return (pokerus >> 4) & 0xf


## Los días que le quedan de Pokérus (0 = no lo tiene ahora).
func pokerus_dias() -> int:
	return pokerus & 0xf


## Si tiene el Pokérus ahora (doesPokerusHaveDuration: quedan días). La ficha enseña «PKRS».
func pokerus_activo() -> bool:
	return pokerus & 0xf != 0


## Si ya pasó el Pokérus (doesPokeHavePokerus: cepa sin días). La ficha enseña la carita.
func pokerus_curado() -> bool:
	return pokerus & 0xf == 0 and pokerus & 0xf0 != 0


## Le da el Pokérus de la cepa `cepa` (1-15) con `dias` días (0-15). Con `dias` < 0, los de B2W2
## (pokerusHandler: la cepa módulo 4, más 1). Con `dias` = 0 queda como ya pasado (si la cepa es
## 0 queda la 1, como pokerusDecay). Cepa 0 lo quita del todo.
func dar_pokerus(cepa: int, dias := -1) -> void:
	cepa = clampi(cepa, 0, 15)
	if cepa == 0:
		pokerus = 0
		return
	if dias < 0:
		dias = (cepa & 3) + 1
	pokerus = (cepa << 4) | clampi(dias, 0, 15)


## Pasan `dias` días (pokerusDecay de B2W2): si le quedan menos o pasan más de 4, se le acaba (se queda
## la cepa: curado); si no, se le restan.
func pokerus_pasar_dias(dias: int) -> void:
	if pokerus & 0xf == 0:
		return
	if pokerus & 0xf < dias or dias > 4:
		pokerus &= 0xf0
	else:
		pokerus -= dias
	if pokerus == 0:
		pokerus = 0x10


func ev_total() -> int:
	var t := 0
	for s in STATS:
		t += int(evs.get(s, 0))
	return t


## Cambia el nivel (y la experiencia); ajusta los PS manteniendo el daño recibido.
func set_level(new_level: int) -> void:
	var old_max := max_hp()
	level = clampi(new_level, 1, MAX_LEVEL)
	experience = maxi(experience, exp_at(level))
	if hp > 0:
		hp = clampi(hp + max_hp() - old_max, 1, max_hp())


## Añade experiencia y sube los niveles que toque. Devuelve los niveles subidos.
func add_exp(amount: int) -> int:
	var before := level
	experience += amount
	var target := level
	experience = mini(experience, exp_at(MAX_LEVEL))
	while target < MAX_LEVEL and experience >= exp_at(target + 1):
		target += 1
	if target != level:
		set_level(target)
	return level - before


func knows_move(move_id: String) -> bool:
	return moves.has(BattleUtils.to_id(move_id))


func can_learn(move_id: String) -> bool:
	var sp := get_species()
	return sp != null and sp.can_learn(move_id)


## Aprende un movimiento; con 4, sustituye el de `replace_index`. Devuelve false si no cabe.
func learn_move(move_id: String, replace_index: int = -1) -> bool:
	move_id = BattleUtils.to_id(move_id)
	if moves.size() < 4:
		moves.append(move_id)
		move_pp.append(0)
		pp_ups.append(0)
		move_pp[moves.size() - 1] = move_max_pp(moves.size() - 1)
		return true
	if replace_index < 0 or replace_index >= moves.size():
		return false
	moves[replace_index] = move_id
	pp_ups[replace_index] = 0
	move_pp[replace_index] = move_max_pp(replace_index)
	return true


## Texto de exportación de Showdown (lo usa PSBattleRunner como equipo).
func to_showdown_set() -> String:
	var sp := get_species()
	var lines := PackedStringArray()
	var head := sp.name if sp else species
	if not nickname.is_empty() and nickname != head:
		head = "%s (%s)" % [nickname, head]
	if gender == "M" or gender == "F":
		head += " (%s)" % gender
	var it := GameItem.get_item(item)
	# El objeto del combate: el BattleItem del GameItem o, si no hay GameItem (p. ej. cristales Z,
	# que no están en la mochila base), el del Dex de combate con ese id.
	var bi: Resource = null
	if it != null and it.battle_item != &"":
		bi = BattleDex.get_item(it.battle_item)
	elif it == null and item != &"":
		bi = BattleDex.get_item(String(item))
	if bi != null:
		head += " @ " + bi.name
	lines.append(head)
	var ab := BattleDex.get_ability(ability) if not ability.is_empty() else null
	if ab != null:
		lines.append("Ability: " + ab.name)
	lines.append("Level: %d" % level)
	if shiny:
		lines.append("Shiny: Yes")
	lines.append("Happiness: %d" % happiness)
	if not tera_type.is_empty():
		lines.append("Tera Type: " + tera_type)
	# Factor Gigamax: solo si la especie tiene forma Gigamax (Showdown lo deja al validador de equipos,
	# que la partida no usa; sin esto, «-start|Dynamax|Gmax» saldría para cualquiera).
	if gigantamax and sp != null and not sp.can_gigantamax.is_empty():
		lines.append("Gigantamax: Yes")
	var ev_parts := PackedStringArray()
	var iv_parts := PackedStringArray()
	var names := {"hp": "HP", "atk": "Atk", "def": "Def", "spa": "SpA", "spd": "SpD", "spe": "Spe"}
	for s in STATS:
		if int(evs.get(s, 0)) > 0:
			ev_parts.append("%d %s" % [int(evs[s]), names[s]])
		if int(ivs.get(s, 31)) != 31:
			iv_parts.append("%d %s" % [int(ivs[s]), names[s]])
	if not ev_parts.is_empty():
		lines.append("EVs: " + " / ".join(ev_parts))
	if not iv_parts.is_empty():
		lines.append("IVs: " + " / ".join(iv_parts))
	lines.append(nature + " Nature")
	for m in moves:
		var mv := BattleDex.get_move(m)
		lines.append("- " + (mv.name if mv else m))
	return "\n".join(lines)


func to_dict() -> Dictionary:
	return {"species": species, "nickname": nickname, "level": level, "experience": experience, "gender": gender,
		"shiny": shiny, "nature": nature, "ability": ability, "ability_slot": ability_slot,
		"item": String(item), "moves": Array(moves), "move_pp": Array(move_pp), "pp_ups": Array(pp_ups),
		"ivs": ivs, "evs": evs, "hp": hp, "status": status, "pokerus": pokerus, "happiness": happiness,
		"tera_type": tera_type, "gigantamax": gigantamax, "poke_ball": String(poke_ball),
		"ot_name": ot_name, "ot_id": ot_id, "ot_gender": ot_gender, "language": language,
		"met_location": met_location, "met_level": met_level, "met_date": met_date,
		"origin_game": origin_game, "origin_region": origin_region, "egg_location": egg_location,
		"egg_date": egg_date, "personality": personality, "markings": markings,
		"ribbons": Array(ribbons), "title": title, "dynamax_level": dynamax_level, "alpha": alpha,
		"contest": contest, "evo_counters": evo_counters}


static func from_dict(d: Dictionary) -> PartyPokemon:
	var p := PartyPokemon.new()
	for k in d:
		match k:
			"item", "poke_ball": p.set(k, StringName(d[k]))
			"moves": p.moves = PackedStringArray(d[k])
			"move_pp": p.move_pp = PackedInt32Array(d[k])
			"pp_ups": p.pp_ups = PackedInt32Array(d[k])
			"level", "experience", "hp", "happiness", "ot_id", "met_level", "personality", "markings", "dynamax_level", "pokerus": p.set(k, int(d[k]))
			"ribbons": p.ribbons = PackedInt32Array(d[k])
			_: p.set(k, d[k])
	p.clamp_pp()
	return p
