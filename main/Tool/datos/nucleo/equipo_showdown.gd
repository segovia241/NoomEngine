class_name EquipoShowdown
extends RefCounted
## Lee y escribe el equipo de un entrenador (TrainerData.team: el formato de exportación de
## Showdown) como una lista de Pokémon editables:
##   {"especie": "Lillipup", "mote": "", "genero": "", "objeto": "", "habilidad": "",
##    "nivel": 6, "naturaleza": "", "movimientos": ["Tackle", "Leer"], "extra": ["IVs: …"]}
## `extra` guarda tal cual las líneas que el formulario no edita (EVs, IVs, Shiny, Tera Type…).
## `nivel` 0 = sin línea «Level:» (Showdown pone 100).

const MAX_POKEMON := 6
const MAX_MOVIMIENTOS := 4


static func vacio() -> Dictionary:
	return {"especie": "", "mote": "", "genero": "", "objeto": "", "habilidad": "", "nivel": 5,
		"naturaleza": "", "movimientos": [], "extra": []}


static func leer(texto: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for bloque in texto.replace("\r", "").strip_edges().split("\n\n", false):
		var lineas := bloque.strip_edges().split("\n", false)
		if lineas.is_empty():
			continue
		var p := vacio()
		p["nivel"] = 0
		_primera_linea(lineas[0].strip_edges(), p)
		for i in range(1, lineas.size()):
			var l := lineas[i].strip_edges()
			if l.is_empty():
				continue
			if l.begins_with("- "):
				(p["movimientos"] as Array).append(l.substr(2).strip_edges())
			elif l.begins_with("Ability:"):
				p["habilidad"] = l.trim_prefix("Ability:").strip_edges()
			elif l.begins_with("Level:"):
				p["nivel"] = int(l.trim_prefix("Level:").strip_edges())
			elif l.ends_with(" Nature") and not l.contains(":"):
				p["naturaleza"] = l.trim_suffix(" Nature").strip_edges()
			else:
				(p["extra"] as Array).append(l)
		out.append(p)
	return out


static func escribir(equipo: Array) -> String:
	var bloques := PackedStringArray()
	for p: Dictionary in equipo:
		var especie := String(p.get("especie", "")).strip_edges()
		if especie.is_empty():
			continue
		var l := PackedStringArray()
		var cab := especie
		var mote := String(p.get("mote", "")).strip_edges()
		if not mote.is_empty() and mote != especie:
			cab = "%s (%s)" % [mote, especie]
		var genero := String(p.get("genero", ""))
		if genero in ["M", "F"]:
			cab += " (%s)" % genero
		var objeto := String(p.get("objeto", "")).strip_edges()
		if not objeto.is_empty():
			cab += " @ " + objeto
		l.append(cab)
		var habilidad := String(p.get("habilidad", "")).strip_edges()
		if not habilidad.is_empty():
			l.append("Ability: " + habilidad)
		if int(p.get("nivel", 0)) > 0:
			l.append("Level: %d" % int(p["nivel"]))
		for e in p.get("extra", []):
			l.append(String(e))
		var naturaleza := String(p.get("naturaleza", "")).strip_edges()
		if not naturaleza.is_empty():
			l.append(naturaleza + " Nature")
		for m in p.get("movimientos", []):
			if not String(m).strip_edges().is_empty():
				l.append("- " + String(m).strip_edges())
		bloques.append("\n".join(l))
	return "\n\n".join(bloques)


## «Mote (Especie) (M) @ Objeto», «Especie (F)», «Especie @ Objeto»…
static func _primera_linea(l: String, p: Dictionary) -> void:
	var cab := l
	var arroba := l.rfind(" @ ")
	if arroba >= 0:
		p["objeto"] = l.substr(arroba + 3).strip_edges()
		cab = l.substr(0, arroba).strip_edges()
	for g in ["M", "F"]:
		if cab.ends_with(" (%s)" % g):
			p["genero"] = g
			cab = cab.substr(0, cab.length() - 4).strip_edges()
	if cab.ends_with(")") and cab.contains(" ("):
		var i := cab.rfind(" (")
		p["mote"] = cab.substr(0, i).strip_edges()
		p["especie"] = cab.substr(i + 2, cab.length() - i - 3).strip_edges()
	else:
		p["especie"] = cab
