class_name SummaryData
extends RefCounted
## Los datos que la ficha enseña y que no están tal cual en PartyPokemon: naturaleza en español y sus
## efectos, característica, valoración del Juez de los IV, descripciones de movimientos y habilidades
## (las de B2W2, data/resumen/textos_bw2.json de tools/rpg/build_bw2_resumen.py), objetivos...

const STATS := ["hp", "atk", "def", "spa", "spd", "spe"]
const NOMBRES_STATS := {"hp": "PS", "atk": "Ataque", "def": "Defensa", "spa": "At. Esp.", "spd": "Def. Esp.",
	"spe": "Velocidad"}
const TEXTOS := "res://data/resumen/textos_bw2.json"

const NATURALEZAS := {"Hardy": "Fuerte", "Lonely": "Huraña", "Brave": "Audaz", "Adamant": "Firme",
	"Naughty": "Pícara", "Bold": "Osada", "Docile": "Dócil", "Relaxed": "Plácida", "Impish": "Agitada",
	"Lax": "Floja", "Timid": "Miedosa", "Hasty": "Activa", "Serious": "Seria", "Jolly": "Alegre",
	"Naive": "Ingenua", "Modest": "Modesta", "Mild": "Afable", "Quiet": "Mansa", "Bashful": "Tímida",
	"Rash": "Alocada", "Calm": "Serena", "Gentle": "Amable", "Sassy": "Grosera", "Careful": "Cauta",
	"Quirky": "Rara"}

## Características (la del IV más alto; 5 frases por estadística según su valor % 5).
const CARACTERISTICAS := {
	"hp": ["Le encanta comer.", "A menudo se duerme.", "Duerme mucho.", "Suele desordenar cosas.", "Le gusta relajarse."],
	"atk": ["Orgulloso de su fuerza.", "Le gusta revolverse.", "A veces se enfada.", "Le gusta luchar.", "Tiene mal genio."],
	"def": ["Cuerpo resistente.", "Aguanta bien los golpes.", "Muy persistente.", "Muy resistente.", "Muy perseverante."],
	"spe": ["Le gusta correr.", "Alerta a los sonidos.", "Impetuoso y bobo.", "Le gusta hacer el tonto.", "Huye rápido."],
	"spa": ["Muy curioso.", "Le gusta hacer travesuras.", "Muy astuto.", "Suele estar en Babia.", "Muy melindroso."],
	"spd": ["De voluntad firme.", "Algo orgulloso.", "Muy insolente.", "Odia perder.", "Algo cabezota."],
}
## Orden en que se miran las estadísticas para la característica (empezando por personalidad % 6).
const ORDEN_CARACTERISTICA := ["hp", "atk", "def", "spe", "spa", "spd"]

## Valoración del Juez (Gen 7+): 0, 1-15, 16-25, 26-29, 30, 31.
const JUEZ := ["Fatal", "Normal", "Bien", "Muy bien", "Fantástico", "Inmejorable"]

const OBJETIVOS := {"normal": "Un objetivo", "self": "El usuario", "adjacentAlly": "Un aliado",
	"adjacentAllyOrSelf": "Usuario o aliado", "adjacentFoe": "Un rival", "allAdjacent": "Todos los de al lado",
	"allAdjacentFoes": "Rivales de al lado", "allies": "El equipo", "allySide": "Su lado", "allyTeam": "Su equipo",
	"any": "Cualquiera", "foeSide": "Lado rival", "randomNormal": "Rival al azar", "scripted": "Variable",
	"all": "Todo el campo"}
const CATEGORIAS := {"Physical": "FÍSICO", "Special": "ESPECIAL", "Status": "ESTADO"}
const CONCURSOS := {"Cool": "Carisma", "Beauty": "Belleza", "Cute": "Dulzura", "Clever": "Ingenio",
	"Smart": "Ingenio", "Tough": "Dureza"}

static var _textos: Dictionary = {}


static func nombre_naturaleza(id: String) -> String:
	return String(NATURALEZAS.get(id, id))


