# Ficha del Pokémon (Summary)

La ficha del Pokémon (`SummaryScreen`, `scripts/ui/summary/summary_screen.gd`) usa los gráficos de la
de Pokémon Black 2 / White 2 (overlay 207 de pokebw2: `src/ov207/p_sta_*.c`; `res/graphics/p_status` y
los iconos comunes de `res/graphics/app_menu_common`) con una disposición propia de cuatro páginas, a
640 × 360 (un píxel de la imagen por píxel del juego). Se abre con **DATOS** en la lista del equipo
(`PartyScreen`) o desde código.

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
| 3 Movimientos | las cuatro casillas (tipo, nombre, PP); del elegido tipo, categoría, potencia, precisión, PP y su descripción; el icono del Pokémon | — | arriba / abajo eligen, X reordena, A acción propia |
| 4 Origen | entrenador original (nombre, ID, idioma, sprite), encuentro (lugar, fecha, nivel, Ball, juego, región) y Huevo | — | arriba / abajo eligen apartado, A acción propia |

En todas, la cabecera (Ball, nombre, sexo, nivel, número) lleva la **estrella roja de B2W2** si el
Pokémon es variocolor (`graphics/ui/resumen/variocolor.png`), y el sprite se ve **del mismo tamaño en
todas las páginas** (`SummaryArt.caja_referencia`, 112 × 112). Teclas nuevas de `RpgInput`: **L / R**
(Q / E, gatillos) y **X / Y** (F / G, botones X / Y del mando).

## Escenas (todo personalizable)
Cada componente es su escena en `scenes/ui/summary/`, con sus colores, textos y tamaños como exports
(y `@tool`: se ven en el editor):

| Escena | Script | Qué es |
|---|---|---|
| `summary_screen.tscn` | `SummaryScreen` | La pantalla: fondo con paralaje (la cuadrícula de p_status 072), lateral con las páginas, marco, página y ayudas de los botones |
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
| `summary_tabs.tscn` | `SummaryTabs` | Pestañas (el lateral) |
| `summary_page_dots.tscn`, `summary_button_hints.tscn` | | Puntos de página y ayudas de los botones |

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
