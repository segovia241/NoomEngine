# Estilo de la app Nova

Cómo se ve la **app Nova** (pantalla de inicio, pestañas, diálogos). El juego que genera Nova
(`_templates/project_base/`) tiene su propio estilo y no usa nada de esto.

## Resumen

- Un único **tema global**: `themes/nova_theme.tres`, asignado en `project.godot` como
  `gui/theme/custom`. Todo `Control` de la app lo hereda sin hacer nada.
- El tema **no se edita a mano**: lo genera `tools/ui/build_nova_theme.gd` a partir de la paleta de
  `main/components/nova_estilo.gd` (clase `NovaEstilo`). Para cambiar algo:
  ```
  # 1. cambia la paleta (nova_estilo.gd) o el generador (build_nova_theme.gd)
  timeout 300 godot --headless --path . --script res://tools/ui/build_nova_theme.gd
  # 2. mira cómo queda (capturas en la carpeta que digas; necesita ventana)
  timeout 900 godot --path . res://tools/ui/capture_nova_ui.tscn -- --out=/tmp/nova_capturas
  # 3. prueba
  timeout 900 godot --headless --path . res://tests/test_nova_theme.tscn
  ```
- Lo que no es un control normal se pide con **variantes** (`theme_type_variation`): `BotonPrimario`,
  `Titulo`, `PanelTarjeta`… Nada de `theme = ...` por nodo ni `add_theme_*_override` para colores,
  tamaños de letra o StyleBoxes de estilo.
- Ya no existen los `themes/*.tres` sueltos de antes (`primary_button.tres`, `panel_primary.tres`,
  `input_ui.tres`…): eran solo de `main/` y se cambiaron por variantes (tabla al final).

## Paleta (`NovaEstilo`)

| Constante | Color | Uso |
|---|---|---|
| `FONDO` | `#0c0d0f` | fondo de la ventana (los `ColorRect` de fondo de Main y Tool) |
| `SUPERFICIE` | `#0f1114` | paneles, listas, árboles, barras de herramientas |
| `SUPERFICIE_2` | `#15181d` | botones, campos |
| `SUPERFICIE_3` | `#1e2229` | hover |
| `HUNDIDO` | `#08090b` | consola, zonas hundidas |
| `BORDE` / `BORDE_2` / `BORDE_HOVER` | `#1c1e22` / `#2c313b` / `#4a505c` | bordes de paneles / controles / hover |
| `ACENTO` | `#d9112f` | el rojo de Nova: foco, casillas marcadas, deslizadores |
| `ACENTO_CLARO` / `ACENTO_OSCURO` | `#f21335` / `#bf0f2a` | hover y relleno del botón primario |
| `ACENTO_FONDO` / `ACENTO_SELECCION` | `#2a0c12` / `#600a19` | pestaña activa, botón pulsado / fila elegida |
| `TEXTO` / `TEXTO_2` / `TEXTO_3` | `#eceef1` / `#a2a3a8` / `#7a808a` | texto / secundario / marcador de posición |
| `TEXTO_DESACTIVADO` | `#5c616b` | controles desactivados |
| `ERROR` / `EXITO` / `AVISO` / `INFO` | `#ff8a66` / `#8fe08f` / `#ffcc4d` / `#99d9ff` | mensajes |

Radios: 8 (paneles, botones grandes) y 6 (botones y campos normales). El foco es siempre un
contorno rojo de 2 px (`ACENTO_CLARO`) por encima del control, para que se vea con teclado.

## Tipografía

Fuente: `assets/fonts/TT Interphases Pro Trial DemiBold.ttf` (también `gui/theme/custom_font`),
tamaño base 16. Tamaños: `TituloPortada` 60, `Titulo` 30, `Subtitulo` 22, `Encabezado` 18,
texto 16, `TextoPequeno` 14. La consola del juego usa una monoespaciada del sistema (`Consola`).

## Controles cubiertos por el tema

