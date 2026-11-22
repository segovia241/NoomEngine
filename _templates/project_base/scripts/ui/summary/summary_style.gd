class_name SummaryStyle
extends RefCounted
## El estilo de la ficha del Pokémon (SummaryScreen): colores, las fuentes de B2W2 y el material de
## sus letras (addons/nova_rpg/mensajes/texto_bw2.gdshader: letra y sombra de cada texto). Los
## componentes lo usan para crear etiquetas; los colores también son exports de cada componente.

const FUENTE := "res://graphics/ui/mensajes/fuente_bw2.fnt"
const FUENTE_PEQUENA := "res://graphics/ui/equipo/fuente_bw2_pequena.fnt"
const SHADER_TEXTO := "res://addons/nova_rpg/mensajes/texto_bw2.gdshader"
const GRAFICOS := "res://graphics/ui/resumen/"
## Tamaño de cada fuente (el de su .fnt).
const TAM_FUENTE := 15
const TAM_PEQUENA := 8

## La paleta de la ficha: azul marino oscuro de B2W2 (p_status 000.pal), paneles blancos, acentos cian.
const OSCURO := Color("141a26")
const OSCURO_2 := Color("1f2a3d")
const OSCURO_3 := Color("2c3a52")
const AZUL := Color("2fa8f0")
const AZUL_OSCURO := Color("1d5f9e")
const AZUL_CLARO := Color("7fd3ff")
const BLANCO := Color("f2f5f8")
const BLANCO_2 := Color("e3e8ee")
const LINEA := Color("c3ccd6")
const TEXTO := Color("283142")
const TEXTO_SOMBRA := Color("c6ced8")
const TEXTO_CLARO := Color("ffffff")
const TEXTO_CLARO_SOMBRA := Color("3c4a60")
const ROJO := Color("e8455a")
const VERDE := Color("48c048")
const AMARILLO := Color("f0c030")
const ROSA := Color("f06090")

## Colores de los tipos (para lo que B2W2 no trae: el hada y los gráficos dibujados).
const COLORES_TIPO := {
	"normal": Color("a8a878"), "fighting": Color("c03028"), "flying": Color("a890f0"),
	"poison": Color("a040a0"), "ground": Color("e0c068"), "rock": Color("b8a038"), "bug": Color("a8b820"),
	"ghost": Color("705898"), "steel": Color("b8b8d0"), "fire": Color("f08030"), "water": Color("6890f0"),
	"grass": Color("78c850"), "electric": Color("f8d030"), "psychic": Color("f85888"), "ice": Color("98d8d8"),
	"dragon": Color("7038f8"), "dark": Color("705848"), "fairy": Color("ee99ac"), "stellar": Color("40b5a5"),
}

static var _materiales: Dictionary = {}
static var _fuentes: Dictionary = {}


static func fuente(pequena := false) -> FontFile:
	var ruta := FUENTE_PEQUENA if pequena else FUENTE
	if not _fuentes.has(ruta):
		_fuentes[ruta] = load(ruta) if ResourceLoader.exists(ruta) else null
	return _fuentes[ruta]


## El material de las letras de B2W2 con estos colores (compartido).
static func material(letra: Color, sombra: Color) -> ShaderMaterial:
	var clave := letra.to_html() + sombra.to_html()
	if not _materiales.has(clave):
		var m := ShaderMaterial.new()
		m.shader = load(SHADER_TEXTO)
		m.set_shader_parameter("letra", letra)
		m.set_shader_parameter("sombra", sombra)
		m.set_shader_parameter("extra", Color(0, 0, 0, 0))
		_materiales[clave] = m
	return _materiales[clave]


## Aplica la fuente y los colores de B2W2 a una etiqueta.
static func estilo(l: Label, letra := TEXTO, sombra := TEXTO_SOMBRA, pequena := false) -> Label:
	l.add_theme_font_override("font", fuente(pequena))
	l.add_theme_font_size_override("font_size", TAM_PEQUENA if pequena else TAM_FUENTE)
	l.material = material(letra, sombra)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Una etiqueta nueva con el estilo de B2W2.
static func etiqueta(texto := "", letra := TEXTO, sombra := TEXTO_SOMBRA, pequena := false) -> Label:
	var l := Label.new()
	l.text = texto
	return estilo(l, letra, sombra, pequena)


static func textura(nombre: String) -> Texture2D:
	var ruta := GRAFICOS + nombre
	return load(ruta) as Texture2D if ResourceLoader.exists(ruta) else null
