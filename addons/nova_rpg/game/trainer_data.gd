@tool
class_name TrainerData
extends Resource
## Un entrenador del juego (como gTrainers de pokeemerald): su nombre, su equipo y su premio.
## Va en res://data/trainers/<id>.tres; en los scripts .pks se nombra TRAINER_<ID>
## (data/trainers/joven_teo.tres = TRAINER_JOVEN_TEO):
##   trainerbattle_single(TRAINER_JOVEN_TEO, "¡Luchemos!", "¡Vaya! ¡Qué fuerte eres!")
## Se crea en el FileSystem: clic derecho > Create New > Resource > TrainerData.

## Clase del entrenador («Joven», «Dominguera»...). Va delante del nombre: «Joven Teo».
@export var trainer_class := ""
@export var trainer_name := ""
## Equipo en el formato de exportación de Showdown (el mismo que wild_team de la escena de combate).
@export_multiline var team := ""
## Dinero base (TRAINER_PARAM_MONEY de B2W2). El premio es, como BtlCalc_GetTrainerPrizeMoney,
## nivel de su último Pokémon × base × 4. 0 = el de su clase (`class_id`).
@export var base_money := 0
## Premio fijo, en vez de calcularlo con `base_money`. 0 = calcularlo.
@export var prize_money := 0
## Lo que dice al verte, antes del combate (si el script no pone otro texto de inicio).
@export_multiline var intro_text := ""
## Lo que dice al perder (si el script no pone otro texto de derrota).
@export_multiline var lose_text := ""
## Lo que dice si le hablas cuando ya está vencido (con `trainerbattle_single(TRAINER_X)` sin textos).
@export_multiline var after_text := ""
## Formato del simulador ("" = el de la escena de combate; p. ej. "gen9randomdoublesbattle").
@export var battle_format := ""
## Combate doble (como los entrenadores de B2W2 con fight_type doble). Si `battle_format` está vacío,
## usa DOUBLE_FORMAT.
@export var double_battle := false
## IA del entrenador (TRAINER_PARAM_AI_FLAGS de B2W2: include/constants/tr_ai.h). Se guarda para la
## IA de combate; hoy el rival elige con la IA del simulador.
@export_flags("Básica", "Evaluar ataque", "Experta", "Preparar el primer turno", "Apuntar a PS",
	"Movimientos de fusión", "Relevo", "Estrategia en pareja", "Mirar PS", "Clima", "Acoso")
var ai_flags := 0
## Dificultad (0-255, el «pow» de los Pokémon de tr_tool.c): IV = dificultad × 31 / 255 en todas
## las estadísticas de los Pokémon que no pongan sus IVs. -1 = no tocar (IV 31, el de Showdown).
@export_range(-1, 255) var difficulty := -1
## Clase de B2W2 («youngster», «leader_cheren», «pkmn_trainer_rival»…: las de
## res://data/trainer_classes.json, que hace tools/battle/build_trainer_sprites.py desde tr_tool.c).
## Pone sola lo que se deje vacío aquí: el sprite y la música de «te ha visto», de combate y de
## victoria de la clase (si el juego tiene esa música; si no, la de siempre).
@export var class_id := ""
## Sprite de combate (B2W2): la carpeta res://graphics/battle/trainers/front/<sprite>/ que hace
## tools/battle/build_trainer_sprites.py (los 219 de B2W2 salen con tools/extract/extract_bw2.py;
## «youngster», «lass», «hiker»…). Vacío = el de su clase, o ninguno.
@export var sprite := ""
## Música de «te ha visto» (SEQ_BGM_EYE_* de B2W2, PlayTrainerEncounterMusic de pokeemerald): suena
## desde su texto de antes del combate hasta que empieza. Vacía = la de su clase, o la del mapa.
@export var encounter_music: RpgMusicTrack
## Música del combate. Vacía = la de su clase (líderes, Alto Mando, rival…), o la de entrenador.
@export var battle_music: RpgMusicTrack
## Música al vencerle. Vacía = la de su clase (SEQ_BGM_WIN2 a WIN6), o la de victoria de entrenador.
@export var victory_music: RpgMusicTrack

## Formato de los combates dobles sin `battle_format`.
const DOUBLE_FORMAT := "gen9randomdoublesbattle"
## Nombres de los bits de `ai_flags` (AI_FLAG_* de B2W2, en orden).
const AI_FLAGS: PackedStringArray = ["Básica", "Evaluar ataque", "Experta", "Preparar el primer turno",
	"Apuntar a PS", "Movimientos de fusión", "Relevo", "Estrategia en pareja", "Mirar PS", "Clima", "Acoso"]

