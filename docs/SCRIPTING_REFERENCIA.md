# Referencia de los scripts .pks

Todo lo que traen los scripts y cómo funciona por dentro:
- cómo se reconocen los flags, las vars, los objetos, las especies, los entrenadores y los climas;
- qué hace cada comando, con sus argumentos y su resultado;
- cómo se ejecuta un script;
- la API de GDScript.

La introducción está en [`SCRIPTING.md`](SCRIPTING.md), y el proceso para ampliar el sistema en
[`guia_claude/05_scripting.md`](guia_claude/05_scripting.md).

**Índice:**
1. [De .pks a lo que pasa en el juego](#1-de-pks-a-lo-que-pasa-en-el-juego)
2. [Cómo se leen los argumentos](#2-cómo-se-leen-los-argumentos)
3. [Flags](#3-flags)
4. [Vars](#4-vars)
5. [Textos: marcadores y STR_VAR](#5-textos-marcadores-y-str_var)
6. [Especies, objetos, movimientos de combate y entrenadores](#6-especies-objetos-movimientos-de-combate-y-entrenadores)
7. [Clima](#7-clima)
8. [Objetos del mapa (NPC)](#8-objetos-del-mapa-npc)
9. [Comandos](#9-comandos)
10. [Movimientos (applymovement / moves)](#10-movimientos-applymovement--moves)
11. [Cómo se ejecuta un script](#11-cómo-se-ejecuta-un-script)
12. [API de GDScript](#12-api-de-gdscript)

---

## 1. De .pks a lo que pasa en el juego

```
mapa.pks --PksCompiler--> ensamblador de pokeemerald (.inc) --PksProgram--> instrucciones --PksScriptContext--> comandos
```

1. **`PksCompiler`** (port de Poryscript) convierte el lenguaje con `if`/`while`/`switch` en
   instrucciones planas de pokeemerald. Ejemplo:

   ```
   if (flag(FLAG_X)) { msgbox("Hola") }
   ```

   queda así:

   ```
   goto_if_set FLAG_X, Script_2
   ...
   Script_2:
   	msgbox Script_Text_0
   ```

   Los textos van aparte, con su etiqueta: `Script_Text_0: .string "Hola$"`.
2. **`PksProgram`** lee ese ensamblador: cada línea es una instrucción `{op, args, line}` y cada
   `Etiqueta:` apunta a la instrucción que la sigue.
3. **`PksScriptContext`** (la VM) ejecuta desde una etiqueta. En cada instrucción busca el comando
   por su nombre en `NovaScript.commands` y le pasa los argumentos **como texto**
   (`["FLAG_X", "Script_2"]`). **Cada comando decide cómo leerlos** (sección 2).

**Nada se declara.** Los flags, las vars, las especies y los objetos se nombran en el script y se
interpretan al ejecutarse. Un nombre mal escrito no es un error de compilación: es un flag nuevo,
o una constante desconocida (que vale 0 y da un aviso en la salida de Godot).

**Para ver lo que genera el compilador:**

```gdscript
print(PksCompiler.compile(FileAccess.get_file_as_string("res://scripts/maps/map_test.pks"))["output"])
```

## 2. Cómo se leen los argumentos

Cada comando lee sus argumentos de una de estas formas:

| Forma | Para | Cómo |
|---|---|---|
| **Nombre** | Flags, vars, etiquetas, entrenadores | Tal cual: `FLAG_X` es el flag «FLAG_X» |
| **Número** (`NovaScript.value`) | Niveles, cantidades, valores de comparación | Ver abajo |
| **Número literal** (`NovaScript.raw_value`) | El valor de `setvar` y `addvar`, el de `compare_var_to_value` | Igual, pero un `VAR_X` **no** se lee como var (como en pokeemerald) |
| **Especie / objeto / movimiento** | `SPECIES_X`, `ITEM_X`, `MOVE_X` | Se convierten en ids de Nova (sección 6) |
| **Texto** | `msgbox`, `message`, `bufferstring`… | La etiqueta de un texto del programa. Los `"..."` del `.pks` ya llegan convertidos en etiqueta |
| **Objeto** | `applymovement`, `removeobject`… | Sección 8 |

**Cómo se calcula un número**, en este orden (`NovaScript.value`):
1. **Una var:** si empieza por `VAR_`, o es `0x4000`–`0x40FF` / `0x8000`–`0x8015` (las vars de
   pokeemerald por número), se lee la var (sección 4).
2. **Un número:** `12`, `-3`, `0x1F`.
3. **Una constante conocida:** las de `addons/nova_script/config/constants.json`, las registradas
   con `NovaScript.register_constant` y `TRUE`/`FALSE`.
4. **`WEATHER_X`:** el clima de Nova (sección 7).
5. **Una expresión:** `VAR_BASE + 2`, `(A | B) << 1`, con `+ - * / % & | ^ ~ << >>` y paréntesis.
   Cada nombre se calcula con estas mismas reglas.
6. **Otro nombre suelto:** vale **0** y da el aviso «constante desconocida».

**Las `const` del `.pks`** no llegan aquí: el compilador ya las sustituye por su valor
(`const LOCALID_LUCARIO = 2` hace que `removeobject(LOCALID_LUCARIO)` llegue como `removeobject 2`).

**Constantes que trae Nova** (`constants.json`; las genera `tools/script/build_script_config.py`
desde las cabeceras de pokeemerald):

| Constantes | Valores |
|---|---|
| `MSGBOX_NPC` 2, `MSGBOX_SIGN` 3, `MSGBOX_DEFAULT` 4, `MSGBOX_YESNO` 5, `MSGBOX_AUTOCLOSE` 6, `MSGBOX_GETPOINTS` 9, `MSGBOX_POKENAV` 10 | Tipos de `msgbox` |
| `YES` 1, `NO` 0, `TRUE` 1, `FALSE` 0 | |
| `B_OUTCOME_WON` 1, `LOST` 2, `DREW` 3, `RAN` 4, `PLAYER_TELEPORTED` 5, `MON_FLED` 6, `CAUGHT` 7, `NO_SAFARI_BALLS` 8, `FORFEITED` 9, `MON_TELEPORTED` 10 | Resultado de un combate |
| `DIR_NONE` 0, `DIR_SOUTH` 1, `DIR_NORTH` 2, `DIR_WEST` 3, `DIR_EAST` 4 (y las diagonales 5–8) | Direcciones |
| `MALE` 0, `FEMALE` 1 | |
| `OBJ_EVENT_ID_PLAYER` / `LOCALID_PLAYER` 255, `OBJ_EVENT_ID_CAMERA` / `LOCALID_CAMERA` 127 | Ids especiales de objeto |
| `MULTI_B_PRESSED` 127 | `multichoice` cancelado con B |

**Constantes de las cinemáticas** (las registra `PksCommands._register_cutscene_commands`):

| Constantes | Valores |
|---|---|
| `CAMERA_LINEAR` 0, `CAMERA_SMOOTH` 1, `CAMERA_EASE_IN` 2, `CAMERA_EASE_OUT` 3 | Suavizado de los movimientos de cámara (`RpgEventCamera.EASE_*`) |
| `EMOTE_EXCLAMATION` 0, `EMOTE_QUESTION` 1, `EMOTE_NOTE` 2, `EMOTE_ELLIPSIS` 3, `EMOTE_HEART` 4 | Globos de `emote` (`RpgFieldEffects.EMOTION_*`) |
| `SPEED_NORMAL` 0, `SPEED_SLOW` 1, `SPEED_FAST` 2, `SPEED_FASTER` 3 | Velocidad de `walkto` y `approachplayer` (16, 32, 8 y 4 fotogramas por casilla) |
| `AXIS_X_FIRST` 0, `AXIS_Y_FIRST` 1 | Por qué eje empieza `walkto` |

## 3. Flags

**Un flag es un sí/no con nombre.** No se crean ni se declaran: **existen en cuanto se
nombran**. Uno que nunca se ha puesto vale «no».

| Nombre | Dónde se guarda | Dura |
|---|---|---|
| `FLAG_CUALQUIER_COSA` | `PlayerData.current.flags["flag:FLAG_CUALQUIER_COSA"] = true` | **Siempre**: se guarda con la partida |
| `FLAG_TEMP_*` | En memoria (`NovaScript`) | Hasta cambiar de mapa (al llegar se borran todos) |

- **Poner y quitar:** `setflag(FLAG_X)` / `clearflag(FLAG_X)`. Al quitarlo, se borra la clave del
  diccionario.
- **Leer:** `flag(FLAG_X)` en un `if`/`while`, `goto_if_set`, `checkflag`.
- **Un flag cualquiera sirve de nombre:** `FLAG_MAPTEST_RECIBIO_EEVEE`, `FLAG_HABLÓ_CON_MAMÁ`…
  Por costumbre: `FLAG_` + mapa + qué pasó.
- **Ocultar NPC:** el *Event Flag* de un NPC es un flag normal. Si está puesto, el NPC no aparece al
  cargar el mapa, y `removeobject` lo pone.
- **Entrenadores vencidos:** no son flags `FLAG_*`, sino `trainer:TRAINER_X` en el mismo
  diccionario (sección 6).
- **Desde GDScript:** `NovaScript.get_flag("FLAG_X")` y `NovaScript.set_flag("FLAG_X", true)`.
- **Ver los de una partida:** están en el guardado, bajo `"flags"`, con sus prefijos.

## 4. Vars

**Una var es un número con nombre**, de 0 a 65535 (`u16`, como en pokeemerald: `65535 + 1` da 0 y
`0 - 1` da 65535). Tampoco se declaran. Una que nunca se ha cambiado vale 0.

| Nombre | Dónde | Dura |
|---|---|---|
| `VAR_CUALQUIER_COSA` | `PlayerData.current.flags["var:VAR_CUALQUIER_COSA"]` | **Siempre** (se guarda) |
| `VAR_TEMP_*` | Memoria | Hasta cambiar de mapa |
| `VAR_RESULT` (= `0x800D`) | Memoria | Resultado del último comando que lo pone |
| `VAR_0x8000`–`VAR_0x800F` (o `0x8000`…) | Memoria | Para pasar datos entre comandos (`switch` usa `VAR_0x8000`) |
| `VAR_LAST_TALKED` | Memoria | Local Id del último NPC con quien se habló |
| `VAR_FACING` | Memoria | Dirección del jugador al hablar (`DIR_*`) |
| `0x4000`–`0x40FF` | Se guardan como `var:VAR_0x40XX` | Las vars de pokeemerald por número |
| `VAR_MECANICA_MEGA`, `_ULTRA`, `_Z`, `_DINAMAX`, `_TERA` | Son los flags del juego «mecanica_*» (los de DEBUG > Combate) | **Siempre** (van en la partida) |

**Mecánicas de combate** (`docs/BATTLE_MECHANICS.md`, «Flags de las mecánicas»): las `VAR_MECANICA_*`
valen **0** desactivada, **1** normal (pide su objeto clave; el Dinamax, además, una zona Dinamax y
la Tera, el Teraorbe con carga) y **2** forzada (sin objeto, zona ni carga). Un combate de evento:

```
setvar(VAR_MECANICA_DINAMAX, 2)    // el líder del estadio: Dinamax sí o sí
setflag(FLAG_ZONA_DINAMAX)         // o: cuenta como zona Dinamax solo este combate
trainerbattle_single(TRAINER_LIDER, "¡Dinamiza!", "Has ganado.")
setvar(VAR_MECANICA_DINAMAX, 1)
clearflag(FLAG_ZONA_DINAMAX)
```
`FLAG_TERAORBE_SIN_CARGA` está puesto cuando el Teraorbe está gastado (lo quitan `HealPlayerParty` y
`special(RecargarTeraorbe)`).

**Leer:** `var(VAR_X) >= 3` en condiciones, `switch (var(VAR_X))`, `compare`, cualquier
argumento numérico.

**Escribir:**

| Comando | Qué hace |
|---|---|
| `setvar(VAR_X, 5)` | VAR_X = 5 (número literal) |
| `addvar(VAR_X, 1)` / `subvar(VAR_X, 1)` | Suma / resta |
| `copyvar(VAR_X, VAR_Y)` | VAR_X = VAR_Y |
| `setorcopyvar(VAR_X, A)` | Copia si A es una var; si no, pone el número |
| `random(N)` | VAR_RESULT = 0..N-1 |

**Comandos que dejan su resultado en VAR_RESULT** (los «autovar» de Poryscript, en
`config/command_config.json`). Se pueden usar directamente en una condición:
`if (checkitem(ITEM_POTION)) { ... }` equivale a `checkitem(ITEM_POTION)` + `if (var(VAR_RESULT))`.
Son `msgbox` (con `MSGBOX_YESNO`), `yesnobox`, `multichoice`, `multichoicedefault`, `givemon`,
`getpartysize`, `additem`, `removeitem`, `checkitem`, `checkitemspace`, `checkmoney`, `random` y
`dowildbattle`. `specialvar(VAR, Nombre)` deja el suyo en la var que se le dé.

**Desde GDScript:** `NovaScript.get_var("VAR_X")` y `NovaScript.set_var("VAR_X", 3)`.

## 5. Textos: marcadores y STR_VAR

**Saltos y páginas:** los textos llegan con las marcas de pokeemerald y `NovaScript.format_text`
las traduce para la caja de mensajes de Nova:

| En el texto | En la caja |
|---|---|
| `\n`, `\l` | Salto de línea |
| `\p` | Página nueva (se pasa con A) |
| Varias líneas dentro de `"..."` | El compilador pone `\n`/`\l` en cada salto y `\p` en cada línea en blanco |
| `$` final | Se quita (el compilador lo añade, como en pokeemerald) |

**Marcadores `{...}`:**

| Marcador | Qué pone |
|---|---|
| `{PLAYER}` | `PlayerData.current.player_name` |
| `{STR_VAR_1}`, `{STR_VAR_2}`, `{STR_VAR_3}` | Lo que se guardó con `bufferstring`, `bufferspeciesname`, `bufferitemname` o `buffernumberstring` |
| `{PKMN}` | «POKéMON» |
| `{PAUSE_*}`, `{COLOR_*}`, `{SHADOW_*}`, `{FONT_*}`, `{PLAY_*}`, `{RESET_FONT}` | Nada (códigos de la GBA) |
| Los de `NovaScript.register_placeholder("NOMBRE", func(): ...)` | Lo que devuelva la función |
| Cualquier otro | Se queda tal cual, para que se note |

**Reemplazos del compilador:** se aplican antes de nada (`config/font_config.json`, los de
Poryscript):

| Se escribe | Sale |
|---|---|
| `\e` | é |
| `\.` | … |
| `\m` | ♂ |
| `\f` | ♀ |
| `\qo` / `\qc` | “ ” |
| `\h30` | `{PAUSE_30}` |

## 6. Especies, objetos, movimientos de combate y entrenadores

**Se nombran a la manera de pokeemerald y se convierten en los ids de Nova** quitando el prefijo,
pasando a minúsculas y quitando los `_`:

| En el script | Id de Nova | Dónde está (si no existe, el comando avisa o no hace nada) |
|---|---|---|
| `SPECIES_EEVEE` | `eevee` | El Dex: `res://data/dex/species/eevee.tres` (1.518 especies y formas, ids de Showdown) |
| `SPECIES_MR_MIME` | `mrmime` | `mrmime.tres`; `SPECIES_NIDORAN_F` = `nidoranf`, `SPECIES_HO_OH` = `hooh`, `SPECIES_MR_MIME_GALAR` = `mrmimegalar` |
| `ITEM_POKE_BALL` | `pokeball` | Los objetos: `res://data/items/pokeball.tres` (`GameItem`; el nombre del archivo es el id) |
| `ITEM_RARE_CANDY` | `rarecandy` | `rarecandy.tres` |
| `MOVE_THUNDERBOLT` | `thunderbolt` | `res://data/dex/moves/` |
| `TRAINER_JOVEN_TEO` | `joven_teo` (este **mantiene** los `_`) | `res://data/trainers/joven_teo.tres` (`TrainerData`) |

**Si no sabes el id**, busca el archivo en esas carpetas. El id es el nombre del archivo sin
`.tres`, y basta con escribirlo con el prefijo en mayúsculas (`ITEM_` + nombre).

**Otras formas de escribirlo:** el nombre puede ir sin prefijo o con mayúsculas y guiones bajos
(`EEVEE`, `Eevee`), porque solo se pasa a minúsculas y se le quitan los `_`.

**Entrenadores** (`TrainerData`; se crean desde el FileSystem: *Create New > Resource > TrainerData*):

| Campo | Qué es |
|---|---|
| `trainer_class`, `trainer_name` | «Joven» + «Teo» = «Joven Teo» (lo que dice el combate) |
| `team` | Su equipo, en el formato de exportación de Showdown (el mismo texto que exporta Showdown) |
| `prize_money` | Dinero que da al perder |
| `lose_text` | Lo que dice al perder, si el script no da otro texto |
| `battle_format` | Formato del simulador (vacío = el de la escena de combate) |

**Vencido o no:** se guarda como `trainer:TRAINER_X` en `PlayerData.flags`. Se consulta con
`defeated(TRAINER_X)`, `checktrainerflag` o `NovaScript.trainer_defeated`, y se cambia con
`settrainerflag` / `cleartrainerflag`.

## 7. Clima

**`WEATHER_X` → `RpgWeather.Kind`.** Valen los nombres de Nova y los de pokeemerald:

| Script | Clima de Nova |
|---|---|
| `WEATHER_CLEAR`, `WEATHER_NONE`, `WEATHER_SUNNY`, `WEATHER_SUNNY_CLOUDS`, `WEATHER_SHADE`, `WEATHER_VOLCANIC_ASH`, `WEATHER_UNDERWATER` | Despejado |
| `WEATHER_RAIN` | Lluvia |
| `WEATHER_THUNDERSTORM`, `WEATHER_RAIN_THUNDERSTORM`, `WEATHER_DOWNPOUR` | Tormenta eléctrica |
| `WEATHER_GUSTY_RAIN` | Lluvia con ráfagas |
| `WEATHER_SNOW` | Nieve |
| `WEATHER_FLUTTER` | Copos revoloteantes |
| `WEATHER_BLIZZARD` | Ventisca |
| `WEATHER_DIAMOND_DUST` | Polvo de diamante |
| `WEATHER_SANDSTORM` | Tormenta de arena |
| `WEATHER_FOG`, `WEATHER_FOG_HORIZONTAL`, `WEATHER_FOG_DIAGONAL` | Niebla |
| `WEATHER_DROUGHT` | Sol intenso (en pokeemerald, `WEATHER_SUNNY` es el cielo normal) |

**Qué clima se ve** (`RpgMap.current_weather`), por orden:
1. El forzado en DEBUG > Clima.
2. El de script de este mapa (`setweather`).
3. El de la escena del mapa (`weather`).

**Cuánto dura:**
- **El clima de script** se borra al llegar al mapa por una carga, un warp o una conexión, pero no
  al volver de un combate.
- **`setweather` solo lo apunta.** `doweather` lo pone con el fundido del mapa (`weather_fade_time`).
- **En `MAP_SCRIPT_ON_TRANSITION`** basta con `setweather`, porque esos scripts corren antes de
  que el mapa ponga su clima.

## 8. Objetos del mapa (NPC)

Los comandos de objetos (`applymovement`, `waitmovement`, `turnobject`, `removeobject`,
`setobjectxy`) buscan el objeto así:

| Se escribe | Busca |
|---|---|
| `2`, `0x2`, o una `const LOCALID_X = 2` | El `ObjectEvent` con **Local Id** 2 |
| `OBJ_EVENT_ID_PLAYER` / `LOCALID_PLAYER` (255) | El jugador |
| `Profesora` | El `ObjectEvent` cuyo **nombre de nodo** es «Profesora» |

**Si no lo encuentra**, avisa con la línea y el comando no hace nada. El script sigue.

**Campos del `ObjectEvent`:**

| Campo | Para |
|---|---|
| `local_id` | Su número (0 = sin número; entonces, por su nombre) |
| `script_label` | Qué script corre al hablarle (manda sobre `message`) |
| `event_flag` | Si está puesto, no aparece; `removeobject` lo pone |
| `message` | Lo de siempre: el texto que dice si no tiene script |

**Con quién se habla:** el NPC que inició el script es `ctx.object`. Lo usan `lock`,
`faceplayer` y `msgbox(..., MSGBOX_NPC)`.

## 9. Comandos

**Notación:**
- `[...]` es opcional.
- «Espera» = el script se para ahí hasta que acaba lo que hace.
- Las referencias a pokeemerald son `asm/macros/event.inc` (argumentos) y `src/scrcmd.c` (efecto).

### Flujo
| Comando | Argumentos | Qué hace |
|---|---|---|
| `end` | | Acaba el script (y suelta al jugador si no se hizo `release`) |
| `return` | | Vuelve del último `call`; sin `call`, acaba |
| `goto` | ETIQUETA | Salta |
| `call` | ETIQUETA | Salta y vuelve con `return` (hasta 20 anidados) |
| `goto_if_set` / `goto_if_unset` | FLAG, ETIQUETA | Salta si el flag está / no está |
| `call_if_set` / `call_if_unset` | FLAG, ETIQUETA | Igual, con call |
| `compare` | A, B | Compara dos números (A suele ser una var) para los `goto_if_*` |
| `compare_var_to_value` | VAR, NÚMERO | Igual, pero el número es literal (`value()` de Poryscript) |
| `compare_var_to_var` | VAR, VAR | Igual que compare |
| `goto_if_lt`, `_le`, `_eq`, `_ne`, `_gt`, `_ge` | ETIQUETA o A, B, ETIQUETA | Salta según el último compare (o compara A y B) |
| `call_if_lt` … `call_if_ge` | Igual | Con call |
| `goto_if` / `call_if` | CONDICIÓN, ETIQUETA | Condición 0 lt, 1 eq, 2 gt, 3 le, 4 ge, 5 ne contra el último compare (lo usa `defeated()`) |
| `switch` | VALOR | `VAR_0x8000` = VALOR (macro de pokeemerald) |
| `case` | VALOR, ETIQUETA | Salta si `VAR_0x8000` == VALOR |
| `delay` | FOTOGRAMAS | Espera |
| `nop`, `nop1`, `waitstate` | | Nada |

**Lo normal es no escribir estos comandos a mano:** los `if`, `while`, `switch` y `break` de
Poryscript se convierten en ellos.

### Flags, vars y entrenadores
| Comando | Argumentos | Qué hace |
|---|---|---|
| `setflag` / `clearflag` | FLAG | Pone / quita |
| `checkflag` | FLAG | Para `goto_if_eq` (1 si está) |
| `setvar` | VAR, NÚMERO | VAR = número literal |
| `addvar` / `subvar` | VAR, NÚMERO | Suma / resta |
| `copyvar` | VAR, VAR | Copia |
| `setorcopyvar` | VAR, VALOR | Copia una var o pone un número |
| `random` | N | VAR_RESULT = 0..N-1 (con `RpgRandom`) |
| `checktrainerflag` | TRAINER | Para `goto_if` (1 si está vencido) |
| `settrainerflag` / `cleartrainerflag` | TRAINER | Marcar vencido / no vencido |

### Mensajes y elecciones
| Comando | Argumentos | Qué hace |
|---|---|---|
| `msgbox` | TEXTO[, TIPO] | Espera. **`MSGBOX_DEFAULT`** (o sin tipo): escribe el mensaje, espera a A o B y **deja la caja abierta** (como `Std_MsgboxDefault`) hasta `release`, `closemessage`, el final del script, un combate o el siguiente mensaje. **`MSGBOX_NPC`**: lock + faceplayer + mensaje + release. **`MSGBOX_SIGN`**: lockall + mensaje + releaseall. **`MSGBOX_YESNO`**: mensaje + Sí/No → VAR_RESULT (`YES` 1, `NO` 0; B = No). **`MSGBOX_AUTOCLOSE`** y los demás: mensaje que se cierra solo al pulsar A |
| `message` | TEXTO | Abre un mensaje que no se cierra al acabar (no espera) |
| `waitmessage` | | Espera a que el mensaje se escriba entero |
| `closemessage` | | Cierra el mensaje |
| `waitbuttonpress` | | Espera a A o B |
| `yesnobox` | [X, Y] | Sí/No → VAR_RESULT (X e Y no se usan: sale a la derecha) |
| `multichoice` | X, Y, OPCIONES, IGNORAR_B | Lista → VAR_RESULT = índice (desde 0); con B (si IGNORAR_B es FALSE) = `MULTI_B_PRESSED`. **Las OPCIONES son un texto: `"Agua\|Fuego\|Planta"`** (o una por línea) |
| `multichoicedefault` | X, Y, OPCIONES, CURSOR, IGNORAR_B | Igual, con el cursor en CURSOR |
| `bufferstring` | STR_VAR_N, TEXTO | Guarda un texto |
| `bufferspeciesname` | STR_VAR_N, SPECIES | El nombre de la especie (del Dex) |
| `bufferitemname` | STR_VAR_N, ITEM | El nombre del objeto (`GameItem.name`) |
| `buffernumberstring` | STR_VAR_N, VALOR | Un número (o una var) como texto |

### Personajes
| Comando | Argumentos | Qué hace |
|---|---|---|
| `lock` | | Bloquea al jugador, congela a los demás NPC (no a con quien habla) y espera a que el jugador y él se paren |
| `lockall` | | Igual, congelando a todos |
| `release` / `releaseall` | | Descongela a todos, cierra un mensaje retenido y devuelve el control |
| `faceplayer` | | Con quien se habla mira al jugador |
| `applymovement` | OBJETO, MOVIMIENTO | Empieza los movimientos (una etiqueta `movement` o `moves(...)` en línea). No espera |
| `waitmovement` | OBJETO o 0 | Espera a que acaben los de ese objeto (0 = todos) |
| `turnobject` | OBJETO, DIR_X | Gira |
| `removeobject` | OBJETO | Lo quita del mapa y pone su `event_flag` |
| `addobject` | LOCALID[, MAPA] | Hace salir un objeto que no salió al cargar el mapa porque su `event_flag` estaba puesto (`FLAG_HIDE_*`); no toca el flag. Si el objeto ya está, no hace nada. Con un MAPA que no es el de ahora, no hace nada |
| `showobjectat` / `hideobjectat` | LOCALID, MAPA | Lo muestra o lo oculta sin quitarlo (sigue ocupando su casilla). Con un MAPA que no es el de ahora, no hace nada |
| `setobjectxy` | OBJETO, X, Y | Lo pone en esa casilla |
| `hideobject` / `showobject` | OBJETO | **Nova.** Lo oculta o lo enseña sin quitarlo (por nombre, local_id u `OBJ_EVENT_ID_PLAYER`) |

### Cinemáticas (eventos de mapa de B2W2)
Los comandos de **Nova** para los eventos como los de Black 2 / White 2. Patrones y fuentes en pokebw2:
`docs/guia_claude/11_eventos_mapa.md`. Los FOTOGRAMAS son de Nova (60 por segundo; B2W2 va a 30).

| Comando | Argumentos | Qué hace |
|---|---|---|
| `camerafree` | | La cámara deja de seguir al jugador y se queda donde está (`EvCameraInit` + `EvCameraUnbind`). Los demás comandos de cámara la sueltan solos |
| `cameramoveto` | OBJETO, FOTOGRAMAS[, SUAVIZADO] | Va a enfocar el centro de la casilla del objeto (o del jugador con `OBJ_EVENT_ID_PLAYER`) en ese tiempo (`EvCameraMoveTo`). 0 fotogramas = de golpe. No espera |
| `cameramovetoxy` | X, Y, FOTOGRAMAS[, SUAVIZADO] | Al centro de la casilla (X, Y) |
| `cameramoveby` | DX, DY, FOTOGRAMAS[, SUAVIZADO] | DX, DY casillas desde donde mira ahora |
| `camerawait` | | Espera a que llegue (`EvCameraWait`) |
| `camerareturn` | FOTOGRAMAS[, SUAVIZADO] | Vuelve al jugador (aunque se mueva) y, al llegar, le sigue otra vez (`EvCameraMoveToDefault` + `EvCameraRebind` + `EvCameraEnd`). No espera |
| `camerabind` | | Le sigue otra vez, de golpe (`EvCameraRebind`) |
| `camerashake` | AMPLITUD_X, AMPLITUD_Y[, FOTOGRAMAS] | Tiembla ± esos píxeles, cada vez menos, y espera (`EvCameraShake`; 30 fotogramas si no se dice) |
| `emote` | OBJETO, EMOTE_X[, ESPERAR] | Globo sobre su cabeza con su sonido (el «!» `SEQ_SE_FLD_07`, el «?» `SEQ_SE_SYS_62`, la nota `SEQ_SE_SYS_63`; «...» y corazón sin sonido). Da un saltito, se queda 1 s y se va. Espera a que se vaya, salvo con `FALSE` |
| `walkto` | OBJETO, X, Y[, EJE[, VELOCIDAD]] | Anda hasta (X, Y): primero el eje `AXIS_X_FIRST` (por defecto) o `AXIS_Y_FIRST`, en L y sin rodear nada (`ActorWalkRoute` sin sus rodeos). Como `applymovement`: no espera |
| `approachplayer` | OBJETO[, VELOCIDAD] | Anda hasta la casilla de al lado del jugador por la que se llega antes (el eje corto primero, para llegar de frente) y le mira (`face_player`). No espera |
| `faceobject` | A, B | A se gira hacia B |
| `faceeachother` | A, B | Se giran el uno hacia el otro (`ActorSetEyeToEye`) |

**SUAVIZADO:** `CAMERA_LINEAR` (por defecto: en línea recta y a velocidad constante, como
`FieldCameraCalc_LerpScalar` de B2W2), `CAMERA_SMOOTH` (acelera y frena), `CAMERA_EASE_IN`,
`CAMERA_EASE_OUT`.

**Cómo funciona la cámara** (`RpgEventCamera`, `map.event_cam()`): la `Camera2D` del mapa cuelga del
jugador en `(8, 8)`; al soltarla pasa a `top_level` y su `global_position` se interpola en cada
`RpgMap.step`. Al volver se cuelga otra vez. Los límites del mapa siguen valiendo. **Al acabar el
script** (con `end` o solo), si la cámara sigue suelta, vuelve al jugador de golpe
(`FieldScriptSubEventFinish_EvCamera` de B2W2).

**La cámara de pokeemerald** (un objeto invisible que anda) también funciona:
`special(SpawnCameraObject)` la suelta, `applymovement(OBJ_EVENT_ID_CAMERA, moves(...))` la mueve casilla a
casilla (`walk_*` 16 fotogramas, `walk_slow_*` 32, `walk_fast_*` 8, `walk_faster_*` 4, `slide_*` 2,
`delay_N` espera; los demás no hacen nada), `waitmovement(OBJ_EVENT_ID_CAMERA)` la espera y
`special(RemoveCameraObject)` la vuelve a enganchar. `waitmovement(0)` no espera a la cámara.

### Disparadores de casillas (RpgCoordEvent)
No es un comando: un nodo de la escena del mapa (`addons/nova_rpg/rpg_coord_event.gd`), como las
coord_events de pokeemerald y los `triggers` de B2W2 (`res/field/events/<zona>.json`).

| Campo | Qué es |
|---|---|
| posición | Su primera casilla (arriba a la izquierda) |
| `size` | Ancho y alto en casillas |
| `script_label` | Etiqueta del `script_file` del mapa (o `res://otro.pks:Etiqueta`) |
| `trigger_var`, `trigger_value` | Solo salta si la var vale eso (vacía = siempre) |
| `done_flag` | No salta si ese flag está puesto |

`RpgMap.try_coord_event` lo comprueba cuando el jugador **acaba un paso** (`took_step`) dentro del
rectángulo, antes de los warps y de los encuentros salvajes (`TryStartCoordEventScript`). Corre el
script sin objeto (`ctx.object` = null: usa `lockall`, no `lock`/`faceplayer`).

### Combates
| Comando | Argumentos | Qué hace |
|---|---|---|
| `trainerbattle_single` | TRAINER, INTRO, DERROTA[, SCRIPT_DESPUÉS] | Si está vencido: sigue con la siguiente instrucción. Si no: dice INTRO, empieza el combate (DERROTA = lo que dice al perder) y el script espera. Al volver, si se ganó, queda vencido y va a SCRIPT_DESPUÉS (o acaba); si se perdió, acaba. Con INTRO, su música de «te ha visto» suena desde el texto (pokeemerald `PlayTrainerEncounterMusic`). El sprite y las músicas de «te ha visto», combate y victoria son las del TrainerData o, si están vacías, las de su `class_id` (`data/trainer_classes.json`) |
| `trainerbattle_two_trainers` | A, INTRO_A, DERROTA_A, B, INTRO_B, DERROTA_B[, SCRIPT_DESPUÉS] | El multi de B2W2 (`BtlvScu_StepTwoTrainersAppear`): dice INTRO_A y luego INTRO_B (cada uno con su música), combate doble (`gen9randomdoublesbattle` si el de A no es doble) con los equipos alternados, premio sumado. Al ganar quedan vencidos los dos y cada uno vuelve a entrar con su frase. Si los dos ya estaban vencidos, sigue |
| `trainerbattle_no_intro` | TRAINER, DERROTA | Sin INTRO |
| `setwildbattle` | SPECIES, NIVEL[, ITEM] | Prepara un combate salvaje |
| `dowildbattle` | | Lo empieza; **al volver sigue** con VAR_RESULT = `B_OUTCOME_*` |

**El script espera al combate.** Su estado se guarda en `NovaScript.pending`, el juego cambia a la
escena de combate y, al volver al mapa, `NovaScript.resume_pending` lo retoma en la instrucción
siguiente (sección 11).

### Pokémon, objetos y dinero
| Comando | Argumentos | Qué hace |
|---|---|---|
| `givemon` | SPECIES, NIVEL[, ITEM] | `PartyPokemon.create` + `PlayerData.receive` (equipo, o PC si está lleno; la Pokédex lo registra). VAR_RESULT: 0 equipo, 1 PC, 2 no cabe |
| `getpartysize` | | VAR_RESULT = Pokémon del equipo |
| `setmonexp` | PUESTO, EXP | **Nova.** El Pokémon del equipo en PUESTO (0 = el primero) pasa a tener EXP de experiencia total, con el nivel que le toque. VAR_RESULT 1 si existe |
| `setmonexpleft` | PUESTO, PUNTOS | **Nova.** Le deja a PUNTOS de subir al nivel siguiente, sin cambiar el nivel. VAR_RESULT 1 si existe |
| `giveitem` | ITEM[, N] | Lo añade y espera al mensaje «¡Has obtenido X!» (o «N Xs» con su plural). VAR_RESULT 1 si cupo |
| `finditem` | ITEM[, N] | Objeto del suelo (Std_FindItem): «¡{PLAYER} encontró X!», quita `ctx.object` del mapa y pone su `event_flag`; si no cabe, se queda. VAR_RESULT 1 si lo cogió |
| `pokemart` | LISTA | Abre la pantalla registrada como `shop` (`NovaScript.register_screen`; en la plantilla, `ShopScreen`) con los objetos de `mart LISTA` y espera a que se cierre |
| `additem` / `removeitem` | ITEM[, N] | Sin mensaje. VAR_RESULT 1 si se pudo |
| `checkitem` | ITEM[, N] | VAR_RESULT 1 si tiene al menos N |
| `checkitemspace` | ITEM[, N] | VAR_RESULT 1 si caben |
| `addmoney` / `removemoney` | N | Dinero (entre 0 y el máximo) |
| `checkmoney` | N | VAR_RESULT 1 si tiene al menos N |

### Clima, sonido y especiales
| Comando | Argumentos | Qué hace |
|---|---|---|
| `setweather` | WEATHER_X | Apunta el clima de script del mapa |
| `doweather` | | Lo pone con fundido |
| `resetweather` | | Vuelve al del mapa (para verlo, `doweather`) |
| `playbgm` | MUS_X, GUARDAR | Cambia de golpe a esa música; con `TRUE` la guarda (`NovaScript.saved_music`). `MUS_X` es `res://data/music/x.tres` (o una ruta, o `NovaScript.music_tracks`) |
| `savebgm` | MUS_X | La guarda sin sonarla |
| `fadenewbgm` | MUS_X | La cruza con la que suena |
| `fadedefaultbgm` | | Vuelve a la música del mapa con fundido |
| `fadeoutbgm` | VELOCIDAD | Apaga la música (más velocidad, más rápido; 0 = 1 s) y espera. `fadeinbgm` la recupera |
| `fadeinbgm` | VELOCIDAD | Vuelve a subir la que apagó `fadeoutbgm` |
| `playfanfare` | NOMBRE | Una fanfarria de `res://audio/me/nombre.ogg` (`item`, `key_item`, `level_up`…; también una ruta `res://`), con la música pausada hasta que acabe |
| `waitfanfare` | | Espera a que acabe |
| `fadescreen` | FADE_X | `FADE_TO_BLACK`, `FADE_FROM_BLACK`, `FADE_TO_WHITE`, `FADE_FROM_WHITE`: funde la pantalla y espera. Queda como la deje (hay que deshacerlo) |
| `fadescreenspeed` | FADE_X, VELOCIDAD | Igual, más rápido cuanto mayor es la velocidad (0 = la de siempre, 0,3 s) |
| `playse` | SE_X | Suena `RpgMap.sound_effects["x"]` (`SE_WALL_HIT` = `wall_hit`) o, si no, `res://audio/sfx/field/x.ogg` |
| `waitse` | | Nada (no espera) |
| `playmoncry` | SPECIES, MODO | El grito (el modo no se usa) |
| `waitmoncry` | | Espera a que acabe el grito |
| `special` | NOMBRE | Llama a un especial |
| `specialvar` | VAR, NOMBRE | Igual, y guarda en VAR lo que devuelva |

**Especiales que trae Nova:**

| Especial | Qué hace |
|---|---|
| `HealPlayerParty` | Cura el equipo y recarga el Teraorbe |
| `RecargarTeraorbe` | Recarga el Teraorbe sin curar (cristales de Teracristal, un NPC…) |
| `ShowPokemonStorageSystemPC` | Abre el PC (pantalla «pc» del mapa) y espera a que se cierre |
| `GetBadgeCount` | Número de medallas |
| `GetBattleOutcome` | Devuelve el último `B_OUTCOME_*` |
| `GetPlayerFacingDirection` | Devuelve `DIR_*` |

**Especiales y comandos del juego:** `NovaScript.register_special` y `NovaScript.register_command`.

### Viajes y equipo
| Comando | Argumentos | Qué hace |
|---|---|---|
| `warp` | MAPA[, WARP \| X, Y \| WARP, X, Y] | Con sonido de salida (`exit` de `RpgMap.sound_effects`), funde y cambia de mapa. Llega a la casilla del warp con ese nombre, o a (X, Y), o al centro del mapa. El jugador mantiene hacia dónde mira. **El script acaba** |
| `warpsilent` | igual | Igual, sin sonido |
| `warpteleport` | igual | Como `warp` |
| `setrespawn` | [MAPA, X, Y[, DIR_X[, ENFERMERA]]] | Apunta dónde reaparece el jugador al perder (`PlayerData.respawn_*`, se guarda). Sin argumentos, donde está ahora y la enfermera es el objeto del script (dice su frase al volver; `docs/PERDER_CENTRO.md`) |
| `dofieldeffect` / `waitfieldeffect` | FLDEFF_POKECENTER_HEAL | La máquina del Centro Pokémon: una Ball por Pokémon y la fanfarria de curar; `waitfieldeffect` espera a que acabe |
| `checkpartymove` | MOVE_X | `VAR_RESULT` = puesto (0..5) del primer Pokémon que lo sabe, o 6 si ninguno. `VAR_0x8004` = el puesto y `STR_VAR_1` = su especie |

`MAPA` es `MAP_X` (= `res://scenes/maps/x.tscn`), una ruta `res://` o un nombre de `NovaScript.maps`. `WARP` es
el nombre (`id`) de un `RpgWarp` del mapa de llegada; un número solo no vale (los warps de Nova tienen nombre): usa `X, Y`.

### Mapscripts
`mapscripts` no es un comando, sino una tabla (ver `SCRIPTING.md`). `ON_TRANSITION` y `ON_LOAD`
corren al instante al llegar, sin esperas: los mensajes y movimientos no se ven. `ON_FRAME_TABLE`
corre como un script normal.

## 10. Movimientos (applymovement / moves)

**Cómo se escriben:**
- **En línea:** `applymovement(2, moves(walk_left * 3, face_down))`.
- **Con nombre:** con `movement Nombre { ... }`.

`* N` repite el movimiento. La lista termina sola en `step_end`.

**Cada nombre es una acción de pokeemerald** (`asm/macros/movement.inc` → `MOVEMENT_ACTION_*`, con
los valores de `RpgConst`). Los ejecuta el `ObjectEvent` con sus animaciones, como
`ScriptMovement_TakeStep`. Un nombre desconocido da aviso y se salta. Están todos los de
pokeemerald (159, en `config/movements.json`) y dos de Nova (`NovaScript.NOVA_MOVEMENTS`).

**Los globos** (`emote_*`): sale el globo sobre la cabeza con su sonido y la acción **acaba cuando
el globo se va** (unos 74 fotogramas), como `ACMD_MARK_WAIT_*` de B2W2; en pokeemerald acababa al
momento. Gráficos: `graphics/field_effects/emotion_bubble_*.png` (de B2W2; el corazón, de
pokeemerald), que saca `tools/rpg/build_field_events.py`.

| Grupo | Movimientos |
|---|---|
| `acro_end_wheelie_face` | `acro_end_wheelie_face_down`, `acro_end_wheelie_face_left`, `acro_end_wheelie_face_right`, `acro_end_wheelie_face_up` |
| `acro_end_wheelie_move` | `acro_end_wheelie_move_down`, `acro_end_wheelie_move_left`, `acro_end_wheelie_move_right`, `acro_end_wheelie_move_up` |
| `acro_pop_wheelie` | `acro_pop_wheelie_down`, `acro_pop_wheelie_left`, `acro_pop_wheelie_right`, `acro_pop_wheelie_up` |
| `acro_pop_wheelie_move` | `acro_pop_wheelie_move_down`, `acro_pop_wheelie_move_left`, `acro_pop_wheelie_move_right`, `acro_pop_wheelie_move_up` |
| `acro_wheelie` | `acro_wheelie_in_place_down`, `acro_wheelie_in_place_left`, `acro_wheelie_in_place_right`, `acro_wheelie_in_place_up` |
| `acro_wheelie_face` | `acro_wheelie_face_down`, `acro_wheelie_face_left`, `acro_wheelie_face_right`, `acro_wheelie_face_up` |
| `acro_wheelie_hop` | `acro_wheelie_hop_down`, `acro_wheelie_hop_left`, `acro_wheelie_hop_right`, `acro_wheelie_hop_up` |
| `acro_wheelie_hop_face` | `acro_wheelie_hop_face_down`, `acro_wheelie_hop_face_left`, `acro_wheelie_hop_face_right`, `acro_wheelie_hop_face_up` |
| `acro_wheelie_jump` | `acro_wheelie_jump_down`, `acro_wheelie_jump_left`, `acro_wheelie_jump_right`, `acro_wheelie_jump_up` |
| `acro_wheelie_move` | `acro_wheelie_move_down`, `acro_wheelie_move_left`, `acro_wheelie_move_right`, `acro_wheelie_move_up` |
| `clear_affine_anim` | `clear_affine_anim` |
| `clear_fixed_priority` | `clear_fixed_priority` |
| `cut_tree` | `cut_tree` |
| `delay` | `delay_1`, `delay_16`, `delay_2`, `delay_4`, `delay_8` |
| `destroy_extra_task` | `destroy_extra_task` |
| `disable_anim` | `disable_anim` |
| `disable_jump_landing_ground_effect` | `disable_jump_landing_ground_effect` |
| `emote_exclamation_mark` | `emote_exclamation_mark` |
| `emote_heart` | `emote_heart` |
| `emote_question_mark` | `emote_question_mark` |
| `emote_note`, `emote_ellipsis` | **Nova** (los globos de nota y «...» de B2W2; acciones 158 y 159, `ObjectEvent.MOVEMENT_ACTION_EMOTE_*`) |
| `enable_jump_landing_ground_effect` | `enable_jump_landing_ground_effect` |
| `face` | `face_down`, `face_left`, `face_right`, `face_up` |
| `face_away_player` | `face_away_player` |
| `face_original_direction` | `face_original_direction` |
| `face_player` | `face_player` |
| `figure` | `figure_8` |
| `fly` | `fly_down`, `fly_up` |
| `hide_reflection` | `hide_reflection` |
| `init_affine_anim` | `init_affine_anim` |
| `jump` | `jump_down`, `jump_in_place_down`, `jump_in_place_down_up`, `jump_in_place_left`, `jump_in_place_left_right`, `jump_in_place_right`, `jump_in_place_right_left`, `jump_in_place_up`, `jump_in_place_up_down`, `jump_left`, `jump_right`, `jump_up` |
| `jump_2` | `jump_2_down`, `jump_2_left`, `jump_2_right`, `jump_2_up` |
| `jump_special` | `jump_special_down`, `jump_special_left`, `jump_special_right`, `jump_special_up` |
| `levitate` | `levitate` |
| `lock_anim` | `lock_anim` |
| `lock_facing_direction` | `lock_facing_direction` |
| `nurse_joy_bow` | `nurse_joy_bow` |
| `player_run` | `player_run_down`, `player_run_left`, `player_run_right`, `player_run_up` |
| `restore_anim` | `restore_anim` |
| `reveal_trainer` | `reveal_trainer` |
| `ride_water_current` | `ride_water_current_down`, `ride_water_current_left`, `ride_water_current_right`, `ride_water_current_up` |
| `rock_smash_break` | `rock_smash_break` |
| `set_fixed_priority` | `set_fixed_priority` |
| `set_invisible` | `set_invisible` |
| `set_visible` | `set_visible` |
| `show_reflection` | `show_reflection` |
| `slide` | `slide_down`, `slide_left`, `slide_right`, `slide_up` |
| `start_anim_in_direction` | `start_anim_in_direction` |
| `step_end` | `step_end` |
| `stop_levitate` | `stop_levitate` |
| `unlock_anim` | `unlock_anim` |
| `unlock_facing_direction` | `unlock_facing_direction` |
| `walk` | `walk_down`, `walk_in_place_down`, `walk_in_place_fast_down`, `walk_in_place_fast_left`, `walk_in_place_fast_right`, `walk_in_place_fast_up`, `walk_in_place_faster_down`, `walk_in_place_faster_left`, `walk_in_place_faster_right`, `walk_in_place_faster_up`, `walk_in_place_left`, `walk_in_place_right`, `walk_in_place_slow_down`, `walk_in_place_slow_left`, `walk_in_place_slow_right`, `walk_in_place_slow_up`, `walk_in_place_up`, `walk_left`, `walk_right`, `walk_up` |
| `walk_diag_northeast` | `walk_diag_northeast` |
| `walk_diag_northwest` | `walk_diag_northwest` |
| `walk_diag_southeast` | `walk_diag_southeast` |
| `walk_diag_southwest` | `walk_diag_southwest` |
| `walk_down_affine` | `walk_down_affine` |
| `walk_down_start_affine` | `walk_down_start_affine` |
| `walk_fast` | `walk_fast_down`, `walk_fast_left`, `walk_fast_right`, `walk_fast_up` |
| `walk_faster` | `walk_faster_down`, `walk_faster_left`, `walk_faster_right`, `walk_faster_up` |
| `walk_left_affine` | `walk_left_affine` |
| `walk_right_affine` | `walk_right_affine` |
| `walk_slow` | `walk_slow_down`, `walk_slow_left`, `walk_slow_right`, `walk_slow_up` |
| `walk_slow_diag_northeast` | `walk_slow_diag_northeast` |
| `walk_slow_diag_northwest` | `walk_slow_diag_northwest` |
| `walk_slow_diag_southeast` | `walk_slow_diag_southeast` |
| `walk_slow_diag_southwest` | `walk_slow_diag_southwest` |

## 11. Cómo se ejecuta un script

1. **Arranque:**
   - Al hablar con un NPC que tiene `script_label`: `RpgMap._run_object_script` →
     `NovaScript.run(mapa, archivo, etiqueta, npc)`. Pone `VAR_LAST_TALKED` y `VAR_FACING`.
   - Los `ON_FRAME_TABLE` arrancan solos.
   - Al pisar un disparador de casillas (`RpgCoordEvent`): `RpgMap.try_coord_event`.
   - Desde GDScript: `NovaScript.run(...)`.
2. **Fotogramas:** el script es una tarea del mapa (`PksScriptContext`, un `RpgTask`). En cada
   fotograma, después de los mensajes y antes de mover a los personajes, ejecuta instrucciones
   hasta que una espera o hasta 4.000 (un bucle sin esperas no cuelga el juego).
3. **Controles:** mientras corre, el jugador no se mueve (`keeps_controls`). `lock` además
   congela a los NPC.
4. **Al acabar:** con `end`, `return` sin `call`, o al llegar a los datos. Si no hubo `release`,
   descongela a todos y devuelve el control solo.
5. **Errores al ejecutar:** un comando desconocido, una etiqueta que no existe, un objeto que no
   está… se avisan en la salida de Godot como `archivo.pks:línea: mensaje` (la línea del `.pks`) y
   el script sigue con la siguiente instrucción.
6. **Errores al compilar:** salen al cargar el `.pks` (`NovaScript.load_program`), como
   `archivo.pks: line N: mensaje`, y ese mapa no corre scripts.
7. **Caché:** cada `.pks` se compila una vez por partida (`NovaScript.clear_cache()` para recargar).
8. **Combates:** el script guarda dónde iba (`NovaScript.pending`: archivo, instrucción, pila de
   `call`, resultado de `compare`, mapa y NPC) y para. Al volver al mapa:
   - El mapa no repite `ON_TRANSITION` / `ON_LOAD` (`NovaScript.returning_from_battle`).
   - `NovaScript.resume_pending` crea el contexto otra vez, pone VAR_RESULT con el resultado
     (`NovaScript.battle_outcome`, que pone la escena de combate) y sigue.

## 12. API de GDScript

**`NovaScript` (todo estático):**

| Función | Qué hace |
|---|---|
| `load_program(ruta, recargar := false) -> PksProgram` | Compila un `.pks` (con caché). Si falla, `programa.error` |
| `run(mapa, ruta, etiqueta, npc := null) -> PksScriptContext` | Ejecuta una etiqueta como tarea del mapa |
| `get_flag(nombre)` / `set_flag(nombre, bool)` | Flags |
| `get_var(nombre)` / `set_var(nombre, int)` | Vars |
| `trainer_defeated(TRAINER_X)` / `set_trainer_defeated(TRAINER_X, bool)` | Entrenadores |
| `trainer_data(TRAINER_X) -> TrainerData` | Sus datos |
| `value(texto) -> int` / `raw_value(texto) -> int` | Calcular un argumento (sección 2) |
| `species_id(texto)` / `item_id(texto)` / `move_id(texto)` | `SPECIES_X` → id (sección 6) |
| `weather_kind(WEATHER_X) -> int` | Clima (sección 7) |
| `movement_action(nombre) -> int` | `walk_left` → `MOVEMENT_ACTION_*` |
| `format_text(texto) -> String` | Texto de pokeemerald → texto de la caja (sección 5) |
| `set_string_var(STR_VAR_N, texto)` | Rellenar un STR_VAR |
| `register_command(nombre, func(ctx, args))` | Comando nuevo |
| `register_special(nombre, func(ctx))` | Especial nuevo |
| `register_placeholder(nombre, func())` | `{NOMBRE}` en los textos |
| `register_constant(nombre, valor)` | Constante nueva |
| `find_object(mapa, id)` | Objeto por Local Id, nombre o `OBJ_EVENT_ID_PLAYER` |
| `NOVA_MOVEMENTS` | Movimientos de Nova que no son de pokeemerald (`emote_note`, `emote_ellipsis`) |

**Cinemáticas desde GDScript:**

| Qué | Cómo |
|---|---|
| La cámara de evento | `map.event_cam()` (`RpgEventCamera`): `unbind()`, `move_to(punto, fotogramas, suavizado)`, `return_to_player(f, s)`, `bind()`, `shake(amplitud, f)`, `is_moving()`, `point()`, `RpgEventCamera.object_point(obj)` |
| Un globo | `map.field_effects.start_emotion_bubble(obj, RpgFieldEffects.EMOTION_QUESTION)` (devuelve el efecto: `alive`); `emotion_bubbles(obj)` |
| Los disparadores | `map.coord_events` (`RpgCoordEvent`: `covers(casilla)`, `can_trigger()`) |
| Rutas de andar | `PksCommands.walk_route(desde, hasta, eje, velocidad)`, `PksCommands.approach_route(desde, objetivo, velocidad)` (nombres de movimientos) |
| `clear_cache()` / `clear_temp()` | Olvidar los programas / borrar los temporales |
| `pending`, `battle_outcome`, `returning_from_battle` | Estado de los combates (sección 11) |

**`PksScriptContext`**, el `ctx` de los comandos:

| Miembro | Qué es |
|---|---|
| `map` | El mapa |
| `object` | Con quién se habla |
| `program` | El `PksProgram` |
| `data` | Diccionario libre |
| `comparison` | Resultado del último compare |
| `goto_label(e)`, `call_label(e)`, `do_return()`, `finish()`, `release_all()` | Control del flujo |
| `start_movement(obj, [nombres])`, `movement_finished(obj)` | Movimientos |
| `start_battle(info, resultado_si_nadie)` | Pedir un combate |
| `fail(mensaje)` | Avisar de un error con la línea del `.pks` |

Valores que devuelve un comando:
- `null`: sigue con la siguiente instrucción;
- `Callable -> bool`: espera hasta que devuelva `true`;
- `PksScriptContext.STOP`: el script se para.

**`PksProgram`:**

| Miembro | Qué es |
|---|---|
| `labels` | Etiqueta → índice |
| `ops` | Las instrucciones |
| `text(etiqueta)`, `movement(e)`, `mart(e)`, `map_scripts(e)`, `map_script_table(e)` | Lo que hay detrás de una etiqueta |
| `error` | El error de compilación |
| `source_inc` | El ensamblador generado |

**`PksCompiler.compile(texto, opciones) -> {ok, output, error}`:** las opciones son las de
Poryscript (`optimize`, `line_markers`, `path`, `switches`, `font_config`, `command_config`,
`font_id`, `max_line_length`).