Button, MenuButton, OptionButton (y su PopupMenu), CheckBox, CheckButton (iconos propios: casilla
roja, interruptor), ColorPickerButton, LinkButton, LineEdit, TextEdit, CodeEdit, SpinBox (flechas
propias), ItemList, Tree, TabBar, TabContainer, ScrollContainer, H/VScrollBar (finas, sin flechas),
H/VSlider, ProgressBar, H/VSeparator, SplitContainer, Panel, PanelContainer, Label, RichTextLabel,
Window/AcceptDialog/ConfirmationDialog/FileDialog, PopupMenu, PopupPanel, TooltipPanel/TooltipLabel,
MenuBar. Cada uno con normal / hover / pulsado / foco / desactivado.

Bases: `Panel` es una tarjeta (fondo `#0d0f11`, borde 2 px, radio 8), `PanelContainer` una tarjeta
fina; `TabBar` son las pestañas grandes con subrayado rojo (barra superior y Maps); `TabContainer`
lleva pestañas pequeñas con línea roja y panel de tarjeta.

## Variantes

Nombres en `NovaEstilo` (constantes) y en `NovaEstilo.VARIANTES` (con su tipo base; la prueba
comprueba que existen todas y que no hay otras sin declarar).

| Variante | Base | Para qué |
|---|---|---|
| `BotonPrimario` | Button | la acción principal de la pantalla (Run, Guardar, Importar, Ejecutar escena) |
| `BotonSecundario` | Button | alternativa a la principal, con borde rojo (New project, Cancel) |
| `BotonPeligro` | Button | acciones destructivas o de parar (el Stop del botón Run) |
| `BotonPlano` | Button | botones sin caja (plegar la consola, Limpiar); sustituye a `flat = true` |
| `BotonIcono` | Button | botones cuadrados de icono (+, papelera, nueva capa) |
| `BotonTarjeta` | Button | tarjetas pulsables (proyectos recientes, layouts, mapas) |
| `TituloPortada` | Label | el «Pokémon Nova» de la pantalla de inicio |
| `Titulo` | Label | título de panel (Regions, Layouts, Maps, Map properties) |
| `Subtitulo` | Label | título de herramienta o sección (Importar recursos, Region Properties) |
| `Encabezado` | Label | encabezado pequeño (Locations, ruta de la escena elegida) |
| `TextoSecundario` | Label | ayudas, rutas, etiquetas de formulario |
| `TextoPequeno` | Label | notas y pies (14, gris) |
| `TextoEstado` | Label | estado de una operación (azul) |
| `TextoError` / `TextoExito` / `TextoAviso` | Label | mensajes (`NovaEstilo.marcar_mensaje(label, es_aviso)`) |
| `PanelTarjeta` | PanelContainer | tarjeta con más margen |
| `PanelHundido` | PanelContainer | zona hundida (visor, consola) |
| `PanelTransparente` | PanelContainer | contenedor sin fondo |
| `BarraHerramientas` | PanelContainer | fondo de una barra de herramientas |
| `BarraSuperior` | Panel | la barra de arriba de Tool.tscn (borde inferior) |
| `ZonaSoltar` | PanelContainer | zona para soltar archivos (Recursos) |
| `CampoTexto` | LineEdit | campo de formulario grande (nombre de región, buscar mapas) |
| `ListaGrande` | ItemList | listas grandes de Regions (fila elegida en rojo, letra 20) |
| `PestanasSeccion` | TabBar | pestañas pequeñas dentro de una herramienta |
| `Consola` | TextEdit | salida del juego (monoespaciada, fondo hundido) |

En una escena: en el inspector, *Theme > Type Variation* (escribe el nombre). Por código:
`boton.theme_type_variation = NovaEstilo.BOTON_PRIMARIO`.

## Componentes (`main/components/`)

- `NovaEstilo` (`nova_estilo.gd`): paleta, tamaños, nombres de variantes y atajos
  `NovaEstilo.etiqueta(texto, variante)`, `NovaEstilo.boton(texto, variante)`,
  `NovaEstilo.marcar_mensaje(label, aviso)`.
