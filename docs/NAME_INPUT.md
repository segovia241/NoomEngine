# Escribir un nombre (jugador, motes, cajas y lo que sea)

La pantalla de escribir nombres de Pokémon Black 2 / White 2 (pokebw2, overlay 280:
`src/ov280/name_input.c`), con sus gráficos y sonidos, que saca de pokebw2
`tools/rpg/build_name_input_assets.py` (proceso en
[`guia_claude/08_pantalla_nombres.md`](guia_claude/08_pantalla_nombres.md)). Sirve para el
nombre del jugador en la nueva partida, el mote de un Pokémon, el nombre de una caja del PC, el
del rival y cualquier otra cosa (pregunta, longitud, icono y texto propios), con un límite de
letras o sin límite. Funciona con botones (`RpgInput`) y con el táctil o el ratón.

## Archivos (en cada proyecto)

| Archivo | Qué es |
|---|---|
| `scenes/ui/name_input/name_input_screen.tscn` | La pantalla (`NameInputScreen`, un `CanvasLayer` en la capa 40). Todo se cambia en su inspector |
| `scripts/ui/name_input/name_input_screen.gd` | Su script |
| `graphics/ui/name_input/*.png` | Fondo, teclados (normales y encendidos, con y sin textos), rayas del nombre, esquinas del cursor |
| `audio/sfx/ui/` | `select.ogg`, `decide.ogg`, `name_input_delete.ogg`, `name_input_switch.ogg`, `name_input_accept.ogg`, `beep.ogg` |
| `data/name_input/profane_words.txt` | Las palabras que no se aceptan como nombre (las de B2W2, en 7 idiomas) |

## Modos (como B2W2)

B2W2 abre la misma pantalla con un modo (`NAME_ENTRY_*`, `include/app/name_entry.h`) que decide
la pregunta, el icono, la longitud y qué pasa si se deja vacía. Aquí son `NameInputScreen.Mode` y
sus valores salen del grupo **Modos** de la escena (se cambian ahí para todo el juego):

| Modo | Abrirla | Letras (B2W2) | Icono | Pregunta | Vacío | Tocar el icono |
|---|---|---|---|---|---|---|
| `PLAYER` | `open_player(host, por_defecto, opciones)` | `player_length` = 7 (`game_start.c`) | Gráfico de mapa del jugador | `player_prompt` | Devuelve `por_defecto`; si no hay, pide un nombre | Borra (`icon_fill_text`) |
| `POKEMON` | `open_pokemon(host, pokemon, longitud, pregunta, opciones)` | `pokemon_length` = 10 | Icono del Pokémon (y ♂/♀) | `nickname_prompt` (`%s` = especie) | `""` = sin mote | Escribe la especie (o el mote que tenía) |
| `BOX` | `open_box(host, storage, caja, opciones)` | `box_length` = 8 (`box2_main.c`) | `box_icon_texture` (`icon_box.png`) | `box_prompt` | Se queda como estaba | Vuelve al nombre con que se abrió |
| `RIVAL` | `open_rival(host, por_defecto, opciones)` | `rival_length` = 7 | `rival_graphics` (sin él, ninguno) | `rival_prompt` | Como el jugador | Vuelve al nombre con que se abrió |
| `CUSTOM` | `open_custom(host, opciones)` | `max_length` de la escena | Ninguno, o el de `"icon"` | `"prompt"` | Según `allow_empty` / `default_name` | `icon_fill_text` |

`apply_mode(modo)` pone esos valores en una pantalla ya creada; `configure(opciones)` cambia
propiedades de golpe (cualquier propiedad por su nombre, más los atajos `"prompt"`, `"length"`,
`"text"`, `"default"`, `"icon"` y `"mode"`). Las opciones van después del modo, así que mandan.
El teclado que se recuerda (`remember_page`) es uno por modo (en `CUSTOM`, por tipo de icono).

## Usarla

