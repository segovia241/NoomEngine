# Ficha del Pokémon (Summary)

La ficha del Pokémon (`SummaryScreen`, `scripts/ui/summary/summary_screen.gd`) usa los gráficos de la
de Pokémon Black 2 / White 2 (overlay 207 de pokebw2: `src/ov207/p_sta_*.c`; `res/graphics/p_status` y
los iconos comunes de `res/graphics/app_menu_common`) con una disposición propia de cuatro páginas, a
640 × 360 (un píxel de la imagen por píxel del juego). Se abre con **DATOS** en la lista del equipo
(`PartyScreen`) o desde código.

## Disposición
- **La columna del equipo** (`SummaryPartyColumn`: los iconos de los seis, clic para ver otro) está
  **quitada de momento**: el contenido va a todo el ancho (624 × 320). La escena del componente sigue
  ahí; `SummaryScreen` la usa si la escena trae un nodo `%Equipo` (en `build_summary_scenes.gd`,
  `_pantalla()`, cómo volver a ponerla).
- **Arriba: el paginador** (`SummaryPageDots`): un cuadrito 1:1 por página en su orden; el de la
  actual, relleno en cian. No hay pestañas con nombre ni título en el lateral.
- **El marco blanco** a la derecha (572 × 320 por página) con la cabecera y la página.

## Dos estados
- **Vista general**: L / R cambian de página (solo L / R), arriba / abajo de Pokémon (saltándose los
  Huevos), B cierra. A **entra en la página** si tiene algo con lo que interactuar. X, Y y Select son
  de cada página.
- **Dentro de la página**: los botones son de la página; B vuelve a la vista general. Así, por
  ejemplo, abajo en Movimientos cambia de Pokémon en la vista general y solo elige movimiento dentro.

Las ayudas de abajo cambian con el estado (A si se puede entrar, los de la página y B). L / R y Select
funcionan pero **no se enseñan** (`SummaryScreen.botones_ocultos`: L, R, SELECT).

| Página | Qué enseña | Vista general | Dentro (A) |
|---|---|---|---|
| 1 Información | a la izquierda: especie y número, tipos, PS con su barra, habilidad, naturaleza, teratipo, nivel Dinamax, factor Gigamax. A la derecha, el Pokémon y, en su mismo espacio, las seis marcas **en columna** arriba a la izquierda (pequeñas, como en B2W2) y el **objeto con su icono de B2W2** y su nombre abajo | Select (o clic sobre el Pokémon): grito | editar las marcas: arriba / abajo (o izquierda / derecha), A cambia |
| 2 Estadísticas | el hexágono con el valor de cada estadística (la que sube la naturaleza en rojo, la que baja en azul; con los IVs, la valoración del Juez), el Pokémon, la experiencia con su barra. Sin lista aparte ni naturaleza ni carácter (están en otras páginas) | Select: estadísticas / IVs (Juez) / EVs | — |
| 3 Movimientos | las cuatro casillas arriba en dos columnas (1 y 2, 3 y 4: tipo, nombre, PP); debajo, a lo ancho, el detalle del elegido: icono del Pokémon, tipo, categoría (solo su icono), potencia, precisión y PP a la izquierda, su descripción a la derecha | — | arriba / abajo eligen en orden, izquierda / derecha cambian de columna, X reordena, A acción propia |
| 4 Origen | la «memoria del entrenador» de B2W2 (`PStaInfo_PrintMemo`, `p_sta_info.c`; `memo.txt`): arriba el entrenador original (nombre, ID; su sprite solo si lo da el proveedor); debajo, en el orden de B2W2, naturaleza, encuentro (fecha, lugar, nivel; si nació de un Huevo, dónde y cuándo se obtuvo y dónde y cuándo eclosionó, sin nivel) y carácter (la característica); el Pokémon a la izquierda. Sin Ball (está en la cabecera), idioma, juego ni región | — | — (no se entra: sin «Elegir») |

