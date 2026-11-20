# Pantalla de escribir nombres (overlay 280 de B2W2)

Cómo se porteó la pantalla de nombres de B2W2 (`NameInputScreen`, uso en
[`docs/NAME_INPUT.md`](../NAME_INPUT.md)) y cómo cambiarla.

## Dónde está en pokebw2

| Archivo | Qué hay |
|---|---|
| `src/ov280/name_input.c` | Toda la pantalla: casilla del nombre (`NameBox_*`), teclados (`KeyLayout_*`, `AlphaLayout_*`, `QwertyLayout_*`, `Keyboard_*`), cursor que parpadea (`KeyHighlight_*`), icono (`NameEntryIcon_*`), mensajes y la tarea (`NameEntryTask_Input`: qué hace cada resultado y qué sonido suena) |
| `src/ov280/name_input_graphic.c` | Las 8 capas de fondo y los sprites: la pantalla principal (táctil, abajo) tiene BG0 fondo, BG1 teclas, BG2 marco y pestañas, BG3 letras; la de arriba BG4 ventana del mensaje y BG5 fondo |
| `src/ov280/name_input_data.c`, `res/name_input/name_input.json` | Los 5 teclados (3 de 13×5 y 2 QWERTY), tablas de palabras (vacías en inglés) y la de mayúscula↔minúscula (R) |
| `src/ov281/prof_word.c`, `res/name_input/profane_words.json` | `ProfWord_Check` (nombre entero, en mayúsculas, contra 7 listas) y `ProfWord_HasManyDigits` (más de 4 cifras) |
| `src/ov012/name_input_setup.c`, `include/app/name_entry.h` | Los modos (`NAME_ENTRY_PLAYER`, `_POKEMON`...), la longitud y el nombre de partida |
| `src/ov036/event_name_entry.c` | Quién la abre desde el mapa (mote de un Pokémon del equipo: 10 letras) |
| `res/text/system/name_input.txt` | Las preguntas y avisos (en inglés) |
| `res/graphics/name_input_graphic/` | Los gráficos (abajo) |

## Gráficos: de dónde sale cada uno

`NameEntry_LoadBgGraphics` carga la paleta `02.pal` en las dos pantallas, la hoja `01.png` en las
capas y las pantallas `00.nscr` (BG0), `04.nscr` (BG2) y `03.nscr` (arriba); `Keyboard_Init` lee
`05.nscr` (teclas de letras) y `10.nscr` (QWERTY) y pone la que toca en BG1. Truco de las paletas:
`KeyHighlight_Set` pone **toda** BG1 y BG2 en el banco 1 (los bancos de las `.nscr` no valen), la
tecla del cursor en el banco 2 o 3, que `KeyHighlight_BlendColor` va mezclando entre los colores del
banco 1 y los del banco 2 con un coseno, y la pestaña del teclado actual en el banco 4 (copia fija
del 2). Por eso el script saca cada capa dos veces, con el banco 1 (`*.png`) y con el 2
(`*_lit.png`): la escena dibuja la normal y encima, en el rectángulo de la tecla, la encendida con
transparencia (cos + 1) / 2.

Los sprites son `07.ncer` + `06.nanr` sobre `08.png` + `09.pal`. Se leen con
`tools/data/nitro_cells.py` de pokebw2 (sin modificarlo) y se pintan las celdas a mano: el mapeo
es 1D de 128K, así que el carácter N empieza en el tile 4N de la hoja (que es de 4 tiles de ancho).

| Salida (`graphics/ui/name_input/`) | Origen |
|---|---|
| `background.png` (320×180) | `00.nscr` banco 0, alargado (ver «Disposición») |
| `keys_alpha.png`, `_lit` | `05.nscr` bancos 1 y 2 |
| `frame_alpha.png`, `_lit`, `_blank`, `_blank_lit` | `04.nscr`; los `_blank` sin los textos en inglés de los botones |
| `keys_qwerty.png`, `_lit`, `_blank`, `_blank_lit` | `10.nscr` |
| `name_bar.png` | celdas 0-3 (secuencias `name_bar`/`name_bar2`: la casilla actual late 3,2,1,0,1,2) |
| `cursor_left.png`, `cursor_right.png` | celdas 5-7 y 8-10 (`cur_l`/`cur_r`), en lienzos de 32×32 con el origen en el centro |
| `icon_box.png` | celda 4 (`boxicon`): el icono del modo caja (`box_icon_texture`) |

Quitar los textos de los botones (`erase_labels`): dentro de cada botón (rectángulos de
`AlphaLayout_GetRect` / `QwertyLayout_GetRect`), los índices de color 1, 4 y 8 (letra, sombreado y
flecha de Enter) pasan a ser el del relleno. Así los textos se escriben con la fuente del juego en
el idioma que sea.

Los sonidos son `NAME_ENTRY_SOUNDS`: los de muestra salen con `nds_sequence.py`; `SEQ_SE_BEEP` es
del generador de onda cuadrada (PSG) de la DS, que `nds_sequence.py` no toca, así que el script lo
sintetiza leyendo su `sequence.s` (aproximado: la afinación del PSG no está comprobada).

