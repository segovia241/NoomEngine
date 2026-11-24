@tool
class_name ConfigInicial
extends Resource
## La elección del Pokémon inicial del proyecto (la caja con los tres de B2W2: src/ov316/psel.c y el
## evento de aspertia_city.s). Se edita en el inspector: `data/inicial/inicial.tres`.
##
## La usan la pantalla (EleccionInicial), el paso de la presentación (IntroStepStarter) y el comando
## de los scripts `choosestarter`. Tras elegir, `dar(indice)` da el Pokémon y apunta la elección en
## las variables de la partida (`var_eleccion`, `var_rival`) para el resto del juego (el rival, los
## textos...).

const RUTA := "res://data/inicial/inicial.tres"

## Las tres especies (ids o nombres del Dex), de izquierda a derecha (sPselSpecies: Snivy, Tepig,
## Oshawott).
@export var especies: PackedStringArray = ["Snivy", "Tepig", "Oshawott"]
## Nivel al que se recibe (PokePartyAdd ..., 5 en B2W2).
@export_range(1, 100) var nivel := 5
## Objeto que lleva (vacío = ninguno).
@export var objeto: StringName = &""
## Ball en que viene.
@export var ball: StringName = &"pokeball"

@export_group("Rival")
## El rival se queda con el que tiene ventaja de tipo sobre el tuyo (como Hugh en B2W2: Planta ->
## Fuego, Fuego -> Agua, Agua -> Planta). Si es false, se queda con el siguiente de la caja.
@export var rival_elige_ventaja := true
## Para fijarlo a mano: la especie del rival para cada elección (en el orden de `especies`). Vacío =
## lo decide `rival_elige_ventaja`.
@export var rival_especies: PackedStringArray = []

@export_group("Variables de la partida")
## Var con la elección del jugador (0, 1 o 2; la de B2W2 es EVENT_WORK_0x4030).
@export var var_eleccion := "VAR_STARTER_MON"
## Var con el índice en `especies` del que se queda el rival (si es de `rival_especies`, su posición
## en esa lista).
@export var var_rival := "VAR_RIVAL_STARTER"
## Flag que se activa al recibirlo (EVENT_FLAG_0x0961 en B2W2). Vacío = ninguno.
@export var flag_recibido := "FLAG_RECEIVED_STARTER"

@export_group("Textos")
## AspertiaCity_Text_ChoosePokemon.
@export var texto_elige := "Elige un Pokémon."
## AspertiaCity_Text_PokemonWant.
@export var texto_quieres := "¿Es este el Pokémon que quieres?"
## AspertiaCity_Text_GrassTypePokemon y compañía: el tipo (%s) y el nombre (%s).
@export var texto_tipo := "Pokémon de tipo %s\n%s"
## AspertiaCity_Text_Chose: el jugador (%s) y la especie (%s).
@export var texto_eligio := "¡%s eligió a %s!"
## AspertiaCity_Text_BiancaOhWowPerfect (la parte del mote): la especie (%s). Vacío = no pregunta.
@export var texto_mote := "¿Quieres ponerle un mote a %s?"


## La del proyecto (o una por defecto si no existe el archivo).
static func cargar() -> ConfigInicial:
	if ResourceLoader.exists(RUTA):
		var c := load(RUTA) as ConfigInicial
		if c != null:
			return c
	return ConfigInicial.new()


## El id de Showdown de la especie `i` (0-2).
func especie(i: int) -> String:
	if i < 0 or i >= especies.size():
		return ""
	var sp := BattleDex.get_species(especies[i])
	return String(sp.id) if sp != null else BattleUtils.to_id(especies[i])


func nombre(i: int) -> String:
	var sp := BattleDex.get_species(especies[i]) if i >= 0 and i < especies.size() else null
	return sp.name if sp != null else (especies[i] if i >= 0 and i < especies.size() else "")


## El nombre en español del primer tipo de la especie `i` (Planta, Fuego, Agua...).
func tipo(i: int) -> String:
	var sp := BattleDex.get_species(especies[i]) if i >= 0 and i < especies.size() else null
	if sp == null or sp.types.is_empty() or sp.types[0] == null:
		return ""
	var t := String(sp.types[0].name)
	return String(ItemEffects.TYPE_NAMES.get(t, t))


## El índice en `especies` del que se queda el rival si el jugador elige `eleccion`: el que tiene
## ventaja de tipo (sus tipos pegan muy eficaz a los del elegido), o el siguiente.
func indice_rival(eleccion: int) -> int:
	var n := especies.size()
	if n < 2:
		return eleccion
	if rival_elige_ventaja:
		var mio := BattleDex.get_species(especies[eleccion])
		var mejor := -1
		var mejor_valor := 0
		for k in range(1, n):
			var j := (eleccion + k) % n
			var otro := BattleDex.get_species(especies[j])
			if mio == null or otro == null:
				continue
			for t in otro.types:
				var e := BattleType.get_effectiveness(t, mio.types)
				if e > mejor_valor:
					mejor_valor = e
					mejor = j
		if mejor >= 0:
			return mejor
	return (eleccion + 1) % n


## La especie (id) del rival si el jugador elige `eleccion`.
func especie_rival(eleccion: int) -> String:
	if eleccion >= 0 and eleccion < rival_especies.size() and not rival_especies[eleccion].is_empty():
		var sp := BattleDex.get_species(rival_especies[eleccion])
		return String(sp.id) if sp != null else BattleUtils.to_id(rival_especies[eleccion])
	return especie(indice_rival(eleccion))


## Da el Pokémon elegido (al equipo, o al PC si no cabe) y apunta la elección: `var_eleccion`,
## `var_rival`, `flag_recibido`. Devuelve el Pokémon (null si la especie no existe).
func dar(eleccion: int, datos: PlayerData = null) -> PartyPokemon:
	if datos == null:
		datos = PlayerData.current
	var pk := PartyPokemon.create(especie(eleccion), nivel)
	if pk == null or datos == null:
		return pk
	if objeto != &"":
		pk.item = objeto
	if ball != &"":
		pk.poke_ball = ball
	datos.marcar_origen(pk)
	datos.receive(pk)
	datos.pokedex.register_pokemon(pk)
	NovaScript.set_var(var_eleccion, eleccion)
	NovaScript.set_var(var_rival, indice_rival(eleccion) if rival_especies.is_empty() else eleccion)
	if not flag_recibido.is_empty():
		NovaScript.set_flag(flag_recibido, true)
	return pk
