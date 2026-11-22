class_name SummaryPageOrigin
extends SummaryPage
## Página de origen y entrenador (los datos de la «memoria del entrenador» de B2W2, memo.txt): el
## entrenador original (nombre, ID, idioma y su sprite si el proveedor de datos lo da con
## &"sprite_entrenador"), el encuentro (lugar, fecha, nivel, Ball, juego y región) y, si nació de un
## Huevo, dónde y cuándo. Sin historial de transferencias. Escena:
## scenes/ui/summary/summary_page_origin.tscn.
##
## A entra en la página: arriba / abajo eligen el apartado (resaltado), A es su acción
## (&"origen_apartado"), B vuelve.

@export var texto_desconocido := "-"
@export var texto_id := "%05d"
@export var idiomas := {"ES": "Español", "EN": "Inglés", "JA": "Japonés", "FR": "Francés", "DE": "Alemán",
	"IT": "Italiano", "KO": "Coreano", "ZH": "Chino"}

var apartado := -1


func _mostrar(p: PartyPokemon) -> void:
	%Paginador.actual = pantalla.pagina if pantalla != null else 3
	%Cabecera.mostrar(p)
	%Arte.mostrar(p)
	var perf := perfil()
	%EntNombre.poner(_o(p.ot_name), Color("2f7fd8") if p.ot_gender == "M" else SummaryStyle.ROJO)
	%EntID.valor = texto_id % p.ot_id if not p.ot_name.is_empty() else texto_desconocido
	%EntIdioma.valor = String(idiomas.get(p.language, p.language))
	var sprite: Variant = dato(&"sprite_entrenador", null)
	%EntSprite.texture = sprite as Texture2D
	%Lugar.valor = _o(p.met_location)
	%Fecha.valor = SummaryData.fecha(p.met_date) if not p.met_date.is_empty() else texto_desconocido
	%NivelEncuentro.valor = str(p.met_level) if p.met_level > 0 else texto_desconocido
	var ball := GameItem.get_item(p.poke_ball)
	%BallEncuentro.valor = ball.name if ball != null else String(p.poke_ball)
	%IconoBall.texture = SummaryStyle.textura("balls/%s.png" % p.poke_ball)
	%Juego.valor = p.origin_game if not p.origin_game.is_empty() else perf.juego
	%Region.valor = p.origin_region if not p.origin_region.is_empty() else perf.region
	var huevo := not p.egg_location.is_empty() or not p.egg_date.is_empty()
	%Huevo.visible = huevo
	%HuevoLugar.valor = _o(p.egg_location)
	%HuevoFecha.valor = SummaryData.fecha(p.egg_date) if not p.egg_date.is_empty() else texto_desconocido
	_resaltar()


func _o(s: String) -> String:
	return s if not s.is_empty() else texto_desconocido


func _paneles() -> Array:
	var l := [%Entrenador, %Encuentro]
	if %Huevo.visible:
		l.append(%Huevo)
	return l


func _resaltar() -> void:
	var paneles := _paneles()
	for i in paneles.size():
		var pn: SummaryPanel = paneles[i]
		pn.borde = SummaryStyle.AZUL if i == apartado else SummaryStyle.LINEA
		pn.grosor_borde = 2.0 if i == apartado else 1.0


func puede_interactuar() -> bool:
	return pokemon != null


func empezar_interaccion() -> void:
	super()
	apartado = 0
	_resaltar()


func terminar_interaccion() -> void:
	super()
	apartado = -1
	_resaltar()


func entrada(nuevas: int) -> bool:
	if nuevas & (RpgInput.UP | RpgInput.DOWN):
		apartado = wrapi(apartado + (1 if nuevas & RpgInput.DOWN else -1), 0, _paneles().size())
		_resaltar()
		sonido(&"cursor")
	elif nuevas & RpgInput.A:
		hacer(&"origen_apartado", apartado)
	return true
