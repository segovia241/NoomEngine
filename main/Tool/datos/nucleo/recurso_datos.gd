class_name RecursoDatos
extends RefCounted
## Un recurso de datos del juego (un .tres con script: TrainerData, GameItem, EncounterTable…) leído
## y escrito como texto con TscnDocumento (main/Tool/editor_mapas/nucleo/tscn/). Lo que no se toca
## queda igual byte a byte. Nova no carga el recurso con ResourceLoader: las rutas res:// del
## proyecto (músicas, iconos) no existen en Nova.
##
## `defectos` = los valores por defecto del script: poner el valor por defecto quita la línea, como
## hace Godot al guardar.
##   var r := RecursoDatos.leer(ruta_abs, {"price": 0})
##   r.poner("price", 300)
##   r.guardar()

var doc: TscnDocumento
var ruta_abs: String = ""
var error: String = ""
var defectos: Dictionary = {}


## Lee un .tres (nunca null; si falla, `error` relleno y `doc` vacío).
static func leer(ruta: String, valores_defecto: Dictionary = {}) -> RecursoDatos:
	var r := RecursoDatos.new()
	r.ruta_abs = ruta
	r.defectos = valores_defecto
	r.doc = TscnDocumento.leer(ruta)
	r.error = r.doc.error
	if r.error.is_empty() and r.seccion() == null:
		r.error = "%s no es un recurso (.tres sin [resource])" % ruta.get_file()
	return r


## Uno nuevo en memoria (se escribe con guardar()). `script_res`: ruta res:// del script;
## `clase`: su class_name (script_class del .tres).
static func nuevo(ruta: String, script_res: String, clase: String, valores_defecto: Dictionary = {}) -> RecursoDatos:
	var texto := "[gd_resource type=\"Resource\" script_class=\"%s\" load_steps=2 format=3]\n\n" % clase
	texto += "[ext_resource type=\"Script\" path=\"%s\" id=\"1\"]\n\n" % script_res
	texto += "[resource]\nscript = ExtResource(\"1\")\n"
	var r := RecursoDatos.new()
	r.ruta_abs = ruta
	r.defectos = valores_defecto
	r.doc = TscnDocumento.desde_texto(texto)
	r.error = r.doc.error
	return r


## La sección [resource] (o null).
func seccion() -> TscnSeccion:
	for s in doc.secciones:
		if s.cabecera == "resource":
			return s
	return null


func tiene(prop: String) -> bool:
	var s := seccion()
	return s != null and s.tiene(prop)


## El valor de una propiedad; si no está, el de `defectos` (o `defecto`).
func valor(prop: String, defecto: Variant = null) -> Variant:
	var s := seccion()
	var d: Variant = defectos.get(prop, defecto)
	if s == null or not s.tiene(prop):
		return d
	return s.valor(prop, d)


func texto(prop: String) -> String:
	var v: Variant = valor(prop, "")
	return "" if v == null else str(v)


func entero(prop: String) -> int:
	var v: Variant = valor(prop, 0)
	return int(v) if (v is int or v is float or v is bool) else 0


## Pone un valor; si es el de `defectos`, quita la línea.
func poner(prop: String, v: Variant) -> void:
	var s := seccion()
	if s == null:
		return
	if defectos.has(prop) and TscnValor.iguales(defectos[prop], v):
		if s.tiene(prop):
			s.quitar(prop)
		return
	s.poner(prop, v)


## Ruta res:// del ExtResource de una propiedad ("" si no hay o es un SubResource).
func recurso(prop: String) -> String:
	var s := seccion()
	if s == null or not s.tiene(prop):
		return ""
	var v: Variant = s.valor(prop)
	if v is TscnRef and (v as TscnRef).clase == &"ExtResource":
		var e := doc.ext((v as TscnRef).id)
		return e.atributo("path") if e != null else ""
	return ""


## Pone un ExtResource ("" = quitarlo). Los ext_resource que ya nadie usa se quitan.
func poner_recurso(prop: String, ruta_res: String, tipo: String = "Resource") -> void:
	var s := seccion()
	if s == null or recurso(prop) == ruta_res:
		return
	if ruta_res.is_empty():
		s.quitar(prop)
	else:
		s.poner(prop, TscnRef.ext(doc.anadir_ext(tipo, ruta_res)))
	doc.limpiar_huerfanos()


func modificado() -> bool:
	return doc.modificado() or not FileAccess.file_exists(ruta_abs)


func guardar() -> Error:
	if not DirAccess.dir_exists_absolute(ruta_abs.get_base_dir()):
		DirAccess.make_dir_recursive_absolute(ruta_abs.get_base_dir())
	var err := doc.guardar(ruta_abs)
	error = doc.error
	return err