```gdscript
# Jugador: su icono, «¿Cómo te llamas?», 7 letras.
var nombre: String = await NameInputScreen.open_player(self, "Nova").finished

# Mote de un Pokémon del equipo: empieza con su mote; vacío = sin mote ("").
pokemon.nickname = await NameInputScreen.open_pokemon(self, pokemon).finished
# o, sin PartyPokemon: NameInputScreen.open_species(self, "eevee", "F")

# Caja del PC: con `storage`, al aceptar la renombra sola (el nombre por defecto se guarda como "").
await NameInputScreen.open_box(self, PlayerData.current.storage, 3).finished

# Rival.
var rival: String = await NameInputScreen.open_rival(self, "Matís").finished

# Lo que sea: pregunta, sin límite de letras, icono propio y texto inicial.
var s := NameInputScreen.open_custom(self, {
	"prompt": "¿Qué escribes en el cartel?",
	"length": 0,                        # 0 (o negativo) = sin límite
	"icon": preload("res://graphics/ui/sign.png"),
	"text": "Bienvenidos a ",
	"allow_empty": true,
	"max_digits": 0,                    # sin límite de números
})
var cartel: String = await s.finished

# La de siempre (la usa NewGameIntro): pregunta, longitud y nombre por defecto.
var t := NameInputScreen.open_overlay(self, "¿Cómo te llamas?", 10, "Nova")

# O crearla, cambiarla y añadirla.
var x := NameInputScreen.create()               # la escena (o el script solo si no está)
x.apply_mode(NameInputScreen.Mode.BOX)
x.max_length = 12
add_child(x)
x.title = "Otra pregunta"                       # con la pantalla abierta también se aplica
```

- `open_overlay(host, pregunta, longitud, por_defecto)` y la señal `finished(nombre)` son las de
  siempre (las usa `NewGameIntro`). `open_pokemon(host, pokemon)` y `open_species(...)` siguen
  igual; `longitud` por defecto es ahora la del modo (`MODE_LENGTH` → `pokemon_length`, 10).
- Cambiar propiedades con la pantalla abierta se aplica en el siguiente fotograma (o al momento
  con `refresh()`): longitud (recorta lo escrito), pregunta, icono, fuente, recuadro, colores y
  teclados.

## Límite de letras y sin límite

`max_length` es el número de letras, o **0 (o negativo) = sin límite** (`NameInputScreen.UNLIMITED`).

- Con límite: al llenarse no se escribe más (pita) y el cursor salta a OK, como B2W2.
- Sin límite: nunca se llena (el cursor no salta a OK) y se borra con B o BORRAR como siempre.
- Hasta `max_boxes` letras (10) se ven las **casillas con rayas** de B2W2 (`name_display` = AUTO).
- Con más letras, o sin límite, el nombre va en un **recuadro** (`name_field_rect`, por defecto
  x 98–302, y 9–33 de la pantalla de 320×180, la banda oscura de arriba): rayas por todo el ancho,
  el texto seguido (no una letra por casilla) y la raya que late detrás de la última letra. Si el
  texto no cabe, se desplaza a la izquierda para que siempre se vean el final y la raya; lo que
  sobra por la izquierda se recorta (`clip_contents`) y al principio sale `overflow_marker` («…»).
  A la derecha de la pregunta va el contador (`12/20`, o `12` sin límite; `show_length_counter`).
- `name_display` = BOXES fuerza las casillas (salvo sin límite) y SCROLL fuerza el recuadro.
- El icono y `initial_text` también se recortan a `max_length`; los números (`max_digits`) y el
  filtro de palabras miran el nombre entero, sea cual sea su longitud.
- Para las pruebas: `uses_field()`, `field_scroll()`, `field_text_rect()`, `visible_text()`
  (lo que se ve del nombre) y `length_counter()`.

## Dónde se usa

| Dónde | Cómo |
|---|---|
| Nueva partida (`NewGameIntro`) | `open_overlay` (nombre del jugador) |
| PC (`StorageScreen`): A en la cabecera de la caja | `rename_box()` → `open_box`: renombra la caja actual (B2W2: «Nombre» en el menú de la caja). Señal `box_renamed(caja, nombre)`; `allow_box_rename` lo quita |
| PC: menú de un Pokémon (de la caja o **del equipo**) > «Mote» | `rename_pokemon(dónde)` → `open_pokemon` (vacío = sin mote; no sale con huevos). Señal `pokemon_renamed(pokemon, mote)`; `allow_nickname` lo quita |

