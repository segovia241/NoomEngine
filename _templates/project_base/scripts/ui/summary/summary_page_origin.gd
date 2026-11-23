class_name SummaryPageOrigin
extends SummaryPage
## Página 4 de la ficha: la «memoria del entrenador» de B2W2 (PStaInfo_PrintMemo en
## pokebw2/src/ov207/p_sta_info.c; textos en res/text/system/memo.txt) con el entrenador original.
## Arriba, el entrenador original: nombre (azul si es chico, rojo si es chica) e ID, como en
## PStaInfo_PrintInfo (y su sprite si el proveedor de datos lo da con &"sprite_entrenador"; B2W2 no
## lo tiene). Debajo, la memoria en el orden de B2W2: la naturaleza («Hardy nature.»); el encuentro
## (fecha, lugar y «Met at Lv. X.»), o, si nació de un Huevo, dónde y cuándo se obtuvo el Huevo y dónde
## y cuándo eclosionó (sin nivel, como «Egg obtained. / Egg hatched.»); y la característica (el
## carácter, «Likes to thrash about.»: el IV más alto). La naturaleza y los lugares, resaltados (como
## el {ff00:2} de memo.txt). Sin Ball (va en la cabecera), idioma, juego ni región: B2W2 no los enseña
## aquí. A la izquierda, el Pokémon (en B2W2 se ve siempre en la otra pantalla: p_sta_sub.c). Escena:
## scenes/ui/summary/summary_page_origin.tscn.
##
## No se entra en la página (sin «Elegir»): solo se mira.

@export var texto_desconocido := "-"
@export var texto_id := "%05d"
## Los nombres de las filas del encuentro: el de siempre y, si nació de un Huevo, el de la eclosión.
@export var texto_fecha := "Fecha"
@export var texto_lugar := "Lugar"
@export var texto_fecha_eclosion := "Eclosión"
@export var texto_lugar_eclosion := "Lugar de eclosión"
## Color de lo resaltado de la memoria (la naturaleza y los lugares).
@export var color_resaltado := SummaryStyle.ROJO
## Hueco máximo entre filas de la memoria al repartirlas a lo alto del panel.
@export var paso_maximo := 30.0
@export var margen_inferior := 8.0

var apartado := -1


func _mostrar(p: PartyPokemon) -> void:
	%Cabecera.mostrar(p)
	%Arte.mostrar(p)
	# Entrenador original.
	%EntNombre.poner(_o(p.ot_name), Color("2f7fd8") if p.ot_gender == "M" else SummaryStyle.ROJO)
	%EntID.valor = texto_id % p.ot_id if not p.ot_name.is_empty() else texto_desconocido
	var sprite := dato(&"sprite_entrenador", null) as Texture2D
	%EntSprite.texture = sprite
	%EntSprite.visible = sprite != null
	# La memoria, en el orden de PStaInfo_PrintMemo.
	%Naturaleza.poner(SummaryData.nombre_naturaleza(p.nature), color_resaltado)
	var huevo := not p.egg_location.is_empty() or not p.egg_date.is_empty()
	%HuevoFecha.visible = huevo
	%HuevoLugar.visible = huevo
	%HuevoFecha.valor = _f(p.egg_date)
	%HuevoLugar.poner(_o(p.egg_location), color_resaltado)
	%Fecha.nombre = texto_fecha_eclosion if huevo else texto_fecha
	%Fecha.valor = _f(p.met_date)
	%Lugar.nombre = texto_lugar_eclosion if huevo else texto_lugar
	%Lugar.poner(_o(p.met_location), color_resaltado)
	# Al eclosionar, B2W2 no dice el nivel («Egg hatched.»).
	%NivelEncuentro.visible = not huevo
	%NivelEncuentro.valor = str(p.met_level) if p.met_level > 0 else texto_desconocido
	%Caracteristica.valor = String(dato(&"caracteristica", SummaryData.caracteristica(p)))
	_colocar_filas()
	_resaltar()


func _o(s: String) -> String:
	return s if not s.is_empty() else texto_desconocido


func _f(iso: String) -> String:
	return SummaryData.fecha(iso) if not iso.is_empty() else texto_desconocido


## Reparte las filas visibles de la memoria a lo alto del panel, desde donde está la primera.
func _colocar_filas() -> void:
	var filas: Array[Control] = []
	for f: Control in [%Naturaleza, %HuevoFecha, %HuevoLugar, %Fecha, %Lugar, %NivelEncuentro, %Caracteristica]:
		if f.visible:
			filas.append(f)
	if filas.is_empty():
		return
	var y0: float = filas[0].position.y
	var alto: float = (%Memoria as Control).size.y - y0 - margen_inferior
	var paso := minf(paso_maximo, alto / filas.size())
	for i in filas.size():
		filas[i].position.y = y0 + i * paso


func _paneles() -> Array:
	return [%Entrenador, %Memoria]


func _resaltar() -> void:
	var paneles := _paneles()
	for i in paneles.size():
		var pn: SummaryPanel = paneles[i]
		pn.borde = SummaryStyle.AZUL if i == apartado else SummaryStyle.LINEA
		pn.grosor_borde = 2.0 if i == apartado else 1.0


func puede_interactuar() -> bool:
	return false