const CLASSES_PATH := "res://data/trainer_classes.json"
## Donde se buscan las músicas de las clases: primero el .tres, luego el .ogg del extractor
## (extraido/bw2/musica/entrenadores/, con su musica.json para el bucle).
const MUSIC_TRES := "res://data/music/trainer_%s.tres"
const MUSIC_DIR := "res://audio/bgm/trainer"

static var _classes: Dictionary = {}
static var _loops: Dictionary = {}


func display_name() -> String:
	if trainer_class.is_empty():
		return trainer_name
	return "%s %s" % [trainer_class, trainer_name]


## Formato del combate: el suyo, o el doble si `double_battle` ("" = el de la escena de combate).
func effective_format() -> String:
	if not battle_format.is_empty():
		return battle_format
	return DOUBLE_FORMAT if double_battle else ""


## El equipo para el combate: `team` con los IVs de su dificultad en los Pokémon que no los ponen.
func battle_team() -> String:
	return TrainerData.apply_difficulty(team, difficulty)


## Pone «IVs: n / n / n / n / n / n» (n = PartyPokemon.trainer_iv) en cada set sin línea de IVs.
static func apply_difficulty(showdown_team: String, diff: int) -> String:
	if diff < 0:
		return showdown_team
	var iv := PartyPokemon.trainer_iv(diff)
	var out := PackedStringArray()
	for set_text in showdown_team.strip_edges().split("\n\n", false):
		var lines := Array(set_text.strip_edges().split("\n"))
		if not lines.any(func(l: String) -> bool: return l.strip_edges().begins_with("IVs:")):
			var at := lines.size()
			for i in lines.size():
				if String(lines[i]).strip_edges().begins_with("- "):
					at = i
					break
			lines.insert(at, "IVs: %d HP / %d Atk / %d Def / %d SpA / %d SpD / %d Spe" % [iv, iv, iv, iv, iv, iv])
		out.append("\n".join(PackedStringArray(lines)))
	return "\n\n".join(out)


## Lo que da al perderlo (sin la Moneda Amuleto, que la aplica el combate).
func prize() -> int:
	if prize_money > 0:
		return prize_money
	var base := base_money if base_money > 0 else int(class_info().get("money", 0))
	return TrainerData.last_level(team) * base * 4


## Nivel del último Pokémon de un equipo de Showdown (sin «Level:», 100, como Showdown).
static func last_level(showdown_team: String) -> int:
	var sets := showdown_team.strip_edges().split("\n\n", false)
	if sets.is_empty():
		return 0
	for line in sets[sets.size() - 1].split("\n"):
		var l := line.strip_edges()
		if l.begins_with("Level:"):
			return int(l.trim_prefix("Level:").strip_edges())
	return 100


## Lo que dice trainer_classes.json de su clase ({} si no tiene o no está).
func class_info() -> Dictionary:
	return TrainerData.class_by_id(class_id)


func battle_sprite() -> String:
	return sprite if not sprite.is_empty() else String(class_info().get("front", ""))


func encounter_track() -> RpgMusicTrack:
	return encounter_music if encounter_music != null else TrainerData.music_track(String(class_info().get("eye_music", "")))


## null = la de combate de entrenador de siempre.
func battle_track() -> RpgMusicTrack:
	if battle_music != null:
		return battle_music
	var t := String(class_info().get("battle_music", ""))
	return null if t == "vs_trainer" else TrainerData.music_track(t)


## null = la de victoria de entrenador de siempre.
func victory_track() -> RpgMusicTrack:
	if victory_music != null:
		return victory_music
	var t := String(class_info().get("win_music", ""))
	return null if t == "win2" else TrainerData.music_track(t)


static func class_by_id(id: String) -> Dictionary:
	if id.is_empty():
		return {}
	if _classes.is_empty() and FileAccess.file_exists(CLASSES_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CLASSES_PATH))
		if parsed is Dictionary:
			_classes = parsed
	return _classes.get(id, {})


## Una música de B2W2 por su nombre («eye_01», «vs_gymleader», «win3»): data/music/trainer_<n>.tres
## o, si no, audio/bgm/trainer/<n>.ogg con el bucle de su musica.json. null si el juego no la tiene.
static func music_track(track: String) -> RpgMusicTrack:
	if track.is_empty():
		return null
	var tres := MUSIC_TRES % track
	if ResourceLoader.exists(tres):
		return load(tres) as RpgMusicTrack
	var ogg := "%s/%s.ogg" % [MUSIC_DIR, track]
	if not ResourceLoader.exists(ogg):
		return null
	if _loops.is_empty() and FileAccess.file_exists(MUSIC_DIR + "/musica.json"):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MUSIC_DIR + "/musica.json"))
		if parsed is Dictionary:
			_loops = parsed
	var t := RpgMusicTrack.new()
	t.stream = load(ogg)
	t.loop_offset = float((_loops.get(track, {}) as Dictionary).get("loop_offset", 0.0))
	t.title = track
	return t