## {"sube": "spe", "baja": "atk"} de la naturaleza ("" si es neutra).
static func efecto_naturaleza(id: String) -> Dictionary:
	var n := BattleDex.get_nature(id)
	if n == null or n.is_neutral():
		return {"sube": "", "baja": ""}
	return {"sube": n.plus, "baja": n.minus}


static func caracteristica(p: PartyPokemon) -> String:
	if p == null:
		return ""
	var inicio := posmod(p.personality, 6)
	var mejor := ""
	var valor := -1
	for k in 6:
		var s: String = ORDEN_CARACTERISTICA[(inicio + k) % 6]
		var iv := int(p.ivs.get(s, 0))
		if iv > valor:
			valor = iv
			mejor = s
	return CARACTERISTICAS[mejor][valor % 5]


static func juez(iv: int) -> String:
	if iv >= 31:
		return JUEZ[5]
	if iv == 30:
		return JUEZ[4]
	if iv >= 26:
		return JUEZ[3]
	if iv >= 16:
		return JUEZ[2]
	return JUEZ[1] if iv >= 1 else JUEZ[0]


static func _cargar_textos() -> Dictionary:
	if _textos.is_empty() and FileAccess.file_exists(TEXTOS):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(TEXTOS))
		_textos = d if d is Dictionary else {"movimientos": {}, "habilidades": {}}
	return _textos


static func descripcion_movimiento(id: String) -> String:
	return String(_cargar_textos().get("movimientos", {}).get(BattleUtils.to_id(id), ""))


static func descripcion_habilidad(id: String) -> String:
	return String(_cargar_textos().get("habilidades", {}).get(BattleUtils.to_id(id), ""))


static func nombre_habilidad(id: String) -> String:
	var a := BattleDex.get_ability(id)
	return a.name if a != null else id


static func objetivo(mv: BattleMove) -> String:
	return String(OBJETIVOS.get(mv.target, mv.target)) if mv != null else "-"


static func contacto(mv: BattleMove) -> bool:
	return mv != null and "contact" in mv.flags


## Los efectos añadidos de un movimiento, en una frase: cambios de estadísticas del usuario y del
## objetivo, problemas de estado y la probabilidad de los secundarios.
static func efectos(mv: BattleMove) -> String:
	if mv == null:
		return ""
	var partes: PackedStringArray = []
	for s in mv.self_boost:
		partes.append("%s del usuario %s %d" % [NOMBRES_STATS.get(s, s), "+" if mv.self_boost[s] > 0 else "", mv.self_boost[s]])
	var propios: Dictionary = {}
	if mv.self_effect != null:
		propios.merge(mv.self_effect.boosts)
		propios.merge(mv.self_effect.self_boosts)
	if not propios.is_empty():
		for s in propios:
			var b: int = propios[s]
			partes.append("Baja %s del usuario %d nivel%s" % [NOMBRES_STATS.get(s, s), absi(b), "es" if absi(b) > 1 else ""] if b < 0 else
				"Sube %s del usuario %d nivel%s" % [NOMBRES_STATS.get(s, s), b, "es" if b > 1 else ""])
	for s in mv.boosts:
		var b: int = mv.boosts[s]
		partes.append("%s %s del objetivo %d nivel%s" % ["Sube" if b > 0 else "Baja", NOMBRES_STATS.get(s, s), absi(b), "es" if absi(b) > 1 else ""])
	if not mv.status.is_empty():
		partes.append("Causa %s" % mv.status.to_upper())
	for sec in mv.secondaries:
		if sec == null:
			continue
		var que := sec.status.to_upper() if not sec.status.is_empty() else (sec.volatile_status if not sec.volatile_status.is_empty() else "efecto")
		partes.append("%d %% de %s" % [sec.chance, que])
	if not mv.drain.is_empty():
		partes.append("Absorbe vida")
	if not mv.recoil.is_empty():
		partes.append("Daño de retroceso")
	return ". ".join(partes) + ("." if not partes.is_empty() else "")


## Fecha «AAAA-MM-DD» como «DD/MM/AAAA».
static func fecha(iso: String) -> String:
	var p := iso.split("-")
	return "%s/%s/%s" % [p[2], p[1], p[0]] if p.size() == 3 else iso