La plantilla no tiene todavía un menú del equipo aparte (Start > Pokémon), así que el mote del
equipo se cambia desde el PC, donde el equipo está al lado de la caja.
- `finished` llega tras el fundido de salida (`fade_time`, 0,25 s); la pantalla se borra sola.
- `press(botones)` y `touch(punto)` hacen un fotograma de entrada (máscaras de `RpgInput`; punto
  en la pantalla de 320×180): los usan las pruebas. `key_center(pos)`, `find_char("Ñ")`,
  `find_kind(NameInputScreen.Kind.OK)` y `to_viewport(punto)` ayudan a tocar teclas.

## Cómo se usa (igual que en B2W2)

| Entrada | Qué hace |
|---|---|
| Cruceta | Mueve el cursor; mantenida se repite. Al bajar a la fila de abajo se recuerda la columna y al subir se vuelve a ella |
| A | Pulsa la tecla del cursor |
| B | Borra la última letra |
| Select | Siguiente teclado (MAYÚSCULAS → minúsculas → símbolos → QWERTY); el cursor va a su pestaña |
| Start | Lleva el cursor a OK (no acepta: luego A) |
| R (acción `nova_r`, si el proyecto la crea) | Cambia la última letra de mayúscula a minúscula o al revés |
| Tocar / clic en una tecla | La pulsa. Con el táctil no se ve el cursor, solo el destello de la tecla; el primer botón después solo enseña el cursor |
| Tocar el icono | Salta y escribe el nombre que ofrece: en el mote, la especie; en el jugador, `icon_fill_text` (vacío = borra, como B2W2) |

- Las teclas en blanco escriben un espacio (`blank_keys_type_space`).
- Al llenar el nombre el cursor salta a OK.
- OK con el nombre vacío (o solo espacios): devuelve `default_name` si hay (o "" con
  `allow_empty`); si no, pita y escribe `message_empty` hasta el siguiente botón.
- OK con una palabra del filtro (el nombre entero, en mayúsculas): pita y no acepta (B2W2 no avisa).
- OK con más de `max_digits` números (4, como B2W2): pita y avisa (`message_digits`).
- Cambiar de teclado: las teclas suben y se desvanecen y bajan las nuevas (unos 18 fotogramas);
  mientras, no se puede escribir.
- Se abre con el último teclado usado para ese tipo de icono (`remember_page`; B2W2 lo guarda en
  la partida, aquí dura lo que dura el juego abierto; `NameInputScreen.forget_pages()` lo olvida).

## Disposición

En la DS la pregunta va en la pantalla de arriba y todo lo demás en la de abajo (táctil). En Nova
(640×360, es decir 320×180 a ×2) solo se usa la de abajo: va desplazada 32 píxeles a la derecha y
4 hacia arriba (sus 4 primeras filas son rejilla vacía), el fondo se alarga a 320 de ancho (la
placa del icono a 96) y la pregunta va en la banda de arriba, encima de las casillas del nombre.
La pantalla se dibuja a 320×180 y se amplía ×2 con filtro *nearest*; si la ventana es de otra
proporción, se centra.

## Inspector

Todo lo visual, los textos, los sonidos, los tiempos y los límites son propiedades de la escena
(`scenes/ui/name_input/name_input_screen.tscn`), y también se cambian desde código.