En todas, la cabecera (Ball, nombre, sexo, nivel, número) lleva la **estrella roja de B2W2** si el
Pokémon es variocolor (`graphics/ui/resumen/variocolor.png`), y el sprite se ve **a la escala del
combate en todas las páginas y para todas las especies** (×2, como B2W2: `p_sta_sub.c` los pone todos a
tamaño fijo), así que Charizard se ve más grande que Eevee. Se apoya en su suelo, el origen de MCSS
(`SpeciesSprites.ground_point`: los voladores flotan), centrado en horizontal por lo que ocupa
(`SummaryArt.suelo`); lo que no quepa en el recuadro se recorta. Los recuadros miden al menos 180 × 202
para que quepan los grandes. Lleva **la sombra del combate** (`SpeciesShadow` como la del rival, algo más alta para que se vea:
`SummaryArt.sombra_*`). Repintar el mismo Pokémon (p. ej. Select en Estadísticas) no reinicia su animación. Sin «Vista» (voltear / ampliar), sin fondo rayado, y **un clic sobre el Pokémon suena su grito**.

**Estado y Pokérus en la cabecera**, como en la ficha de B2W2 (`PStaSub_CreateActors` / `PStaSub_Load`,
`src/ov207/p_sta_sub.c`; `SummaryHeader.clave_estado` y `mostrar_estado`):
- Tras el nivel, el **icono del problema de estado** (`graphics/ui/resumen/estados/<clave>.png`): paralizado
  (`par`), dormido (`slp`), envenenado (`psn`), gravemente envenenado (`tox`, su icono de B2W2, la secuencia 7),
  quemado (`brn`), congelado (`frz`) y **debilitado** (`fnt`) si no le quedan PS (lo primero que mira
  `AppMenuCommon_GetStatusIcon`). En B2W2 va a la derecha del nivel (`statusSetup` 241, 31).
- Si no tiene estado y **tiene el Pokérus ahora** (quedan días: `doesPokerusHaveDuration`), en ese sitio la
  etiqueta **«PKRS»** (`pokerus.png`; el `pokerusIcon` de B2W2, 236, 26). Con estado, gana el estado (como B2W2).
- Si **ya pasó el Pokérus** (cepa sin días: `doesPokeHavePokerus`), la **carita** (`pokerus_curado.png`, la
  secuencia 13 de las marcas, `PSTA_SUB_ICON_POKERUS`) tras el nombre y la estrella del variocolor (en B2W2
  van juntas: estrella en x 152 y carita en 160, bajo el Pokémon).
- Los Huevos no enseñan nada.

Los iconos de los objetos (`graphics/items/<id>.png`, los que usa `GameItem.get_icon`) son los de B2W2:
`python3 tools/extract/extract_bw2.py objetos --destino _templates/project_base` (`tools/extract/bw2_items.py`,
con la tabla de dibujo y paleta de cada objeto de `pml_item.c`). Teclas nuevas de `RpgInput`: **L / R**
(Q / E, gatillos) y **X / Y** (F / G, botones X / Y del mando).

## Escenas (todo personalizable)
Cada componente es su escena en `scenes/ui/summary/`, con sus colores, textos y tamaños como exports
(y `@tool`: se ven en el editor):

| Escena | Script | Qué es |
|---|---|---|
| `summary_screen.tscn` | `SummaryScreen` | La pantalla: fondo de color liso (`%Fondo`, `SummaryScreen.color_fondo`; se puede cambiar por una imagen en la escena; tapa lo de detrás, también la lista del equipo), paginador, marco, página y ayudas de los botones |
| `summary_page_info/stats/moves/origin.tscn` | `SummaryPage*` | Las páginas, con sus componentes colocados (nombres únicos `%...`) |
| `summary_panel.tscn` | `SummaryPanel` | Panel de esquinas cortadas en diagonal, con cabecera oscura opcional |
| `summary_row.tscn` | `SummaryRow` | Fila nombre / valor con línea (o con el nombre en franja oscura) |
| `summary_header.tscn` | `SummaryHeader` | Ball, nombre, estrella del variocolor, sexo, nivel y número |
| `summary_type_badge.tscn` | `SummaryTypeBadge` | Etiqueta de tipo o de categoría (gráficos de B2W2; hada y astral dibujados) |
| `summary_bar.tscn` | `SummaryBar` | Barra de PS (verde / amarilla / roja), de experiencia o de segmentos (Dinamax) |
| `summary_art.tscn` | `SummaryArt` | El Pokémon animado con la sombra del combate (sin fondo); clic sobre él = grito; voltear, ampliar |
| `summary_hexagon.tscn` | `SummaryHexagon` | Gráfico de N lados (estadísticas, IVs, EVs) |
| `summary_markings.tscn` | `SummaryMarkings` | Las seis marcas, editables (en fila o en columna: `vertical`) |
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

