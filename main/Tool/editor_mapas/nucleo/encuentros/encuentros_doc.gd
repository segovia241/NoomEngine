class_name EncuentrosDoc
extends RefCounted
## Una EncounterTable (.tres) leída y escrita con TscnDocumento (gd_resource), para editar las
## tablas de encuentros sin el inspector de Godot. Contrato: main/Tool/editor_mapas/CONTRATOS.md, 8.4.
## La usa la pestaña Datos > Encuentros (docs/NOVA_DATOS.md).
##
## Huecos: {"species": id de Showdown ("" = vacío), "min": nivel, "max": nivel}. Como en B2W2, la
## hierba tiene 12 huecos y el agua y la pesca 5, con las probabilidades fijas de cada hueco
## (EncounterTable.ODDS_12 / ODDS_SURF / ODDS_FISHING).

signal cambiado(tipo: String)

const TIPOS: PackedStringArray = ["grass", "dark_grass", "shaking_grass", "surf", "rippling_surf", "fishing", "rippling_fishing"]   # = EncounterTable.TYPES
const SCRIPT := "res://addons/nova_rpg/encounters/encounter_table.gd"
## Nombre de cada tipo en la interfaz.
const NOMBRES := {"grass": "Hierba", "dark_grass": "Hierba oscura (dobles)", "shaking_grass": "Hierba que se mueve",
	"surf": "Surf", "rippling_surf": "Agua que burbujea", "fishing": "Pesca", "rippling_fishing": "Pesca en agua que burbujea"}
## Tasa al activar un tipo que no tenía (las de la Ruta 20 de B2W2 en la plantilla).
const TASA_INICIAL := {"grass": 1, "dark_grass": 3, "shaking_grass": 1, "surf": 10, "rippling_surf": 1,
	"fishing": 50, "rippling_fishing": 1}
## Las estaciones de RpgMap.season_encounter_tables (orden RpgSeason.Season).
const ESTACIONES: PackedStringArray = ["Primavera", "Verano", "Otoño", "Invierno"]

var ruta_res: String = ""
var error: String = ""
var title: String = ""
var source: String = ""
var recurso: RecursoDatos


static func abrir(ruta: String, proyecto: ProyectoMapas) -> EncuentrosDoc:
	var e := EncuentrosDoc.new()
	e.ruta_res = ruta
	e.recurso = RecursoDatos.leer(proyecto.a_abs(ruta), {"title": "", "source": ""})
	e.error = e.recurso.error
	e.title = e.recurso.texto("title")
	e.source = e.recurso.texto("source")
	return e


## Una tabla nueva (sin guardar). ERR_ALREADY_EXISTS (en `error`) si ya existe.
static func crear(ruta: String, proyecto: ProyectoMapas) -> EncuentrosDoc:
	var e := EncuentrosDoc.new()
	e.ruta_res = ruta
	e.recurso = RecursoDatos.nuevo(proyecto.a_abs(ruta), SCRIPT, "EncounterTable", {"title": "", "source": ""})
	if FileAccess.file_exists(proyecto.a_abs(ruta)):
		e.error = "Ya existe %s (%s)" % [ruta.get_file(), error_string(ERR_ALREADY_EXISTS)]
	return e


