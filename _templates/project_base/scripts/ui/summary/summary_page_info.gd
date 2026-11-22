class_name SummaryPageInfo
extends SummaryPage
## Página 1 de la ficha: información general (como p_sta_info.c de B2W2): especie y número, tipos, PS
## con su barra, habilidad, objeto, naturaleza, característica; el teratipo, el nivel Dinamax y el
## factor Gigamax (según el perfil del juego, SummaryProfile); las seis marcas (pequeñas, como en B2W2);
## el Pokémon a la derecha. Los variocolor llevan la estrella roja de B2W2 en la cabecera. Escena:
## scenes/ui/summary/summary_page_info.tscn.
##
## Vista general: X enseña la descripción de la habilidad y del objeto, Y cambia la vista del Pokémon
## (normal, volteado, ampliado), Select su grito. A entra a editar las marcas: izquierda / derecha
## eligen, A cambia, B termina. Acciones (SummaryScreen.acciones): &"info_marcas", &"info_detalles",
## &"info_vista", &"info_grito", &"marcas_cambiadas".

@export var texto_numero := "Nº %03d"
@export var texto_sin_objeto := "Ninguno"
@export var texto_si := "Sí"
@export var texto_no := "No"
@export var texto_nivel_dinamax := "%d / 10"

var _vista := 0


func _ready() -> void:
	%Marcas.cambiadas.connect(func(m: int) -> void:
		if pokemon != null:
			pokemon.markings = m
		hacer(&"marcas_cambiadas", m))


func _mostrar(p: PartyPokemon) -> void:
	var sp := p.get_species()
	%Paginador.actual = pantalla.pagina if pantalla != null else 0
	%Cabecera.mostrar(p)
	%Especie.nombre = texto_numero % (sp.num if sp != null else 0)
	%Especie.valor = sp.name if sp != null else p.species
	for n in %TiposCaja.get_children():
		n.queue_free()
	if sp != null:
		for t in sp.types:
			var b := SummaryTypeBadge.new()
			%TiposCaja.add_child(b)
			b.tipo = String(t.id)
	var maximo := p.max_hp()
	var ps := p.hp if p.hp >= 0 else maximo
	%PS.valor = "%d / %d" % [ps, maximo]
	%BarraPS.valor = float(ps) / maxf(maximo, 1)
	%Habilidad.valor = SummaryData.nombre_habilidad(p.ability)
	var it := GameItem.get_item(p.item) if not String(p.item).is_empty() else null
	%Objeto.valor = it.name if it != null else texto_sin_objeto
	%IconoObjeto.texture = it.get_icon() if it != null else null
	%Naturaleza.valor = SummaryData.nombre_naturaleza(p.nature)
	%Caracteristica.valor = String(dato(&"caracteristica", SummaryData.caracteristica(p)))
	# Mecánicas especiales, según el perfil del juego.
	var perf := perfil()
	%Teratipo.visible = perf.teracristal
	var tera := p.tera_type.to_lower() if not p.tera_type.is_empty() else \
		(String(sp.types[0].id) if sp != null and not sp.types.is_empty() else "normal")
	%TeraTipo.tipo = tera
	%Dinamax.visible = perf.dinamax
	%Dinamax.valor = texto_nivel_dinamax % p.dynamax_level
	%BarraDinamax.llenos = p.dynamax_level
	%Gigamax.visible = perf.gigamax
	%Gigamax.valor = texto_si if p.gigantamax else texto_no
	%Marcas.marcas = p.markings
	%Marcas.editando = false
	%Arte.mostrar(p)
	%Descripcion.visible = false


func puede_interactuar() -> bool:
	return pokemon != null


func empezar_interaccion() -> void:
	super()
	if not hacer(&"info_marcas"):
		%Marcas.editando = true


func terminar_interaccion() -> void:
	super()
	%Marcas.editando = false


func entrada(nuevas: int) -> bool:
	%Marcas.entrada(nuevas)
	if nuevas & RpgInput.A:
		sonido(&"marcar")
	return %Marcas.editando


func entrada_general(nuevas: int) -> bool:
	if %Descripcion.visible and nuevas & (RpgInput.X | RpgInput.B):
		%Descripcion.visible = false
		return true
	if nuevas & RpgInput.X:
		if not hacer(&"info_detalles"):
			_detalles()
		return true
	if nuevas & RpgInput.Y:
		if not hacer(&"info_vista"):
			_cambiar_vista()
		return true
	if nuevas & RpgInput.SELECT:
		if not hacer(&"info_grito"):
			%Arte.grito()
		return true
	return false


func _detalles() -> void:
	if pokemon == null:
		return
	var texto := "%s: %s" % [SummaryData.nombre_habilidad(pokemon.ability), SummaryData.descripcion_habilidad(pokemon.ability)]
	var it := GameItem.get_item(pokemon.item) if not String(pokemon.item).is_empty() else null
	if it != null:
		texto += "\n%s: %s" % [it.name, it.description]
	%TextoDescripcion.text = texto
	%Descripcion.visible = true


## Normal -> volteado -> ampliado -> normal.
func _cambiar_vista() -> void:
	_vista = (_vista + 1) % 3
	match _vista:
		1:
			%Arte.girar()
		2:
			%Arte.girar()
			%Arte.ampliar()
		_:
			%Arte.ampliar()
