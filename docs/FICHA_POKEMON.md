# Ficha del Pokémon (Summary)

La ficha del Pokémon (`SummaryScreen`, `scripts/ui/summary/summary_screen.gd`) usa los gráficos de la
de Pokémon Black 2 / White 2 (overlay 207 de pokebw2: `src/ov207/p_sta_*.c`; `res/graphics/p_status` y
los iconos comunes de `res/graphics/app_menu_common`) con una disposición propia de cuatro páginas, a
640 × 360 (un píxel de la imagen por píxel del juego). Se abre con **DATOS** en la lista del equipo
(`PartyScreen`) o desde código.

## Disposición
- **Izquierda: la columna del equipo** (`SummaryPartyColumn`): seis casillas en vertical con el icono
  de cada especie (a 1:1, recortado a la casilla); la del Pokémon que se ve, en cian y con el icono
  moviéndose; las vacías, apagadas; los debilitados, oscurecidos. **Con el ratón, un clic** en una
  casilla enseña ese Pokémon (`SummaryScreen.ir_a_pokemon`; los Huevos no).
- **Arriba: el paginador** (`SummaryPageDots`): un cuadrito 1:1 por página en su orden; el de la
  actual, relleno en cian. No hay pestañas con nombre ni título en el lateral.
- **El marco blanco** a la derecha (572 × 320 por página) con la cabecera y la página.

## Dos estados
- **Vista general**: L / R cambian de página (solo L / R), arriba / abajo de Pokémon (saltándose los
  Huevos), B cierra. A **entra en la página** si tiene algo con lo que interactuar. X, Y y Select son
  de cada página.
- **Dentro de la página**: los botones son de la página; B vuelve a la vista general. Así, por
  ejemplo, abajo en Movimientos cambia de Pokémon en la vista general y solo elige movimiento dentro.

Las ayudas de abajo cambian con el estado (L / R, A si se puede entrar, los de la página y B).

| Página | Qué enseña | Vista general | Dentro (A) |
|---|---|---|---|
| 1 Información | especie y número, tipos, PS con su barra, habilidad, objeto (con icono), naturaleza, característica, teratipo, nivel Dinamax, factor Gigamax; las seis marcas (pequeñas, como en B2W2); el Pokémon | X detalles de habilidad y objeto, Y vista (volteado, ampliado), Select grito | editar las marcas: izquierda / derecha, A cambia |
| 2 Estadísticas | hexágono y lista (la que sube la naturaleza en rojo, la que baja en azul), naturaleza, característica, experiencia con su barra | Select: estadísticas / IVs (Juez) / EVs | — |
| 3 Movimientos | las cuatro casillas arriba en dos columnas (1 y 2, 3 y 4: tipo, nombre, PP); debajo, a lo ancho, el detalle del elegido: icono del Pokémon, tipo, categoría, potencia, precisión y PP a la izquierda, su descripción a la derecha | — | arriba / abajo eligen en orden, izquierda / derecha cambian de columna, X reordena, A acción propia |
| 4 Origen | entrenador original (nombre, ID, idioma, sprite), encuentro (lugar, fecha, nivel, Ball, juego, región) y Huevo | — | arriba / abajo eligen apartado, A acción propia |

En todas, la cabecera (Ball, nombre, sexo, nivel, número) lleva la **estrella roja de B2W2** si el
Pokémon es variocolor (`graphics/ui/resumen/variocolor.png`), y el sprite se ve **a la escala del
combate en todas las páginas y para todas las especies** (×2, como B2W2: `p_sta_sub.c` los pone todos a
tamaño fijo), así que Charizard se ve más grande que Eevee. Se apoya en su suelo, el origen de MCSS
(`SpeciesSprites.ground_point`: los voladores flotan), centrado en horizontal por lo que ocupa
(`SummaryArt.suelo`); lo que no quepa en el recuadro se recorta. Los recuadros miden al menos 180 × 202
para que quepan los grandes. Teclas nuevas de `RpgInput`: **L / R**
(Q / E, gatillos) y **X / Y** (F / G, botones X / Y del mando).

## Escenas (todo personalizable)
Cada componente es su escena en `scenes/ui/summary/`, con sus colores, textos y tamaños como exports
(y `@tool`: se ven en el editor):