func huecos(tipo: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var v: Variant = recurso.valor(tipo, [])
	var lista: Array = (v as TscnArrayTipado).elementos if v is TscnArrayTipado else (v if v is Array else [])
	for h: Variant in lista:
		if h is Dictionary:
			out.append({"species": String(h.get("species", "")), "min": int(h.get("min", 1)), "max": int(h.get("max", h.get("min", 1)))})
	return out


func poner_hueco(tipo: String, i: int, hueco: Dictionary) -> void:
	var l := huecos(tipo)
	if i < 0 or i >= l.size():
		return
	var mn := clampi(int(hueco.get("min", 1)), 1, 100)
	l[i] = {"species": String(hueco.get("species", "")), "min": mn, "max": clampi(int(hueco.get("max", mn)), mn, 100)}
	_escribir(tipo, l)


## Le da `n_huecos` huecos (12 hierba, 5 agua y pesca), con su tasa si no tenía.
func activar(tipo: String, n_huecos: int) -> void:
	var l := huecos(tipo)
	while l.size() < n_huecos:
		l.append({"species": "", "min": 2, "max": 2} if l.is_empty() else (l[-1] as Dictionary).duplicate())
	l.resize(n_huecos)
	_escribir(tipo, l)
	if tasa(tipo) <= 0:
		poner_tasa(tipo, int(TASA_INICIAL.get(tipo, 1)))


## Sin encuentros de ese tipo (sin huecos y tasa 0).
func quitar(tipo: String) -> void:
	var s := recurso.seccion()
	if s != null and s.tiene(tipo):
		s.quitar(tipo)
	poner_tasa(tipo, 0)
	cambiado.emit(tipo)


func tasa(tipo: String) -> int:
	var r: Variant = recurso.valor("rates", {})
	return int((r as Dictionary).get(tipo, 0)) if r is Dictionary else 0


func poner_tasa(tipo: String, t: int) -> void:
	var r: Variant = recurso.valor("rates", {})
	var d: Dictionary = (r as Dictionary).duplicate() if r is Dictionary else {}
	if t <= 0:
		d.erase(tipo)
	else:
		d[tipo] = t
	# En el orden de TIPOS, para que el texto no baile.
	var ordenado := {}
	for k in TIPOS:
		if d.has(k):
			ordenado[k] = d[k]
	if ordenado.is_empty():
		var s := recurso.seccion()
		if s != null and s.tiene("rates"):
			s.quitar("rates")
	else:
		recurso.poner("rates", ordenado)
	cambiado.emit(tipo)


## ¿Tiene encuentros de ese tipo? (tasa y algún hueco con especie, como EncounterTable.has)
func tiene(tipo: String) -> bool:
	return tasa(tipo) > 0 and huecos(tipo).any(func(h: Dictionary) -> bool: return not String(h["species"]).is_empty())


static func probabilidades(tipo: String) -> Array[int]:
	return EncounterTable.odds_for(tipo)


static func n_huecos(tipo: String) -> int:
	return probabilidades(tipo).size()


func modificado() -> bool:
	return recurso.modificado() or title != recurso.texto("title") or source != recurso.texto("source")


func guardar() -> Error:
	recurso.poner("title", title)
	recurso.poner("source", source)
	var err := recurso.guardar()
	error = recurso.error
	return err


func _escribir(tipo: String, l: Array[Dictionary]) -> void:
	var arr := TscnArrayTipado.new()
	arr.tipo = "Dictionary"
	for h in l:
		arr.elementos.append({"species": String(h["species"]), "min": int(h["min"]), "max": int(h["max"])})
	recurso.poner(tipo, arr)
	cambiado.emit(tipo)


# --- Mapas ----------------------------------------------------------------------------------

## Las tablas de un mapa: {"base": ruta_res o "", "estaciones": PackedStringArray de 4 (""= la base)}.
static func tablas_de_mapa(proyecto: ProyectoMapas, ruta_mapa: String) -> Dictionary:
	var out := {"base": "", "estaciones": PackedStringArray(["", "", "", ""])}
	var doc := TscnDocumento.leer(proyecto.a_abs(ruta_mapa))
	if not doc.error.is_empty() or doc.raiz() == null:
		return out
	var raiz := doc.raiz()
	out["base"] = _ruta_ext(doc, raiz.valor("encounter_table"))
	var est: Variant = raiz.valor("season_encounter_tables")
	if est is TscnArrayTipado:
		var l: Array = (est as TscnArrayTipado).elementos
		for i in mini(l.size(), 4):
			out["estaciones"][i] = _ruta_ext(doc, l[i])
	return out


## Pone la tabla de un mapa (estacion -1 = la base; 0-3 = la de esa estación; "" = quitarla) y
## guarda la escena (MapaDoc: el resto de la escena no se toca).
static func asignar_a_mapa(proyecto: ProyectoMapas, ruta_mapa: String, ruta_tabla: String, estacion := -1) -> Error:
	var m := MapaDoc.abrir(ruta_mapa, proyecto)
	if m == null or not m.error.is_empty():
		return ERR_CANT_OPEN
	if estacion < 0:
		m.cabecera.poner(&"encounter_table", ruta_tabla)
	else:
		var est := PackedStringArray(m.cabecera.valor(&"season_encounter_tables"))
		var base: String = m.cabecera.valor(&"encounter_table")
		while est.size() < 4:
			est.append(base if not base.is_empty() else ruta_tabla)
		est[estacion] = ruta_tabla if not ruta_tabla.is_empty() else base
		var todas_base := true
		for r in est:
			if r != base:
				todas_base = false
		m.cabecera.poner(&"season_encounter_tables", PackedStringArray() if todas_base else est)
	return m.guardar()


## Dónde sale una especie: [{"mapa", "tabla", "tipo", "hueco", "min", "max"}].
static func buscar_especie(proyecto: ProyectoMapas, especie: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var cache := {}
	for entrada in proyecto.mapas:
		var t := tablas_de_mapa(proyecto, entrada.ruta_res)
		var rutas := PackedStringArray([t["base"]]) + PackedStringArray(t["estaciones"])
		var vistas := {}
		for r in rutas:
			if r.is_empty() or vistas.has(r):
				continue
			vistas[r] = true
			if not cache.has(r):
				cache[r] = EncuentrosDoc.abrir(r, proyecto)
			var doc: EncuentrosDoc = cache[r]
			for tipo in TIPOS:
				var l := doc.huecos(tipo)
				for i in l.size():
					if l[i]["species"] == especie:
						out.append({"mapa": entrada.ruta_res, "tabla": r, "tipo": tipo, "hueco": i, "min": l[i]["min"], "max": l[i]["max"]})
	return out


static func _ruta_ext(doc: TscnDocumento, v: Variant) -> String:
	if v is TscnRef and (v as TscnRef).clase == &"ExtResource":
		var e := doc.ext((v as TscnRef).id)
		return e.atributo("path") if e != null else ""
	return ""