## Aprender y olvidar movimientos (modo olvidar)
Al aprender un movimiento con cuatro, B2W2 abre la ficha en el modo `PSTATUS_MODE_FORGET_MOVE`
(`src/ov207/p_sta_skill.c`, `PStaSkill_HandleForgetKeys`). Aquí es la opción `"olvidar"`:

```gdscript
var ficha := SummaryScreen.open_overlay(self, [pokemon], 0, {"olvidar": "surf"})
var indice: int = await ficha.olvido_elegido   # el que se olvida (0-3) o -1 (ninguno)
```
- Solo la página de movimientos, sin paginador ni cambiar de Pokémon, y ya dentro de ella. Las
  cuatro casillas se hacen más bajas (`olvidar_alto_casilla`, `olvidar_filas`) y debajo aparece la
  quinta, `%MovNuevo`, con el movimiento nuevo; el detalle baja (`olvidar_y_detalle`).
- El cursor empieza en el nuevo (`PLATE_NEW`). Arriba / abajo recorren 1, 2, 3, 4 y el nuevo;
  izquierda / derecha cambian de columna. A sobre uno de los cuatro lo **marca** (borde verde) y el
  cursor pasa al nuevo, con la ayuda «A: Olvidar»; A otra vez lo olvida y B quita la marca. A sobre
  el nuevo, o B sin marca, es «ninguno» (-1).
- Los de **MO** (`GameItem.es_movimiento_mo`: los que enseñan los objetos `hm*`) no se pueden elegir:
  «Los movimientos de MO no se pueden olvidar ahora.» en el detalle. `{"olvidar_mo": true}` los
  deja (`PSTATUS_MODE_FORGET_HM`). Acción de la página: `&"mov_olvidar"` (el índice o -1).
- `"capa"`: la capa del `CanvasLayer` de la ficha (31 por defecto).

**La secuencia entera** (`AprenderMovimiento`, `scripts/system/aprender_movimiento.gd`; la de
`BattleClient_LearnMoveSeq` de `ov167/btl_client.c` con los textos de `move_learning.txt`):

| Con hueco | «¡X aprendió Y!» |
|---|---|
| Con cuatro | «X quiere aprender Y.» «Pero X ya conoce cuatro movimientos.» «¿Quieres que olvide uno para aprender Y?» Sí / No |
| Sí | la ficha en modo olvidar; elegido: «1, 2 y... ... ...», el ¡Puf! (`SEQ_SE_KON`, `audio/sfx/ui/olvidar_puf.ogg` de `tools/rpg/build_aprender_sonidos.py`), «¡Puf! X olvidó Z.», «Y...», «¡X aprendió Y!»; ninguno: vuelve a preguntar |
| No | «¿Dejar de aprender Y?» Sí: «X no aprendió Y.»; No: vuelve a preguntar |

