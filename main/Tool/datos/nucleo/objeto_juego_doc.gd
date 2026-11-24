class_name ObjetoJuegoDoc
extends RefCounted
## Un objeto del proyecto (res://data/items/<id>.tres, un GameItem) para el formulario de Nova:
## nombre, plural, bolsillo, precio, descripción, icono, usos y efecto. Se lee y escribe como texto
## (RecursoDatos): lo que el formulario no toca queda igual.

const SCRIPT := "res://addons/nova_rpg/game/game_item.gd"
## Los valores por defecto de GameItem (la prueba los compara con GameItem.new()). `static var`:
## una constante no admite PackedStringArray().
static var DEFECTOS := {
	"id": &"", "name": "", "name_plural": "", "pocket": 1, "price": 0, "sell_price": -1,
	"description": "", "field_use": 0, "battle_use": 0, "consumable": true, "move": &"",
	"flags": PackedStringArray(), "effect": &"", "effect_params": {}, "battle_item": &"",
}
const BOLSILLOS: PackedStringArray = ["Objetos", "Medicinas", "Poké Balls", "MT y MO", "Bayas",
	"Cartas", "Objetos de combate", "Objetos clave"]
const USOS_CAMPO: PackedStringArray = ["Ninguno", "En un Pokémon", "Directo", "MT", "MO", "DT"]
const USOS_COMBATE: PackedStringArray = ["Ninguno", "En un Pokémon", "En un movimiento", "En un combatiente", "En el rival", "Directo"]

var id: String = ""
var recurso: RecursoDatos
var proyecto: ProyectoDatos
var error: String:
	get:
		return recurso.error if recurso != null else ""


static func ruta_res_de(id_objeto: String) -> String:
	return ProyectoDatos.DIR_OBJETOS.path_join(id_objeto + ".tres")


static func abrir(p: ProyectoDatos, id_objeto: String) -> ObjetoJuegoDoc:
	var o := ObjetoJuegoDoc.new()
	o.id = id_objeto
	o.proyecto = p
	o.recurso = RecursoDatos.leer(p.a_abs(ruta_res_de(id_objeto)), DEFECTOS)
	return o


static func crear(p: ProyectoDatos, id_objeto: String) -> ObjetoJuegoDoc:
	var o := ObjetoJuegoDoc.new()
	o.id = ProyectoDatos.id_valido(id_objeto).replace("_", "")
	o.proyecto = p
	o.recurso = RecursoDatos.nuevo(p.a_abs(ruta_res_de(o.id)), SCRIPT, "GameItem", DEFECTOS)
	if o.id.is_empty():
		o.recurso.error = "El id del objeto está vacío"
	elif FileAccess.file_exists(o.recurso.ruta_abs):
		o.recurso.error = "Ya existe el objeto %s" % o.id
	else:
		o.recurso.poner("id", StringName(o.id))
		o.recurso.poner("name", id_objeto.strip_edges())
	return o


func valor(prop: String) -> Variant:
	return recurso.valor(prop)


func poner(prop: String, v: Variant) -> void:
	if prop in ["id", "effect", "move", "battle_item"]:
		v = StringName(str(v))
	recurso.poner(prop, v)


## Icono propio (ruta res://) o "" = graphics/items/<id>.png.
func icono() -> String:
	return recurso.recurso("icon")


func poner_icono(ruta_res: String) -> void:
	recurso.poner_recurso("icon", ruta_res, "Texture2D")


func textura() -> Texture2D:
	return proyecto.icono_objeto(id, icono())


## Parámetros del efecto como texto JSON ({"amount": 20}).
func parametros_texto() -> String:
	var v: Variant = recurso.valor("effect_params")
	return JSON.stringify(v) if v is Dictionary and not (v as Dictionary).is_empty() else ""


## Pone los parámetros desde JSON. "" si bien; si no, el error.
func poner_parametros_texto(t: String) -> String:
	if t.strip_edges().is_empty():
		recurso.poner("effect_params", {})
		return ""
	var j := JSON.new()
	if j.parse(t) != OK or not j.data is Dictionary:
		return "JSON no válido: %s" % j.get_error_message() if j.get_error_message() != "" else "Debe ser un diccionario {…}"
	recurso.poner("effect_params", ObjetoJuegoDoc._enteros(j.data))
	return ""


## Los números de JSON llegan como float: los que son enteros, a int (como los escribe Godot).
static func _enteros(v: Variant) -> Variant:
	if v is float and is_equal_approx(v, roundf(v)):
		return int(v)
	if v is Dictionary:
		var d := {}
		for k: Variant in v:
			d[k] = _enteros(v[k])
		return d
	if v is Array:
		return (v as Array).map(func(x: Variant) -> Variant: return _enteros(x))
	return v


func modificado() -> bool:
	return recurso.modificado()


func guardar() -> Error:
	return recurso.guardar()


## Efectos para el desplegable: los de ItemEffects y los que usan los objetos del proyecto.
static func efectos_conocidos(p: ProyectoDatos) -> PackedStringArray:
	var l := PackedStringArray()
	for e in ItemEffects.ON_POKEMON:
		if not l.has(String(e)):
			l.append(String(e))
	var re := RegEx.create_from_string("(?m)^effect = &\"([^\"]+)\"")
	for f in DirAccess.get_files_at(p.a_abs(ProyectoDatos.DIR_OBJETOS)):
		if f.get_extension() != "tres":
			continue
		var m := re.search(FileAccess.get_file_as_string(p.a_abs(ProyectoDatos.DIR_OBJETOS).path_join(f)))
		if m != null and not l.has(m.get_string(1)):
			l.append(m.get_string(1))
	l.sort()
	return l


## id -> {"name", "price"} de todos los objetos, leyendo solo esas líneas (para listas rápidas).
static func resumen(p: ProyectoDatos) -> Dictionary:
	var out := {}
	var re_n := RegEx.create_from_string("(?m)^name = \"((?:[^\"\\\\]|\\\\.)*)\"")
	var re_p := RegEx.create_from_string("(?m)^price = (\\d+)")
	var dir := p.a_abs(ProyectoDatos.DIR_OBJETOS)
	for f in DirAccess.get_files_at(dir):
		if f.get_extension() != "tres":
			continue
		var t := FileAccess.get_file_as_string(dir.path_join(f))
		var n := re_n.search(t)
		var pr := re_p.search(t)
		out[f.get_basename()] = {"name": n.get_string(1).c_unescape() if n != null else f.get_basename(),
			"price": int(pr.get_string(1)) if pr != null else 0}
	return out
