class_name NovaEstilo
## Paleta, tamaños y nombres de las variantes del tema de la app Nova (docs/ESTILO_NOVA.md).
## El tema (themes/nova_theme.tres) lo genera tools/ui/build_nova_theme.gd a partir de esto:
## para cambiar un color, cámbialo aquí y regenera el tema.
## Desde código, usa las variantes (control.theme_type_variation = NovaEstilo.BOTON_PRIMARIO)
## en vez de add_theme_*_override; los colores de aquí son para lo que se pinta a mano o
## depende de datos (barras de PS, celdas por tipo...).

const TEMA := "res://themes/nova_theme.tres"
const FUENTE := "res://assets/fonts/TT Interphases Pro Trial DemiBold.ttf"

# --- Paleta ---------------------------------------------------------------------------------
## Fondo de la ventana.
const FONDO := Color("0c0d0f")
## Paneles y tarjetas.
const SUPERFICIE := Color("0f1114")
## Campos, botones y listas.
const SUPERFICIE_2 := Color("15181d")
## Hover.
const SUPERFICIE_3 := Color("1e2229")
## Zonas hundidas (consola, visor del juego).
const HUNDIDO := Color("08090b")
const BORDE := Color("1c1e22")
const BORDE_2 := Color("2c313b")
const BORDE_HOVER := Color("4a505c")
## Rojo de Nova.
const ACENTO := Color("d9112f")
const ACENTO_CLARO := Color("f21335")
const ACENTO_OSCURO := Color("bf0f2a")
## Fondo de lo seleccionado (pestaña activa, fila elegida).
const ACENTO_FONDO := Color("2a0c12")
const ACENTO_SELECCION := Color("600a19")
const TEXTO := Color("eceef1")
const TEXTO_2 := Color("a2a3a8")
const TEXTO_3 := Color("7a808a")
const TEXTO_DESACTIVADO := Color("5c616b")
const ERROR := Color("ff8a66")
const EXITO := Color("8fe08f")
const AVISO := Color("ffcc4d")
const INFO := Color("99d9ff")

# --- Medidas --------------------------------------------------------------------------------
const RADIO := 8
const RADIO_PEQUENO := 6
const TAM_TEXTO := 16
const TAM_TEXTO_PEQUENO := 14
const TAM_ENCABEZADO := 18
const TAM_SUBTITULO := 22
const TAM_TITULO := 30
const TAM_PORTADA := 60

# --- Variantes (theme_type_variation) -------------------------------------------------------
const BOTON_PRIMARIO := &"BotonPrimario"
const BOTON_SECUNDARIO := &"BotonSecundario"
const BOTON_PELIGRO := &"BotonPeligro"
const BOTON_PLANO := &"BotonPlano"
const BOTON_ICONO := &"BotonIcono"
const BOTON_TARJETA := &"BotonTarjeta"
const TITULO_PORTADA := &"TituloPortada"
const TITULO := &"Titulo"
const SUBTITULO := &"Subtitulo"
const ENCABEZADO := &"Encabezado"
const TEXTO_SECUNDARIO := &"TextoSecundario"
const TEXTO_PEQUENO := &"TextoPequeno"
const TEXTO_ESTADO := &"TextoEstado"
const TEXTO_ERROR := &"TextoError"
const TEXTO_EXITO := &"TextoExito"
const TEXTO_AVISO := &"TextoAviso"
const PANEL_TARJETA := &"PanelTarjeta"
const PANEL_HUNDIDO := &"PanelHundido"
const PANEL_TRANSPARENTE := &"PanelTransparente"
const BARRA_SUPERIOR := &"BarraSuperior"
const BARRA_HERRAMIENTAS := &"BarraHerramientas"
const ZONA_SOLTAR := &"ZonaSoltar"
const CAMPO_TEXTO := &"CampoTexto"
const LISTA_GRANDE := &"ListaGrande"
const PESTANAS_SECCION := &"PestanasSeccion"
const CONSOLA := &"Consola"

## Variante → tipo base. La prueba (tests/test_nova_theme.gd) comprueba que existen todas.
const VARIANTES := {
	BOTON_PRIMARIO: &"Button", BOTON_SECUNDARIO: &"Button", BOTON_PELIGRO: &"Button",
	BOTON_PLANO: &"Button", BOTON_ICONO: &"Button", BOTON_TARJETA: &"Button",
	TITULO_PORTADA: &"Label", TITULO: &"Label", SUBTITULO: &"Label", ENCABEZADO: &"Label",
	TEXTO_SECUNDARIO: &"Label", TEXTO_PEQUENO: &"Label", TEXTO_ESTADO: &"Label",
	TEXTO_ERROR: &"Label", TEXTO_EXITO: &"Label", TEXTO_AVISO: &"Label",
	PANEL_TARJETA: &"PanelContainer", PANEL_HUNDIDO: &"PanelContainer",
	PANEL_TRANSPARENTE: &"PanelContainer", BARRA_SUPERIOR: &"Panel",
	BARRA_HERRAMIENTAS: &"PanelContainer", ZONA_SOLTAR: &"PanelContainer",
	CAMPO_TEXTO: &"LineEdit", LISTA_GRANDE: &"ItemList", PESTANAS_SECCION: &"TabBar",
	CONSOLA: &"TextEdit",
}


## El tema de Nova (el mismo que project.godot pone en gui/theme/custom).
static func tema() -> Theme:
	return load(TEMA) as Theme


## Pone una variante de texto a una etiqueta y la devuelve (para encadenar al crearla por código).
static func etiqueta(texto: String, variante := &"") -> Label:
	var l := Label.new()
	l.text = texto
	l.theme_type_variation = variante
	return l


## Botón con variante (BotonPrimario, BotonIcono...).
static func boton(texto: String, variante := &"") -> Button:
	var b := Button.new()
	b.text = texto
	b.theme_type_variation = variante
	return b


## Pone a una etiqueta la variante de texto según el tipo de mensaje (para estados que cambian).
static func marcar_mensaje(label: Label, aviso: bool) -> void:
	label.theme_type_variation = TEXTO_ERROR if aviso else TEXTO_EXITO
