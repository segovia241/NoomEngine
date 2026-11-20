# Escribir un nombre (jugador y motes)

La pantalla de escribir nombres de Pokémon Black 2 / White 2 (pokebw2, overlay 280:
`src/ov280/name_input.c`), con sus gráficos y sonidos, que saca de pokebw2
`tools/rpg/build_name_input_assets.py` (proceso en
[`guia_claude/08_pantalla_nombres.md`](guia_claude/08_pantalla_nombres.md)). Se usa para el
nombre del jugador en la nueva partida y para el mote de un Pokémon. Funciona con botones
(`RpgInput`) y con el táctil o el ratón.

## Archivos (en cada proyecto)

| Archivo | Qué es |
|---|---|
| `scenes/ui/name_input/name_input_screen.tscn` | La pantalla (`NameInputScreen`, un `CanvasLayer` en la capa 40). Todo se cambia en su inspector |
| `scripts/ui/name_input/name_input_screen.gd` | Su script |
| `graphics/ui/name_input/*.png` | Fondo, teclados (normales y encendidos, con y sin textos), rayas del nombre, esquinas del cursor |
| `audio/sfx/ui/` | `select.ogg`, `decide.ogg`, `name_input_delete.ogg`, `name_input_switch.ogg`, `name_input_accept.ogg`, `beep.ogg` |
| `data/name_input/profane_words.txt` | Las palabras que no se aceptan como nombre (las de B2W2, en 7 idiomas) |

## Usarla

```gdscript
# Nombre del jugador: icono del jugador (su gráfico de mapa según PlayerData.appearance).
var s := NameInputScreen.open_overlay(self, "¿Cómo te llamas?", 10, "Nova")
var nombre: String = await s.finished          # "" nunca: si se deja vacío, devuelve "Nova"

# Mote de un Pokémon: su icono (y ♂/♀), «¿Qué mote le pones a Eevee?»; vacío = sin mote ("").
var m := NameInputScreen.open_pokemon(self, pokemon)        # PartyPokemon; 10 letras
pokemon.nickname = await m.finished
# o, sin PartyPokemon: NameInputScreen.open_species(self, "eevee", "F", 10)

# Con otra configuración: crearla, cambiarla y añadirla.
var x := NameInputScreen.create()               # la escena (o el script solo si no está)
x.max_length = 7
x.allow_empty = false
add_child(x)
```

- `open_overlay(host, pregunta, longitud, por_defecto)` y la señal `finished(nombre)` son las de
  siempre (las usa `NewGameIntro`).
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

| Grupo | Qué se cambia |
|---|---|
| Textos | La pregunta, la del mote (`%s` = especie), los avisos, y los textos de los botones (`use_original_labels` usa los de B2W2, en inglés y en el gráfico: UPPER, lower, Others, qwerty, DELETE, OK...) |
| Teclados | `upper_rows`, `lower_rows`, `symbol_rows` (5 filas de 13 teclas: vienen en español, con Ñ, tildes, ¡¿ y símbolos), `qwerty_rows` y `qwerty_shift_rows` (10, 9 y 8 teclas), `qwerty_enabled`, teclado inicial y si se recuerda |
| Nombre | `max_length`, `default_name`, `initial_text`, `allow_empty`, `max_digits`, `profanity_filter`, el archivo de palabras y `extra_banned_words` (siempre se miran) |
| Icono | `icon_mode` (PLAYER, POKEMON, CUSTOM, NONE), especie, sexo y variocolor, la imagen propia, los gráficos del jugador por aspecto, dónde va y qué escribe al tocarlo |
| Gráficos | Fuente (Power Clear a 16) y colores, y cada imagen |
| Sonidos | Mover, escribir, borrar, cambiar de teclado, aceptar y error |
| Tiempos | Fundido y repetición de la cruceta |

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

- La caja de B2W2 que dice a qué caja va el Pokémon capturado tras ponerle el mote
  (`NameEntryTalk_Start`) y los modos de conexión (Game Sync ID, saludos de Avenida Unova, botones
  de frases guardadas).
- Los teclados japoneses (dakuten, componer kana): las tablas de palabras de B2W2 en inglés están
  vacías.
- La pantalla de arriba de la DS (su fondo, `03.nscr`, no se usa).
- Llamarla al capturar un Pokémon: aún no hay captura (`docs/PENDIENTES.md`).