```gdscript
# Corrutina: true si lo aprendió. Cada pantalla pone cómo se ven los mensajes.
var ok: bool = await AprenderMovimiento.aprender(self, pokemon, "surf", {
	"decir": func(t): await mi_mensaje(t),            # vuelve cuando se ha leído
	"preguntar": func(t) -> bool: return await mi_si_no(t),
	"aprendido": func(t): ...,                        # opcional (con su fanfarria)
	"elegir": func(p, mv) -> int: ...,                # opcional (por defecto, la ficha en modo olvidar)
	"olvidar_mo": false,                              # opcional
})
var hechos := await AprenderMovimiento.aprender_varios(self, pokemon, ["ember", "smokescreen"], ui)
```
Ayudas: `AprenderMovimiento.si_no(host)` (Sí / No con la caja de los scripts leyendo los botones),
`esperar(func(fin): pantalla_con_callback(fin))` (para pantallas que avisan con un Callable),
`elegir_con_ficha(host, pokemon, mv)`; los textos se cambian en `AprenderMovimiento.textos`.
La usan: la subida de nivel del combate (`BattleScene._ui_aprender`), la mochila (MT con cuatro y
`r["aprender"]` de los caramelos: `BagScreen._ui_aprender`), la escena de evolución
(`result["aprender"]` de `Evolutions.evolve`) y el tutor de los scripts (`teachmove`,
`AprenderMovimiento.open_for_script`, registrado en `map_test.gd` como pantalla «teachmove»).
Prueba: `tests/test_olvidar_movimiento.gd`.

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
Acciones: `info_marcas`, `info_grito`, `marcas_cambiadas`, `stats_vista`,
`mov_elegido`, `mov_reordenar`, `mov_cambiados`. Claves del proveedor:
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
`ribbons` y `title`, `dynamax_level`, `alpha` y `contest`. Y el **Pokérus** (`pokerus`), un byte como
`PKM_PARAM_POKERUS` de B2W2 (`src/system/pokerus.c`): la cepa en el nibble alto y los días que le quedan en
el bajo (0 = nunca lo tuvo; cepa con días = lo tiene; cepa sin días = ya lo pasó). `dar_pokerus(cepa, dias
:= -1)` (con -1, los días de B2W2: cepa mód. 4 + 1; cepa 0 lo quita), `pokerus_cepa()`, `pokerus_dias()`,
`pokerus_activo()`, `pokerus_curado()` y `pokerus_pasar_dias(n)` (`pokerusDecay`). Aún no se contagia ni
se pasan los días solos (`pokerusHandler`, `pokerusSpread`) ni dobla los EVs.

**DEBUG (F6) > Pokémon > Pokérus**: elige un Pokémon en la lista del equipo, pon la cepa (1-15; al
cambiarla se ponen los días de B2W2) y los días (0 = ya pasado) y pulsa «Dar Pokérus»; cepa 0 se lo
quita. La lista del equipo del menú enseña «PKRS cepa/días» o «PKRS ya pasado». Para guardarlo, DEBUG >
Partida > Guardar. `PlayerData.marcar_origen` pone el
entrenador, el sitio (el último cartel), el nivel y la fecha al recibirlo; `PlayerData.trainer_id` es
el ID del jugador.

## Gráficos (`tools/rpg/build_bw2_resumen.py`)
En `graphics/ui/resumen/`: `fondo.png` (p_status 072.nscr), `tipos/` (app_menu_common 034-050),
`concursos/` (051-055), `categorias/` (056-058), `balls/` (112 + ball, por id de Nova), `marcas/`
(144, encendidas y apagadas), `estados/` (012.png, 015.ncer, 018.nanr, 011.pal; secuencias
`APP_STATUS_ICON_*`), `pokerus.png` («PKRS»: 154.png, 159.ncer, 162.nanr, 153.pal), `pokerus_curado.png` (la carita:
secuencia 13 de las marcas), `cintas/` (p_status 018-063 con la paleta
de cada una, y `cintas.json`; ahora sin uso en la ficha), `variocolor.png` (la estrella roja). Y
`data/resumen/textos_bw2.json`: las
descripciones de movimientos y habilidades de pokebw2 (en inglés: es la versión americana).

## Qué falta
- Los textos de B2W2 (descripciones de movimientos y habilidades) están en inglés.
- El modelo 3D del Pokémon (es su sprite animado) y el sprite del entrenador original (proveedor).

Pruebas: `tests/test_summary_screen.gd` (también el estado y el Pokérus de la cabecera y el modelo del Pokérus) y `tests/test_debug_battle.gd` (la opción del Pokérus del menú DEBUG).
