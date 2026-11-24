class_name EntrenadorDoc
extends RefCounted
## Un entrenador del proyecto (res://data/trainers/<id>.tres, un TrainerData) para el formulario de
## Nova. Se lee y escribe como texto (RecursoDatos): lo que el formulario no toca queda igual.
## En los scripts se nombra TRAINER_<ID> (joven_teo.tres = TRAINER_JOVEN_TEO).

const SCRIPT := "res://addons/nova_rpg/game/trainer_data.gd"
## Los valores por defecto de TrainerData (la prueba los compara con TrainerData.new()).
const DEFECTOS := {
	"trainer_class": "", "trainer_name": "", "team": "", "base_money": 0, "prize_money": 0,
	"intro_text": "", "lose_text": "", "after_text": "", "battle_format": "", "double_battle": false,
	"ai_flags": 0, "difficulty": -1, "class_id": "", "sprite": "",
}
## Propiedades de música (RpgMusicTrack; en el .tres, un ExtResource).
const MUSICAS := ["encounter_music", "battle_music", "victory_music"]

var id: String = ""
var recurso: RecursoDatos
var proyecto: ProyectoDatos
var error: String:
	get:
		return recurso.error if recurso != null else ""


static func ruta_res_de(id_entrenador: String) -> String:
	return ProyectoDatos.DIR_ENTRENADORES.path_join(id_entrenador + ".tres")


static func abrir(p: ProyectoDatos, id_entrenador: String) -> EntrenadorDoc:
	var e := EntrenadorDoc.new()
	e.id = id_entrenador
	e.proyecto = p
	e.recurso = RecursoDatos.leer(p.a_abs(ruta_res_de(id_entrenador)), DEFECTOS)
	return e


## Uno nuevo (aún sin guardar). error relleno si ya existe o el id no vale.
static func crear(p: ProyectoDatos, id_entrenador: String) -> EntrenadorDoc:
	var e := EntrenadorDoc.new()
	e.id = ProyectoDatos.id_valido(id_entrenador)
	e.proyecto = p
	e.recurso = RecursoDatos.nuevo(p.a_abs(ruta_res_de(e.id)), SCRIPT, "TrainerData", DEFECTOS)
	if e.id.is_empty():
		e.recurso.error = "El id del entrenador está vacío"
	elif FileAccess.file_exists(e.recurso.ruta_abs):
		e.recurso.error = "Ya existe el entrenador %s" % e.id
	return e


## La constante de los scripts: TRAINER_JOVEN_TEO.
func constante() -> String:
	return "TRAINER_" + id.to_upper()


func valor(prop: String) -> Variant:
	return recurso.valor(prop)


func poner(prop: String, v: Variant) -> void:
	recurso.poner(prop, v)


func equipo() -> Array[Dictionary]:
	return EquipoShowdown.leer(recurso.texto("team"))


func poner_equipo(lista: Array) -> void:
	recurso.poner("team", EquipoShowdown.escribir(lista))


## Ruta res:// de la música (encounter_music, battle_music, victory_music); "" = la de su clase.
func musica(prop: String) -> String:
	return recurso.recurso(prop)


func poner_musica(prop: String, ruta_res: String) -> void:
	recurso.poner_recurso(prop, ruta_res, "Resource")


## Lo que dará al perder (TrainerData.prize con la tabla de clases del proyecto).
func premio() -> int:
	if recurso.entero("prize_money") > 0:
		return recurso.entero("prize_money")
	var base := recurso.entero("base_money")
	if base <= 0:
		base = int((proyecto.clases_entrenador().get(recurso.texto("class_id"), {}) as Dictionary).get("money", 0))
	return TrainerData.last_level(recurso.texto("team")) * base * 4


## Sprite que se verá: el suyo o el de su clase.
func sprite_efectivo() -> String:
	var s := recurso.texto("sprite")
	if not s.is_empty():
		return s
	return String((proyecto.clases_entrenador().get(recurso.texto("class_id"), {}) as Dictionary).get("front", ""))


## Problemas que impiden usarlo en un combate ("" si ninguno).
func validar() -> String:
	var eq := equipo()
	if eq.is_empty():
		return "El equipo está vacío"
	if eq.size() > EquipoShowdown.MAX_POKEMON:
		return "Más de %d Pokémon" % EquipoShowdown.MAX_POKEMON
	for p in eq:
		if (p["movimientos"] as Array).is_empty():
			return "%s no tiene movimientos" % p["especie"]
	if recurso.texto("trainer_name").is_empty():
		return "Falta el nombre"
	return ""


func modificado() -> bool:
	return recurso.modificado()


func guardar() -> Error:
	return recurso.guardar()