- `NovaBarraHerramientas` (`barra_herramientas.gd`): panel `BarraHerramientas` con una fila que salta
  de línea; `barra.boton(texto, ayuda, al_pulsar, variante)`, `barra.separador()`, `barra.fila`.
  La usa la barra del editor de layouts.
- `NovaFilaCampo` (`fila_campo.gd`): fila «etiqueta + control» de formulario, con la etiqueta
  alineada: `form.add_child(NovaFilaCampo.crear("Nombre", LineEdit.new()))`. La usa el formulario
  de Maps.
- `muestrario.gd`: un ejemplo de cada control y variante (lo usan las capturas y la prueba).

## Cómo añadir una pantalla o pestaña con estilo

1. No pongas `theme` en ningún nodo: el tema global ya se aplica. Para el fondo de una pantalla
   completa usa un `ColorRect` con `NovaEstilo.FONDO` (como Main.tscn y Tool.tscn).
2. Títulos y textos con variantes (`Titulo`, `Subtitulo`, `TextoSecundario`…), no con
   `theme_override_font_sizes` ni `modulate`.
3. Una sola acción principal por pantalla con `BotonPrimario`; lo destructivo con `BotonPeligro`;
   los botones de icono con `BotonIcono`. Nada de `flat = true`: usa `BotonPlano`.
4. Agrupa con `PanelContainer` (o `PanelTarjeta`) y las barras con `NovaBarraHerramientas`; los
   formularios con `NovaFilaCampo`.
5. Overrides solo para lo que depende de **datos** (color de cada lado en combate, barras de PS,
   celdas por tipo, recortes de imagen) o para espaciados de contenedores (`separation`, márgenes).
6. Si hace falta un estilo nuevo, añade la variante en `build_nova_theme.gd` y su nombre en
   `NovaEstilo` (constante y `VARIANTES`), regenera el tema y documenta aquí para qué sirve.
7. Si es una pestaña nueva, entra sola en `tests/test_nova_theme.gd` (recorre todas las de
   `Tool.tscn`); míralo también en las capturas (`tools/ui/capture_nova_ui.tscn`).

## Qué se migró (de los `themes/*.tres` a variantes)

| Antes | Ahora |
|---|---|
| `primary_button.tres` | `BotonPrimario` |
| `secondary_button.tres` | `BotonSecundario` |
| `button_ui.tres` | `BotonIcono` |
| `input_ui.tres` | `CampoTexto` (LineEdit); base en SpinBox |
| `panel_primary.tres` | base de `Panel`, `AcceptDialog`, `PopupMenu` |
| `tab_bar.tres` y el tema de pestañas de MapTool | base de `TabBar` |
| `list_ui.tres`, `list_ui_b.tres` | `ListaGrande` |
| `title_ui.tres`, `title_alternative_ui.tres` | `Subtitulo`, `Encabezado` |
| `sub_title_ui.tres` | `TextoSecundario` / `TextoPequeno` |
| temas incrustados de las tarjetas (proyectos, layouts, mapas) | `BotonTarjeta` |
| `theme_override_font_sizes` 60/32/22-26/18-20 en etiquetas | `TituloPortada`/`Titulo`/`Subtitulo`/`Encabezado` |
| `modulate` y colores sueltos en etiquetas creadas por código | `TextoSecundario`, `TextoEstado`, `TextoError`… |
| StyleBox suelto de la barra superior, la zona de soltar y el buscador del Battle Lab | `BarraSuperior`, `ZonaSoltar`, base de `PopupPanel` |

Quedan overrides a propósito: el color de cada lado en Battle Lab / Battle Sim, el relleno de las
barras de PS según la vida, las celdas de la tabla de tipos (Battle Test), los recortes de la
miniatura de los proyectos y el cajón de «New Project» (fondo con sombra).
