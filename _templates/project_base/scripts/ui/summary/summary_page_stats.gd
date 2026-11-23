class_name SummaryPageStats
extends SummaryPage
## Página 2 de la ficha: estadísticas (como p_sta_sub.c de B2W2): el hexágono con el valor de cada una
## (la que sube la naturaleza en rojo y la que baja en azul), el Pokémon y la experiencia con su barra.
## Escena: scenes/ui/summary/summary_page_stats.tscn.
##
## Vista general: Select cambia lo que enseña el hexágono: estadísticas, IVs (con la valoración del
## Juez) y EVs. Acción: &"stats_vista".

enum Vista { STATS, IVS, EVS }

## Nombre de cada vista (el título del hexágono).
@export var textos_vistas: PackedStringArray = ["ESTADÍSTICAS", "IVs", "EVs"]

var vista := Vista.STATS


func _ready() -> void:
	if botones.is_empty():
		botones = [["SELECT", "IVs / EVs"]]


func _mostrar(p: PartyPokemon) -> void:
	%Cabecera.mostrar(p)
	%Vista.text = textos_vistas[vista] if vista < textos_vistas.size() else ""
	var st := p.stats()
	var efecto := SummaryData.efecto_naturaleza(p.nature)
	# El hexágono va en el sentido de las agujas del reloj: PS, Ataque, Defensa, Def. Esp., At. Esp., Velocidad.
	var orden_hex := ["hp", "atk", "def", "spd", "spa", "spe"]
	var valores := PackedFloat32Array()
	var textos := PackedStringArray()
	var maximo := 0.0
	var hp_max := p.max_hp()
	for s in orden_hex:
		var v := 0.0
		match vista:
			Vista.IVS:
				v = int(p.ivs.get(s, 0))
				maximo = 31
			Vista.EVS:
				v = int(p.evs.get(s, 0))
				maximo = PartyPokemon.MAX_EV_STAT
			_:
				v = st.get(s, 0)
		valores.append(v)
		var t := ""
		if s == "hp" and vista == Vista.STATS:
			t = "%d / %d" % [p.hp if p.hp >= 0 else hp_max, hp_max]
		elif vista == Vista.IVS:
			t = "%d %s" % [int(v), SummaryData.juez(int(v))]
		textos.append(t)
	%Hexagono.maximo = maximo
	%Hexagono.textos = textos
	%Hexagono.valores = valores
	%Hexagono.sube = orden_hex.find(efecto["sube"]) if vista == Vista.STATS else -1
	%Hexagono.baja = orden_hex.find(efecto["baja"]) if vista == Vista.STATS else -1
	%Arte.mostrar(p)
	%Exp.valor = _miles(p.experience)
	var siguiente := 0 if p.level >= PartyPokemon.MAX_LEVEL else maxi(p.exp_at(p.level + 1) - p.experience, 0)
	%Siguiente.valor = _miles(siguiente)
	%BarraExp.valor = p.exp_progress()


static func _miles(n: int) -> String:
	var s := str(n)
	var out := ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return s + out


func entrada_general(nuevas: int) -> bool:
	if nuevas & RpgInput.SELECT:
		if not hacer(&"stats_vista", vista):
			vista = ((vista + 1) % Vista.size()) as Vista
			sonido(&"pestana")
			if pokemon != null:
				_mostrar(pokemon)
		return true
	return false
