# Scripts de eventos (.pks)

Los NPC, los objetos del mapa y los mapas se programan con scripts **`.pks`**, que se escriben en
el lenguaje de [Poryscript](https://github.com/huderlem/poryscript) (el de los hacks de pokeemerald),
con los comandos de pokeemerald hechos con Nova. Los scripts de pokeemerald y los ejemplos de
Poryscript sirven casi tal cual.

```
script MapTest_EventScript_Profesora {
    lock
    faceplayer
    if (flag(FLAG_MAPTEST_RECIBIO_EEVEE)) {
        msgbox("¿Qué tal con Eevee? ¡Cuídalo mucho!")
    } else {
        msgbox("¡Hola, {PLAYER}! ¿Quieres este Eevee?", MSGBOX_YESNO)
        if (var(VAR_RESULT) == YES) {
            givemon(SPECIES_EEVEE, 5)
            setflag(FLAG_MAPTEST_RECIBIO_EEVEE)
            msgbox("¡{PLAYER} ha recibido un Eevee!")
        }
    }
    release
    end
}
```

**Referencia completa** (cómo se reconocen los flags, las vars, las especies, los objetos y los
entrenadores, cada comando con sus argumentos y cómo se ejecuta todo):
[`SCRIPTING_REFERENCIA.md`](SCRIPTING_REFERENCIA.md).

El ejemplo completo es `scripts/maps/map_test.pks` del proyecto (el Pueblo de prueba), con:
- un entrenador;
- un Pokémon fijo;
- un regalo;
- el clima;
- un contador;
- tres eventos de mapa (cinemáticas): un PNJ que te ve al pisar unas casillas, una visita guiada al
  llegar al pueblo y dos vecinos que conversan (ver «Cinemáticas»).

## Empezar

1. **Crear el archivo:** `scripts/maps/<mapa>.pks` (cualquier carpeta vale).
2. **Darle el archivo al mapa:** en la escena del mapa (`RpgMap`), inspector > *Scripts* >
   **Script File**.
3. **Darle un script a un NPC:** en su `ObjectEvent`:
   - **Script Label:** la etiqueta del script (`MapTest_EventScript_Profesora`). Si tiene, manda
     sobre `Message`. Para un script de otro archivo: `res://scripts/comunes.pks:Etiqueta`.
   - **Local Id:** su número en el mapa, para `applymovement(3, ...)` o `removeobject(3)`. También
     se le puede nombrar por el nombre de su nodo: `applymovement(Profesora, ...)`.
   - **Event Flag:** si ese flag está puesto, el NPC no sale (los `FLAG_HIDE_*` de pokeemerald).
     `removeobject` lo pone.
4. **Probar:** al hablarle con A se ejecuta. Los errores de compilación salen en la salida de
   Godot con el archivo y la línea (`map_test.pks: line 12: ...`).

**Exportar el juego:** los `.pks` se leen como archivos, así que hay que incluirlos. En
*Project > Export > Resources > Filters to export non-resource files*, añade `*.pks`.

### Coloreado en VS Code

La extensión está en `tools/vscode/pks-language` (en el repositorio de Nova). Trae colores,
fragmentos (`script`, `msgbox`, `msgboxyesno`, `ifflag`, `trainerbattle`, `wildbattle`, `givemon`,
`mapscripts`, `eventoteve`, `camara`, `emote`, `fundido`) y cierre de llaves y comillas. Para instalarla:
- **Windows:** `powershell -ExecutionPolicy Bypass -File tools\vscode\pks-language\install.ps1`.
- **Linux o macOS:** `tools/vscode/pks-language/install.sh`.

Después, reinicia VS Code.

**Alternativa:** la extensión [Poryscript](https://marketplace.visualstudio.com/items?itemName=karathan.poryscript)
de VS Code entiende el mismo lenguaje. Con `"files.associations": {"*.pks": "poryscript"}` también
da autocompletado y errores al escribir.

## El lenguaje

Es el de Poryscript (su [README](https://github.com/huderlem/poryscript#poryscript-syntax-how-to-write-scripts)
lo explica entero).

**Sentencias de primer nivel:**
- `script`;
- `text`;
- `movement`;
- `mart`;
- `mapscripts`;
- `raw` (ensamblador de pokeemerald tal cual);
- `const`.

**Dentro de un script:**
- `if`, `elif`, `else`, `while`, `do...while`, `switch` y `break`/`continue`;
- etiquetas (`Etiqueta:`).

**Condiciones:**
- `flag(FLAG_X)`;
- `var(VAR_X) >= 3`;
- `defeated(TRAINER_X)`;
- comandos autovar como `if (checkitem(ITEM_POTION))`;
- combinadas con `&&`, `||` y `!`.

**Textos:**
- **`"..."`:** en varias líneas, cada salto es una línea y una línea en blanco empieza una página.
- **Saltos a mano:** `\n` y `\l` saltan de línea; `\p` cambia de página.
- **Marcadores:** `{PLAYER}`, `{STR_VAR_1}`…
- **`format("...")`:** ajusta el texto al ancho de la caja.

**Movimientos en línea:** `moves(walk_left * 3, face_down)`.

**Comentarios:** `//` o `#`.

### Flags y vars

Se guardan con la partida, en `PlayerData.flags`: `flag:NOMBRE`, `var:NOMBRE` y `trainer:TRAINER_X`.
**No hay que declararlos:** se nombran tal cual (`FLAG_MI_COSA`, `VAR_MI_COSA`).

| Nombre | Dura |
|---|---|
| `FLAG_*`, `VAR_*` | Siempre (se guardan). Las vars son números de 0 a 65535 |
| `FLAG_TEMP_*`, `VAR_TEMP_*` | Hasta que se cambia de mapa |
| `VAR_RESULT`, `VAR_0x8000`–`VAR_0x800F`, `STR_VAR_1`–`3` | En memoria (resultados de comandos, búferes de texto) |
| `defeated(TRAINER_X)` | Siempre (entrenadores vencidos) |

**Desde GDScript:**
- `NovaScript.get_flag("FLAG_X")` y `NovaScript.set_flag("FLAG_X", true)`;
- `NovaScript.get_var("VAR_X")` y `NovaScript.set_var("VAR_X", 3)`;
- `NovaScript.trainer_defeated("TRAINER_X")`.

### Constantes

Los argumentos pueden ser:
- **Números:** `5`, `0x10`.
- **Expresiones:** `VAR_BASE + 2`, `(A | B)`.
- **Constantes:**

| Constante | Qué es |
|---|---|
| `MSGBOX_*`, `YES`/`NO`, `TRUE`/`FALSE`, `B_OUTCOME_*`, `DIR_*`, `OBJ_EVENT_ID_PLAYER`, `MULTI_B_PRESSED` | Las de pokeemerald (`addons/nova_script/config/constants.json`) |
| `SPECIES_X` | La especie de Showdown: `SPECIES_MR_MIME` = `mrmime` |
| `ITEM_X` | El objeto de `GameItem`: `ITEM_POKE_BALL` = `pokeball` |
| `TRAINER_X` | El entrenador de `data/trainers/x.tres` (en minúsculas) |
| `WEATHER_X` | El clima: los de pokeemerald (`WEATHER_RAIN`, `WEATHER_DROUGHT` = sol intenso…) y los de Nova (`WEATHER_GUSTY_RAIN`, `WEATHER_BLIZZARD`…) |
| `const X = ...` | Las del propio `.pks` |

**Constantes propias del juego:** `NovaScript.register_constant("MI_CONSTANTE", 7)`.

## Comandos

Tienen los nombres y argumentos de pokeemerald (`asm/macros/event.inc`), salvo donde se dice.

### Flujo
| Comando | Qué hace |
|---|---|
| `end` / `return` | Acaba el script / vuelve del `call` |
| `goto(L)` / `call(L)` | Salta / llama a una etiqueta |
| `goto_if_set(F, L)`, `goto_if_unset`, `call_if_set`, `call_if_unset` | Según un flag |
| `compare(A, B)` + `goto_if_eq(L)` (`lt`, `le`, `gt`, `ge`, `ne`) | Comparar y saltar (también `goto_if_eq(VAR, VALOR, L)`) |
| `switch(VAR)` / `case(VALOR, L)` | Los de pokeemerald (los `switch` de Poryscript se convierten en esto) |
| `delay(N)` | Espera N fotogramas |

### Mensajes
| Comando | Qué hace |
|---|---|
| `msgbox(TEXTO[, TIPO])` | Mensaje. `MSGBOX_DEFAULT`; `MSGBOX_NPC` (lock, faceplayer, mensaje, release); `MSGBOX_SIGN`; `MSGBOX_YESNO` (Sí/No: `VAR_RESULT` = `YES` o `NO`) |
| `message(TEXTO)` + `waitmessage` | Mensaje que se queda escrito (para preguntar debajo); `closemessage` lo cierra |
| `waitbuttonpress` | Espera a A o B |
| `yesnobox(X, Y)` | Sí/No → `VAR_RESULT` |
| `multichoice(X, Y, "Op1\|Op2\|Op3", B_NO_CANCELA)` | Lista → `VAR_RESULT` = la opción (o `MULTI_B_PRESSED` con B). **Nova:** las opciones son un texto separado por `\|` |
| `bufferstring(STR_VAR_N, TEXTO)`, `bufferspeciesname(STR_VAR_N, SPECIES)`, `bufferitemname`, `buffernumberstring(STR_VAR_N, VAR)` | Texto para `{STR_VAR_N}` |

### Personajes
| Comando | Qué hace |
|---|---|
| `lock` / `lockall` | Para al jugador y congela a los demás (`lock`: menos a con quien se habla) |
| `release` / `releaseall` | Los suelta y devuelve el control. Si el script acaba sin release, se suelta solo |
| `faceplayer` | Con quien se habla mira al jugador |
| `applymovement(ID, MOVIMIENTO)` + `waitmovement(ID)` | Movimientos (`walk_left`, `jump_2_down`, `face_up`, `emote_exclamation_mark`… los 159 de pokeemerald); `waitmovement(0)` espera a todos |
| `turnobject(ID, DIR_X)` | Girarlo |
| `removeobject(ID)` | Quitarlo (y poner su Event Flag) |
| `setobjectxy(ID, X, Y)` | Moverlo de casilla |

**El `ID`:**
- el Local Id;
- el nombre del nodo;
- `OBJ_EVENT_ID_PLAYER` para el jugador.

### Combates
| Comando | Qué hace |
|---|---|
| `trainerbattle_single(TRAINER_X, INTRO, DERROTA[, SCRIPT_DESPUÉS])` | Si ya está vencido, sigue. Si no: dice INTRO, combate (DERROTA es lo que dice al perder) y, si se gana, queda vencido. Tras el combate el script acaba (o va a SCRIPT_DESPUÉS). Su música de «te ha visto» suena desde INTRO y su sprite sale en el combate (los suyos o los de su `class_id`) |
| `trainerbattle_two_trainers(TRAINER_A, INTRO_A, DERROTA_A, TRAINER_B, INTRO_B, DERROTA_B[, SCRIPT_DESPUÉS])` | Combate doble contra dos entrenadores a la vez: habla cada uno, salen los dos, cada uno saca a su primer Pokémon y al ganar quedan vencidos los dos (premio sumado). Si los dos ya estaban vencidos, sigue |
| `trainerbattle_no_intro(TRAINER_X, DERROTA)` | Igual, sin texto de inicio |
| `setwildbattle(SPECIES_X, NIVEL[, ITEM_X])` + `dowildbattle` | Combate salvaje. **Al volver, el script sigue** con `VAR_RESULT` = `B_OUTCOME_WON`, `LOST`, `RAN`, `DREW` o `CAUGHT` |
| `setflag(FLAG_NO_BALLS)` … `clearflag(FLAG_NO_BALLS)` | Combates de evento sin Poké Balls (`BTL_SETUP_FLAG_NO_BALLS` de B2W2): la mochila dice que no se pueden usar y no se gastan. Quítala después del combate |

**Los entrenadores** son recursos `TrainerData` en `data/trainers/<id>.tres`: clase, nombre,
equipo (texto de Showdown), premio, frase de derrota y formato. Se crean desde el FileSystem:
clic derecho > *Create New* > *Resource* > *TrainerData*.

**Entrenadores que te ven** (como B2W2, `event_trainer_eye.c`): en el NPC, `trainer_type`
(`NORMAL` mira al frente, `TODAS_DIRECCIONES` a los cuatro lados) y `trainer_range` (casillas). Al
verte suena su música de «te ha visto», sale el «!», viene hasta ti y corre **su mismo script**
(`lock`, `faceplayer`, `trainerbattle_single…`): el entrenador es el del primer `trainerbattle_*` de su
script. Sin script, basta con poner `trainer = TRAINER_X` en el NPC: lucha con las frases de su
`TrainerData` (`intro_text`, `lose_text`, `after_text`). Vencido, ya no te ve. Todo en
[`docs/ENTRENADORES.md`](ENTRENADORES.md) (también en los mapas 3D).

### Medallas
| Comando | Qué hace |
|---|---|
| `setbadge(N)` | Da la medalla N (`TrainerCardAddBadge` de B2W2): 0-7 o `BADGE_BASIC`, `BADGE_TOXIC`, `BADGE_INSECT`, `BADGE_BOLT`, `BADGE_QUAKE`, `BADGE_JET`, `BADGE_LEGEND`, `BADGE_WAVE` (`GameBadges`). Se ve en la FICHA del menú |
| `checkbadge(N)` | `VAR_RESULT` = 1 si la tiene, 0 si no (`TrainerCardHasBadge`) |
| `clearbadge(N)` | La quita |
| `playfanfare(MUS_OBTAIN_BADGE)` + `waitfanfare` | La fanfarria de la medalla (`SEQ_ME_BADGE`, `audio/me/badge.ogg`) |

El líder de ejemplo (Gimnasio de Prueba, `scripts/maps/gimnasio_prueba.pks`) lo usa todo: medalla,
fanfarria y la MT83 de premio. `special(GetBadgeCount)` cuenta las medallas.

### Pokémon, objetos y dinero
| Comando | Qué hace |
|---|---|
| `givemon(SPECIES_X, NIVEL[, ITEM_X])` | Lo da: `VAR_RESULT` 0 = al equipo, 1 = al PC, 2 = no cabe |
| `getpartysize` | `VAR_RESULT` = Pokémon del equipo |
| `setmonexp(PUESTO, EXP)` | **Nova:** el Pokémon de ese puesto del equipo (0 = el primero) pasa a tener esa experiencia total y su nivel |
| `setmonexpleft(PUESTO, PUNTOS)` | **Nova:** le deja a PUNTOS de subir de nivel, sin cambiarlo (`getpartysize` + `setmonexpleft(VAR_RESULT - 1, 1)`: al último que llegó le falta 1 punto) |
| `giveitem(ITEM_X[, N])` | Lo da con «¡Has obtenido X!» (`VAR_RESULT` 1 si cupo) |
| `finditem(ITEM_X[, N])` | Un objeto del suelo: «¡X encontró Y!», lo quita del mapa y pone su `event_flag` (si no cabe, se queda). `VAR_RESULT` 1 si lo cogió. Un objeto oculto es un ObjectEvent sin gráfico con el mismo script |
| `pokemart(Lista)` | Abre la tienda (`ShopScreen`, COMPRAR / VENDER) con los objetos de `mart Lista { ITEM_X ... ITEM_NONE }` y espera a que se cierre |
| `additem`, `removeitem`, `checkitem`, `checkitemspace` `(ITEM_X[, N])` | Sin mensaje; `VAR_RESULT` 1/0 |
| `addmoney(N)`, `removemoney(N)`, `checkmoney(N)` | Dinero (`checkmoney`: `VAR_RESULT` 1 si llega) |

### Clima
| Comando | Qué hace |
|---|---|
| `setweather(WEATHER_X)` | Lo elige para este mapa |
| `doweather` | Lo pone, con su fundido |
| `resetweather` | Vuelve al del mapa |

**Cuánto dura:** el clima de script dura mientras se esté en el mapa, también al volver de un
combate. Para que dure siempre, guárdalo en una var y ponlo en `MAP_SCRIPT_ON_TRANSITION` (como
hace la Meteoróloga del Pueblo de prueba). El clima forzado del menú DEBUG manda sobre todo.

### Estaciones (B2W2)
| Comando | Qué hace |
|---|---|
| `getseason(VAR)` | La estación del mundo en la var (0 primavera … 3 invierno) |
| `setseason(SEASON_X)` | La fuerza y la pone ya, sin cartel (`SEASON_SPRING`, `_SUMMER`, `_AUTUMN`, `_WINTER`) |
| `resetseason` | Vuelve a la del reloj (por mes) |
| `seasonbanner` | Enseña el cartel de la estación y espera |

Ver `docs/SEASONS.md`.

### Sonido y especiales
| Comando | Qué hace |
|---|---|
| `playbgm(MUS_X, TRUE)`, `savebgm(MUS_X)`, `fadenewbgm(MUS_X)`, `fadedefaultbgm`, `fadeoutbgm(V)` / `fadeinbgm(V)` | Música (`MUS_X` es `data/music/x.tres`) |
| `playfanfare(item)` + `waitfanfare` | Fanfarria de `audio/me/` con la música pausada |
| `fadescreen(FADE_TO_BLACK)`, `fadescreenspeed(FADE_X, V)` | Funde la pantalla a negro o blanco y espera |
| `warp(MAP_X, X, Y)`, `warpsilent(...)` | Viaja a otro mapa (a una casilla, a un warp por su nombre o al centro); el script acaba |
| `setrespawn`, `setrespawn(MAP_X, X, Y[, DIR[, ENFERMERA]])` | Dónde reaparece el jugador al perder (sin argumentos: aquí, y quien habla es la enfermera; `docs/PERDER_CENTRO.md`) |
| `dofieldeffect(FLDEFF_POKECENTER_HEAL)` + `waitfieldeffect(…)` | La máquina del Centro Pokémon con las Balls y la fanfarria |
| `checkpartymove(MOVE_X)` | `VAR_RESULT` = puesto del Pokémon que lo sabe (6 si ninguno) |
| `addobject(ID)`, `showobjectat(ID, MAP_X)`, `hideobjectat(ID, MAP_X)` | Hace salir, muestra u oculta un objeto del mapa |
| `playse(SE_X)` | Efecto del mapa (`SE_WALL_HIT` = el `wall_hit` de `RpgMap.sound_effects`; si no, `audio/sfx/field/wall_hit.ogg`) |
| `playmoncry(SPECIES_X, 0)` + `waitmoncry` | Grito |
| `special(Nombre)` / `specialvar(VAR, Nombre)` | Funciones del juego. Vienen `HealPlayerParty`, `GetBattleOutcome`, `GetPlayerFacingDirection`, `ShowPokemonStorageSystemPC` (el PC) y `GetBadgeCount` |

### Cinemáticas (eventos de mapa de B2W2)
Los momentos en los que pasa algo en el mapa: la cámara va a otro personaje, sale un globo «!», el
PNJ viene hasta ti, hablan, suena una música de evento... Cómo son en Black 2 / White 2 y sus
patrones: `docs/guia_claude/11_eventos_mapa.md`.

| Comando | Qué hace |
|---|---|
| `camerafree` | La cámara deja de seguir al jugador (se queda donde está) |
| `cameramoveto(ID, FOTOGRAMAS[, SUAVIZADO])` | Va a enfocar a un PNJ (o a `OBJ_EVENT_ID_PLAYER`). No espera |
| `cameramovetoxy(X, Y, FOTOGRAMAS[, SUAVIZADO])` / `cameramoveby(DX, DY, ...)` | A una casilla / tantas casillas desde donde está |
| `camerawait` | Espera a que la cámara llegue |
| `camerareturn(FOTOGRAMAS[, SUAVIZADO])` | Vuelve al jugador y le sigue otra vez al llegar (no espera: `camerawait`) |
| `camerabind` | Vuelve a seguir al jugador, de golpe |
| `camerashake(AX, AY, FOTOGRAMAS)` | Tiembla y espera |
| `emote(ID, EMOTE_X[, FALSE])` | Globo sobre su cabeza (`EMOTE_EXCLAMATION`, `_QUESTION`, `_NOTE`, `_ELLIPSIS`, `_HEART`), con su sonido; espera a que se vaya (con `FALSE`, no) |
| `walkto(ID, X, Y[, EJE[, VELOCIDAD]])` | Anda hasta la casilla, primero en horizontal (`AXIS_X_FIRST`) o en vertical (`AXIS_Y_FIRST`). Velocidad: `SPEED_NORMAL`, `_SLOW`, `_FAST`, `_FASTER`. No espera: `waitmovement` |
| `approachplayer(ID[, VELOCIDAD])` | Anda hasta la casilla de al lado del jugador y le mira |
| `faceobject(A, B)` / `faceeachother(A, B)` | A mira a B / se miran los dos (también el jugador) |
| `hideobject(ID)` / `showobject(ID)` | Lo oculta / lo enseña sin quitarlo |

**Suavizado:** `CAMERA_LINEAR` (el de B2W2, por defecto), `CAMERA_SMOOTH`, `CAMERA_EASE_IN`,
`CAMERA_EASE_OUT`. **Fotogramas:** 60 por segundo. **Al acabar el script**, la cámara vuelve sola al
jugador. La cámara de pokeemerald también vale: `special(SpawnCameraObject)`,
`applymovement(OBJ_EVENT_ID_CAMERA, moves(walk_up * 3))`, `waitmovement(OBJ_EVENT_ID_CAMERA)` y
`special(RemoveCameraObject)`.

**Movimientos para eventos** (en `applymovement`/`moves`): `emote_exclamation_mark`,
`emote_question_mark`, `emote_heart` y los de B2W2 `emote_note` y `emote_ellipsis` (esperan a que se
vaya el globo); `face_player`, `face_away_player`; `jump_*`, `jump_in_place_*`; `set_invisible` /
`set_visible`.

**Lo de siempre que sirve en un evento:** `lockall`/`releaseall`, `playbgm(MUS_EVENT_FOLLOW_ME, FALSE)`
+ `fadedefaultbgm` (música de evento y vuelta a la del mapa; vienen `MUS_EVENT_FOLLOW_ME` y
`MUS_EVENT_EMOTION`, de B2W2), `fadescreen`, `setobjectxy`, `addobject`, `removeobject`, `delay`.

```
script Mapa_EventScript_TeVe {
    lockall
    camerafree
    cameramoveto(LOCALID_PNJ, 40, CAMERA_SMOOTH)
    camerawait
    applymovement(LOCALID_PNJ, moves(emote_exclamation_mark))
    waitmovement(LOCALID_PNJ)
    playbgm(MUS_EVENT_FOLLOW_ME, FALSE)
    approachplayer(LOCALID_PNJ)
    camerareturn(60, CAMERA_SMOOTH)
    waitmovement(LOCALID_PNJ)
    camerawait
    msgbox("¡Eh, tú! ¡Espera!")
    closemessage
    setflag(FLAG_MAPA_TEVE)
    fadedefaultbgm
    releaseall
    end
}
```

### Disparadores de casillas
Para que un evento salte **al pisar unas casillas** (las coord_events de pokeemerald, los
«triggers» de B2W2), pon en la escena del mapa un nodo con el script
`addons/nova_rpg/rpg_coord_event.gd` (**RpgCoordEvent**) sobre la primera casilla:

| Campo | Para |
|---|---|
| `script_label` | El script que corre (del `script_file` del mapa, o `res://otro.pks:Etiqueta`) |
| `size` | Casillas que ocupa (ancho, alto) |
| `trigger_var` + `trigger_value` | Solo si la var vale eso (vacía = siempre). El script cambia la var para no repetirse |
| `done_flag` | Si el flag está puesto, no salta (el script lo pone: una sola vez) |

Salta al acabar un paso dentro, antes de los warps y los encuentros. En el editor se ve como un
recuadro verde.

## Scripts del mapa (mapscripts)

```
mapscripts MapTest_MapScripts {
    MAP_SCRIPT_ON_TRANSITION {
        if (var(VAR_MAPTEST_CLIMA) == 1) { setweather(WEATHER_RAIN) }
    }
    MAP_SCRIPT_ON_FRAME_TABLE [
        VAR_TEMP_0, 0 {
            lockall
            msgbox("¡Bienvenido!")
            setvar(VAR_TEMP_0, 1)
            releaseall
        }
    ]
}
```

| Tipo | Cuándo |
|---|---|
| `MAP_SCRIPT_ON_TRANSITION`, `MAP_SCRIPT_ON_LOAD` | Al llegar al mapa (cargar, warp o conexión), antes de poner el clima. Corren enteros al instante, sin mensajes ni esperas. Al volver de un combate no corren: el mapa sigue como estaba |
| `MAP_SCRIPT_ON_FRAME_TABLE` | Cada fotograma con el jugador libre: si la var vale lo indicado, corre ese script. Tiene que cambiar la var, o se repetiría. Es el sitio de los eventos **al entrar en el mapa** (como las condiciones de los scripts de entrada de B2W2); una fila también puede ir a una etiqueta: `VAR_X, 1: Mapa_EventScript_Llegada` |

**Cuáles se usan:** los primeros `mapscripts` del archivo, u otros con *Map Scripts Label* del
mapa. **Al llegar** se borran los `FLAG_TEMP_*`, los `VAR_TEMP_*` y el clima de script.

## Añadir comandos (sin tocar el addon)

Desde el juego, por ejemplo en un autoload o en el script del mapa:

```gdscript
# Comando nuevo: curar(TEXTO). Un comando recibe el contexto y los argumentos (textos).
NovaScript.register_command("curar", func(ctx: PksScriptContext, args: Array) -> Variant:
	PlayerData.current.heal_party()
	return null)          # null = sigue; un Callable -> bool = espera; PksScriptContext.STOP = para

# special(AbrirTienda): lo que devuelva va a la var de specialvar.
NovaScript.register_special("AbrirTienda", func(ctx: PksScriptContext) -> Variant:
	return 0)

# {RIVAL} en los textos.
NovaScript.register_placeholder("RIVAL", func() -> String: return "Matís")
```

**Ayudas dentro de un comando:**
- `NovaScript.value(arg)`: el número de un argumento.
- `ctx.program.text(etiqueta)`: un texto del programa.
- `ctx.map`: el mapa.
- `ctx.object`: con quién se habla.
- `ctx.fail("mensaje")`: avisar de un error con la línea.

**Coloreado de los comandos nuevos:** añádelos a `EXTRA_COMMANDS` en
`tools/script/build_vscode_grammar.py` y lanza ese script.

**Comandos para todos los proyectos:** van en `addons/nova_script/runtime/pks_commands.gd` (ver
`docs/guia_claude/05_scripting.md`).

## Desde GDScript

```gdscript
var p := NovaScript.load_program("res://scripts/maps/map_test.pks")   # compila (con caché)
NovaScript.run(map, "res://scripts/maps/map_test.pks", "MapTest_EventScript_Contador", npc)
var r := PksCompiler.compile(texto)    # {"ok", "output" (ensamblador .inc), "error"}
```

**Los combates:** un script los pide con la señal `RpgMap.battle_requested(info)`. El mapa del
juego los empieza; en la plantilla lo hace `map_test.gd`, `_on_battle_requested`. Al volver,
`NovaScript.resume_pending` retoma el script, y la escena de combate pone el resultado en
`NovaScript.battle_outcome`.

## Diferencias con pokeemerald

- **Mensajes:** `msgbox` (MSGBOX_DEFAULT) deja la caja abierta tras la pulsación, como pokeemerald,
  hasta `release`, `closemessage`, el final del script, un combate o el siguiente mensaje. Si el
  script sigue con otra cosa (un combate a mano, un movimiento largo), pon `closemessage` antes.
- **Globos (`emote_*`):** la acción acaba cuando el globo se va (como los `ACMD_MARK_WAIT_*` de
  B2W2); en pokeemerald acababa al momento y el globo se quedaba solo.
- **Opciones de `multichoice`:** se escriben en el propio script (`"A|B|C"`) en vez de usar las
  listas `MULTI_*` del juego.
- **Comandos de la GBA:** los de memoria, gráficos y BG (`setmetatile` (los tiles de Nova no tienen número de metatile), `giveegg` (el equipo aún no tiene huevos), `loadword`,
  `special(DoSomethingBg)`…) no existen. Un comando que no existe da error con su línea y el script
  sigue.
- **Comandos que faltan** (lista en `docs/PENDIENTES.md`): warps (`warp`), tiendas (`pokemart`),
  combates dobles, `setrespawn`, sonido de fondo (`playbgm`)…