| Grupo | Propiedad | Por defecto | Qué es |
|---|---|---|---|
| Textos | `title` | «¿Cómo te llamas?» | La pregunta (open_* la cambian) |
| | `nickname_prompt`, `player_prompt`, `box_prompt`, `rival_prompt` | «¿Qué mote le pones a %s?»… | Pregunta de cada modo |
| | `message_empty`, `message_digits` | «Escribe un nombre.», «Como mucho, %d números.» | Avisos |
| | `use_original_labels` | no | Botones con los textos de B2W2 (en inglés, en el gráfico) |
| | `tab_labels`, `delete_label`, `ok_label`, `qwerty_*_label` | ABC, abc, !?♪, qwe; BORRAR; OK… | Textos de los botones |
| Teclados | `upper_rows`, `lower_rows`, `symbol_rows` | ver abajo | 5 filas de 13 teclas |
| | `qwerty_rows`, `qwerty_shift_rows`, `qwerty_enabled` | qwertyuiop…, sí | QWERTY (10, 9 y 8 teclas) |
| | `blank_keys_type_space` | sí | Las teclas en blanco escriben espacio |
| | `start_page`, `remember_page` | UPPER, sí | Teclado inicial y si se recuerda el último (por modo) |
| Modos | `mode` | CUSTOM | Para qué es (lo ponen open_* / apply_mode) |
| | `player_length`, `pokemon_length`, `box_length`, `rival_length` | 7, 10, 8, 7 | Letras de cada modo (0 = sin límite) |
| | `box_icon_texture` | `icon_box.png` | Icono de la caja |
| | `rival_graphics` | ninguno | Gráfico de mapa del rival |
| Nombre | `max_length` | 10 | Letras como mucho; **0 o negativo = sin límite** |
| | `default_name`, `initial_text`, `allow_empty` | "", "", no | Qué se devuelve vacío, con qué empieza, si se acepta vacío |
| | `max_digits` | 4 | Números como mucho (0 = sin límite) |
| | `profanity_filter`, `profane_words_file`, `extra_banned_words` | sí, `profane_words.txt`, [] | Filtro de palabras |
| Icono | `icon_mode` | PLAYER | PLAYER, POKEMON, CUSTOM, NONE, BOX, RIVAL |
| | `species`, `pokemon_gender`, `shiny` | | El Pokémon (POKEMON) |
| | `icon_texture` | | La imagen (CUSTOM) |
| | `player_graphics`, `player_icon_scale` | los de `data/characters`, 1 | Gráfico del jugador por aspecto |
| | `icon_position`, `icon_fill_text` | (46, 16), "" | Dónde va y qué escribe al tocarlo |
| Recuadro del nombre | `name_display` | AUTO | AUTO, BOXES (casillas) o SCROLL (recuadro) |
| | `max_boxes`, `box_spacing` | 10, 14 | Casillas que caben y su ancho |
| | `name_field_rect` | (98, 9, 204, 24) | El recuadro del nombre largo (pantalla de 320×180) |
| | `overflow_marker`, `field_margin`, `show_length_counter` | «…», 2, sí | Marca de texto cortado, hueco tras la raya, contador |
| Gráficos | `font`, `font_size` | Power Clear, 16 | Fuente |
| | `text_color`, `text_shadow`, `label_color`, `male_color`, `female_color`, `background_color` | | Colores |
| | `background_texture`, `keys_*`, `frame_*`, `name_bar_texture`, `cursor_*_texture` | los de `graphics/ui/name_input` | Imágenes |
| Sonidos | `sound_cursor`, `sound_type`, `sound_delete`, `sound_switch`, `sound_accept`, `sound_error` | los de B2W2 | Sonidos |
| Tiempos | `fade_time`, `repeat_delay`, `repeat_rate` | 0,25 s, 14, 4 | Fundido y repetición de la cruceta |

Los teclados por defecto (B2W2 en inglés, `res/name_input/name_input.json`, tiene `ABCDEFGHIJ ,.`,
`KLMNOPQRST '-`, `UVWXYZ     ♂♀`, una fila vacía y las cifras):

```
MAYÚSCULAS       minúsculas       símbolos
ABCDEFGHIJ ,.    abcdefghij ,.    ,.:;!?¡¿ ♂♀
KLMNÑOPQRS '-    klmnñopqrs '-    “”‘'()«»
TUVWXYZ    ♂♀    tuvwxyz    ♂♀    …·~#%+-*/=&@
ÁÉÍÓÚÜ     !?    áéíóúü     !?    ♠♣♥♦★◎○□△◇♪$
0123456789       0123456789       ☀☁☂☃_<>[]
```

## Lo que no está

- Los modos de B2W2 de amigos, frases y saludos (`NAME_ENTRY_FRIEND`, `_GREETING`...) y la
  contraseña del Fragata Plasma: se hacen con `open_custom`.
- Un menú del equipo aparte (Start > Pokémon): el mote del equipo se cambia desde el PC.
- La caja de B2W2 que dice a qué caja va el Pokémon capturado tras ponerle el mote
  (`NameEntryTalk_Start`) y los modos de conexión (Game Sync ID, saludos de Avenida Unova, botones
  de frases guardadas).
- Los teclados japoneses (dakuten, componer kana): las tablas de palabras de B2W2 en inglés están
  vacías.
- La pantalla de arriba de la DS (su fondo, `03.nscr`, no se usa).
- Llamarla al capturar un Pokémon: aún no hay captura (`docs/PENDIENTES.md`).