## Disposición en 640×360

La DS tiene dos pantallas de 256×192 y el proyecto 320×180 (×2). En B2W2 la de arriba solo enseña
la pregunta, así que se usa la de abajo (`BOARD_OFFSET` = (32, −4): sus 4 primeras filas son
rejilla y la fila de pestañas acaba en y = 184) y la pregunta va en la banda de arriba. El fondo se
alarga a 320 en el script (`background()`): la placa del icono repite sus tiles del centro y la
rejilla los suyos, que son iguales en cada fila. Si cambias `OX`/`OY` del script, cambia también
`BOARD_OFFSET` del `.gd`.

## Lógica portada

- Posiciones y rectángulos de teclas: `AlphaLayout_GetKind/GetRect`, `QwertyLayout_GetKind/GetRect`
  (`kind_at`, `_rect`, en tiles de 8).
- Movimiento: `AlphaLayout_Move` y `QwertyLayout_Move` tal cual, con su memoria de columnas
  (`sDefaultKeyMemory`).
- Botones: `Keyboard_HandleKeys` (cruceta y Start) y `Keyboard_HandleButtons` (A, B, Select, R; con
  `==`, uno solo a la vez); táctil: `Keyboard_HandleTouch` (rectángulo de la tecla con los bordes
  incluidos) y el cambio táctil ↔ botones (`GCTX_HIDIsUsingTouch`).
- Resultado: `NameEntryTask_Input` (sonidos, nombre lleno → cursor a OK, OK con sus comprobaciones).
- Animaciones: `Keyboard_UpdateSlide` (7 fotogramas de salida y 7 de entrada, 48 px), parpadeo y
  destello (`sKeyBlinkStep` = 0x51E y 0x1999 por fotograma), salto del icono (`NameEntryIcon_Bounce`,
  12 px, 8 fotogramas), rayas y esquinas con las duraciones de `06.nanr`.

- Modos (`NameEntryParam.mode`, `NameEntry_GetIconType`, `NameEntry_GetPresetName`,
  `NameEntry_IsNameAcceptable`): `Mode` PLAYER, POKEMON, BOX, RIVAL y CUSTOM. Longitudes de quien
  la abre: jugador 7 (`ov162/game_start.c`), rival 7 y mote 10 (`ov036/event_name_entry.c`), caja
  8 (`ov255/box2_main.c`). Jugador y rival no aceptan vacío; el resto vacío = se cancela (el mote
  queda sin mote, la caja como estaba). Tocar el icono: la especie en el mote, el nombre de partida
  en caja y rival, nada en el jugador. El teclado recordado va por modo (`slot` de B2W2).

Longitud y sin límite (no está en B2W2, que siempre tiene `maxLength` y un máximo de 10 casillas):
`max_length` <= 0 = sin límite. Todo lo que dependía de la longitud pasa por `_has_room()` y
`_clip()` (escribir, lleno → OK, icono, texto inicial) y `uses_field()` (casillas o recuadro). El
recuadro (`_draw_field`) es un `Control` hijo del tablero con `clip_contents`, para que el texto
largo no se salga; el fundido pasó a otro `ColorRect` (`_fade_rect`) por encima de él (antes se
pintaba en el `_draw` del tablero y el recuadro quedaría encima). Las propiedades que se ven tienen
`set` que marca `_dirty`; `refresh()` vuelve a aplicar fuente, icono, recorte y recuadro.

Usos en el PC (`StorageScreen`): A en la cabecera → `rename_box()` (estado `NAMING` mientras está
abierta) y la acción `STORAGE_NICKNAME` («Mote») → `rename_pokemon()`. No hay menú del equipo
aparte en la plantilla.

Cambios a propósito:
- Vacío: B2W2 no deja aceptar un nombre de jugador vacío; aquí se devuelve `default_name` (la API
  de siempre) y solo se pide un nombre si no hay.
- Durante el deslizamiento de teclado no se admite nada (B2W2 deja cambiar otra vez de pestaña).
- El icono del jugador es su gráfico de mapa (quieto y pasos hacia abajo); en B2W2 es la textura del
  modelo 3D de campo (`NsbtxToClwk_LoadTexture`). El icono del Pokémon son los de Essentials
  (`SpeciesSprites.icon`) a 32×32.
- El último teclado se recuerda por tipo de icono mientras el juego está abierto (B2W2 lo guarda en
  la partida).

## Cambiarla

- Gráficos: `python3 tools/rpg/build_name_input_assets.py ../pokebw2` (desde un worktree, la ruta
  absoluta de pokebw2) y regenerar la plantilla.
- Comportamiento y textos: `_templates/project_base/scripts/ui/name_input/name_input_screen.gd` y
  la escena (`scenes/ui/name_input/name_input_screen.tscn`).
- Prueba: `godot --headless --path . res://tests/test_name_input.tscn` (y `test_mvp_screens`, que la
  usa en la nueva partida).