| Escena | Script | Qué es |
|---|---|---|
| `summary_screen.tscn` | `SummaryScreen` | La pantalla: fondo con paralaje (la cuadrícula de p_status 072), columna del equipo, paginador, marco, página y ayudas de los botones |
| `summary_page_info/stats/moves/origin.tscn` | `SummaryPage*` | Las páginas, con sus componentes colocados (nombres únicos `%...`) |
| `summary_panel.tscn` | `SummaryPanel` | Panel de esquinas cortadas en diagonal, con cabecera oscura opcional |
| `summary_row.tscn` | `SummaryRow` | Fila nombre / valor con línea (o con el nombre en franja oscura) |
| `summary_header.tscn` | `SummaryHeader` | Ball, nombre, estrella del variocolor, sexo, nivel y número |
| `summary_type_badge.tscn` | `SummaryTypeBadge` | Etiqueta de tipo o de categoría (gráficos de B2W2; hada y astral dibujados) |
| `summary_bar.tscn` | `SummaryBar` | Barra de PS (verde / amarilla / roja), de experiencia o de segmentos (Dinamax) |
| `summary_art.tscn` | `SummaryArt` | El Pokémon animado sobre rayas; voltear, ampliar, grito |
| `summary_hexagon.tscn` | `SummaryHexagon` | Gráfico de N lados (estadísticas, IVs, EVs) |
| `summary_markings.tscn` | `SummaryMarkings` | Las seis marcas, editables |
| `summary_move_slot.tscn` | `SummaryMoveSlot` | Casilla de un movimiento (borde que late, flechas, marcada al reordenar) |
| `summary_party_column.tscn` | `SummaryPartyColumn` | La columna del equipo (iconos, el actual resaltado, clic: señal `elegido`) |
| `summary_page_dots.tscn` | `SummaryPageDots` | El paginador: cuadritos 1:1, el de la página actual relleno |
| `summary_tabs.tscn` | `SummaryTabs` | Pestañas (para páginas propias; la ficha de Nova no las usa) |
| `summary_button_hints.tscn` | `SummaryButtonHints` | Ayudas de los botones |

`SummaryStyle` tiene la paleta y crea las etiquetas con la fuente de B2W2 (`fuente_bw2`) y su material
(`texto_bw2.gdshader`). `SummaryData`: naturalezas en español y sus efectos, característica, Juez,
descripciones (de `data/resumen/textos_bw2.json`), objetivos, efectos añadidos, cintas.

Las escenas las generó `tools/ui/build_summary_scenes.gd` (con `build_summary_scenes_runner.gd`, en un
proyecto temporal); ahora se editan a mano o en el editor (volver a generarlas pierde los cambios).

## Callbacks
```gdscript
var ficha := SummaryScreen.open_overlay(self, PlayerData.current.party, 0, {
	"acciones": {
		# Cada acción de una página: devolver true para no hacer lo de por defecto.
		&"mov_elegido": func(pagina, id, indice): abrir_recordador(indice); return true,
	},
	# Datos que el Pokémon no tiene (null = lo de por defecto).
	"proveedor_datos": func(p, clave): return "Le gusta correr." if clave == &"caracteristica" else null,
	"perfil": load("res://data/resumen/perfil_nova.tres"),   # teratipo, Dinamax, Gigamax
	"con_fundidos": true,
})
ficha.closed.connect(...)
ficha.pagina_cambiada.connect(func(i): ...)
ficha.pokemon_cambiado.connect(func(i): ...)
ficha.interaccion_cambiada.connect(func(dentro): ...)
ficha.accion.connect(func(pagina, id, datos): ...)
```
Acciones: `info_marcas`, `info_detalles`, `info_vista`, `info_grito`, `marcas_cambiadas`, `stats_vista`,
`mov_elegido`, `mov_reordenar`, `mov_cambiados`, `origen_apartado`. Claves del proveedor:
`caracteristica`, `descripcion_movimiento`, `sprite_entrenador`.

Páginas propias: una escena cuyo script extienda `SummaryPage` (`_mostrar(p)`, `puede_interactuar()`,
`empezar_interaccion()` / `terminar_interaccion()`, `entrada(nuevas)` dentro de la página,
`entrada_general(nuevas)` en la vista general, `titulo`, `botones`, `botones_interaccion`,
`texto_entrar`) en `SummaryScreen.paginas`. El perfil (`SummaryProfile`) dice qué mecánicas se
enseñan según el juego (teratipo, nivel Dinamax, factor Gigamax).

En la lista del equipo, `PartyScreen.abrir_ficha` (true) y `PartyScreen.opciones_ficha` (las de arriba).

## Datos nuevos del Pokémon
`PartyPokemon` guarda ahora (y los guarda la partida): entrenador original (`ot_name`, `ot_id`,
`ot_gender`, `language`), encuentro (`met_location`, `met_level`, `met_date`, `origin_game`,
`origin_region`), Huevo (`egg_location`, `egg_date`), `personality` (la característica), `markings`,
`ribbons` y `title`, `dynamax_level`, `alpha` y `contest`. `PlayerData.marcar_origen` pone el
entrenador, el sitio (el último cartel), el nivel y la fecha al recibirlo; `PlayerData.trainer_id` es
el ID del jugador.

## Gráficos (`tools/rpg/build_bw2_resumen.py`)
En `graphics/ui/resumen/`: `fondo.png` (p_status 072.nscr), `tipos/` (app_menu_common 034-050),
`concursos/` (051-055), `categorias/` (056-058), `balls/` (112 + ball, por id de Nova), `marcas/`
(144, encendidas y apagadas), `estados/` (012, con el Pokérus), `cintas/` (p_status 018-063 con la paleta
de cada una, y `cintas.json`; ahora sin uso en la ficha), `variocolor.png` (la estrella roja). Y
`data/resumen/textos_bw2.json`: las
descripciones de movimientos y habilidades de pokebw2 (en inglés: es la versión americana).

## Qué falta
- Los textos de B2W2 (descripciones de movimientos y habilidades) están en inglés.
- El modelo 3D del Pokémon (es su sprite animado) y el sprite del entrenador original (proveedor).

Prueba: `tests/test_summary_screen.gd`.
