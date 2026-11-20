# La presentación del profesor (nueva partida de B2W2)

Cómo es en Black 2 / White 2 (pokebw2, overlays 162, 294 y 279) y qué se ha replicado en la
plantilla (`NewGameIntro`, `scripts/system/new_game_intro.gd` y sus pasos en
`scripts/system/new_game_intro/steps/`). Uso: [`docs/NEW_GAME_INTRO.md`](../NEW_GAME_INTRO.md).
La elección de chico o chica tiene su guía: [07_eleccion_genero.md](07_eleccion_genero.md); la
pantalla de nombres: [08_pantalla_nombres.md](08_pantalla_nombres.md).

## Quién lanza qué

| Archivo | Qué hace |
|---|---|
| `src/ov162/game_start.c` (`NewGame_Init`, `NewGame_Main`) | Crea la partida nueva, **precarga** los sonidos de la presentación (`INTRO_SOUNDS`) y de la pantalla de nombres, carga el grito de la presentación (`PokeVoice_Load(SPECIES_CINCCINO…)`) y encadena: presentación (modo START) → pantalla de nombres (ov280) → presentación (modo PLAYER_NAMED) → si «No», otra vez nombres → nombre del rival → presentación (RIVAL_NAMED) → `NewGame_Exit` (copia jugador y rival a la partida y entra al juego por `GAME_ENTRYPOINT_OPENING`) |
| `src/ov279/new_game.c` | Solo rellena la mochila nueva (Xtransceptor según el género, Pal Pad) y el Radar de Sueños: no tiene nada de la escena |
| `src/ov294/intro.c` | El proceso: crea gráficos, fuente, mensajes, sprites MCSS, modelo 3D y partículas; cada fotograma `IntroCmd_Update` y dibuja. `INTRO_SOUNDS` = NAGERU, BOWA2, OPEN2, KON, TOUJOU_INTRO, BGM_STARTING, BGM_STARTING2 |
| `src/ov294/intro_script.c` + `include/demo/intro_script.h` | Los guiones: listas de comandos `{cmd, args[4], runNext}`. Un comando corre hasta que devuelve TRUE; con `runNext` el siguiente empieza en el mismo fotograma (corren a la vez) |
| `src/ov294/intro_cmd.c` | Los comandos (`IntroCmd_*`) |
| `src/ov294/intro_mcss.c` | Los sprites (profesor y Pokémon): moverse en x, caer en y, transparencia, animación de reposo |
| `src/ov294/intro_msg.c` | La caja de texto, letra a letra, y el menú Sí / No |
| `src/ov294/intro_particle.c` | Partículas (recurso 6 de `ARCID_BTLV_EFFVM_PARTICLES`, las del combate), 3 emisores en un punto |
| `src/ov294/intro_graphic.c` | Fondos: BG 3 fijo, **BG 2 se desplaza 1 píxel a la derecha cada fotograma** (`IntroBG_Update`) |
| `src/ov294/intro_g3d.c` | El modelo de la elección de chico o chica (ver guía 07) |
| `src/gfl/fade.c` | `GFL_FadeSet(modo, inicio, fin, slowness)`: el brillo va de 1 en 1 cada `slowness` + 1 fotogramas (16 pasos: slowness 2 = 48 fotogramas, 6 = 112). Con brillo negativo en modo «negro» la pantalla se va a **blanco** |

## La secuencia, paso a paso (modo START y siguientes)

Fotogramas a 60 por segundo. «a la vez» = `runNext`.

1. `sScriptBegin`: `LOAD_GRAPHICS` (fondos, paleta 2 en Black 2 / 1 en White 2), `LOAD_MESSAGES`
   (`TEXT_BANK_GAME_START`) y salta al guion del modo.
2. `sScriptGreeting`: `ADD_SPRITE` profesor (x 0, y 5,628) y Pokémon (Cinccino, x -5, oculto);
   `SAVE_START` (empieza a crear la partida en segundo plano); `FADE` desde negro 16→0
   slowness 2 (**48**); `BGM_PLAY SEQ_BGM_STARTING2` + `BGM_FADE_IN 90` a la vez; `WAIT 90`; dos
   `TALK` (saludo y «me llaman la profesora Pokémon»).
3. `sScriptPokemon`: `CLEAR_MESSAGE`; el profesor **se aparta**: `MOVE_SPRITE_X` 0,2 por fotograma
   hasta 8 (**40**) y espera a que acabe su animación; `SET_SPRITE_ANIMATION 2` (lanzar);
   `WAIT 52` → `SE_PLAY SEQ_SE_NAGERU`; `WAIT 60` → `SEQ_SE_KON`; `WAIT 26` → animación 1 y,
   **a la vez**: `SEQ_SE_BOWA2`, Pokémon visible, `PARTICLES` en (-0,4, 0,5) y `FADE` desde
   **blanco** (-16→0, slowness 6: **112**); luego `POKEMON_APPEAR` (`IntroCmd_PokemonAppear`):
   3 fotogramas, el Pokémon **cae** de 1 en 1 unidad hasta y = -11,5, `SEQ_SE_TOUJOU_INTRO`, cuando
   no suena nada se anima y **grita** (`PokeVoice_StartPlayback`), espera al grito. Dos `TALK`
   sobre los Pokémon. Después el Pokémon repite su animación cada 200 a 280 fotogramas
   (`IntroMcss_Update`) y se ve volteado (`sPokemonScale` x = -16).
4. `sScriptAboutYou`: `FADE_SPRITE` Pokémon (se va: alfa 31→0 de 2 en 2, **16**); el profesor
   vuelve (`MOVE_SPRITE_X` -0,2 hasta 0); `TALK` «háblame de ti»; `FADE_SPRITE` profesor (se va).
5. `sScriptGender`: modelo visible, `OPEN_MODEL` (`SEQ_SE_OPEN2`), `TALK` «¿chico o chica?»,
   `CHOOSE_GENDER` (←/→ `SEQ_SE_SELECT1`, A `SEQ_SE_DECIDE2`), `IF` chico → «eres un chico,
   ¿no?» / chica; `YES_NO` (cancelable): sí → `ASK_NAME`; no → `MODEL_BACK` y otra vez.
6. `sScriptAskName`: resultado `ENTER_NAME`, `TALK` «dime tu nombre», `SAVE_PAUSE`, `FADE` a negro
   (**48**), `END` → ov162 abre la pantalla de nombres.
7. `sScriptPlayerNamed` (la presentación otra vez, modo PLAYER_NAMED): profesor en el centro,
   `FADE` desde negro (48), `TALK` «¿te llamas X?» (dos textos según el género), `YES_NO`: sí →
   rival; no → `sScriptRenamePlayer` (a negro y otra vez nombres).
8. `sScriptAskRivalName` / `sScriptRivalNamed` / `sScriptRenameRival`: «¡qué nombre tan bonito!»,
   el profesor se va, se abre una **banda** (`OPEN_BAND`: filas copiadas poco a poco desde el
   centro) con el sprite del rival (`OBJ_FADE_IN`), su nombre igual que el del jugador.
9. `sScriptFarewell`: `OBJ_FADE_OUT`, `CLOSE_BAND`, el profesor aparece (`FADE_SPRITE` TRUE),
   `SAVE_WAIT` («Creando los datos…» si aún no ha acabado), dos `TALK` de despedida, el
   profesor se va.
10. `sScriptFinish`: `BGM_FADE_OUT 60` y a la vez `FADE` a negro slowness 6 (**112**); `END`.

Mensajes (`IntroMsg_UpdatePrint`): se escriben con la velocidad de texto de las opciones; A, B o el
táctil **mantenidos** aceleran; en las pausas A, B o un toque siguen (`SEQ_SE_MESSAGE`, que es mudo).
Mientras se escribe, `IntroCmd_Talk` cambia el sprite del profesor cada 6 fotogramas
(`counter % 12 < 6`) para mover la boca. El menú Sí / No se cancela con B (= No).

## Qué se ha replicado y cómo

La escena es una lista de pasos (`NewGameIntro.steps`, recursos `NewGameIntroStep`), igual que los
guiones de B2W2 son listas de comandos; cada paso corresponde a uno o varios comandos y lleva sus
tiempos como parámetros (en fotogramas de la DS):

| B2W2 | Paso de la plantilla |
|---|---|
| `FADE` | `IntroStepFade` (48 / 112) y `NewGameIntro.flash` para el destello blanco |
| `BGM_PLAY` + `BGM_FADE_IN` / `BGM_FADE_OUT` | `IntroStepMusic` (`RpgMusic` con fundido) y `IntroStepFinish` |
| `WAIT` | `IntroStepWait` |
| `TALK` | `IntroStepMessage` (letra a letra, `professor_talk_frame` cada 6) |
| `MOVE_SPRITE_X`, `FADE_SPRITE`, `ADD_SPRITE` | `IntroStepProfessor` (mover 40, fundidos 16) |
| `sScriptPokemon` + `POKEMON_APPEAR` + `PARTICLES` | `IntroStepPokemon`: los mismos 52 / 60 / 26 / 112, caída, `TOUJOU`, grito, repetición de la animación cada 200–280 y volteado. Añadido: la Ball se ve volar (en B2W2 va dentro del sprite del profesor) con la hoja y el giro del combate, un bote al tocar el suelo y el destello de `BallBurst` en lugar de las partículas del combate de la DS |
| `sScriptGender` | `IntroStepGender` → `NewGameIntro.choose_appearance()` (GenderSelect) |
| `sScriptAskName` / `PlayerNamed` / `RenamePlayer` | `IntroStepName` (fundidos de 48, `NameInputScreen` como capa, «¿te llamas X?» y vuelta) |
| `sScriptFarewell` / `sScriptFinish` | `IntroStepMessage` + `IntroStepProfessor` + `IntroStepFinish` |
| BG 2 que se desplaza | `scroll_texture` / `scroll_speed` (vacío por defecto: el BG 2 no está extraído) |

Sonidos: `tools/rpg/build_intro_sounds.py` saca `SEQ_SE_NAGERU`, `KON`, `BOWA2` y `TOUJOU_INTRO`
con `nds_sseq.render` a `audio/sfx/ui/intro_{throw,land,burst,appear}.ogg`. Necesita la ruta de
pokebw2 si no está al lado (en un worktree: `python3 tools/rpg/build_intro_sounds.py
/ruta/a/pokebw2`).

**No** se ha copiado (es contenido del juego, no efectos de sistema): el sprite y el nombre de la
profesora, Cinccino, los textos de `game_start`, la música `SEQ_BGM_STARTING2`, el rival y su
banda (no hay rival en la plantilla: si lo quieres, un `IntroStepScene` con su nombre) y la
creación de la partida en segundo plano (`SAVE_*`; la plantilla guarda al jugar).

## Trampas

- El destello blanco tapa la pantalla entera al principio (brillo +16): el destello de la Ball se ve
  según se va el blanco. `flash_strength` lo suaviza si se quiere ver más.
- `IntroStepName` cierra la elección de chico o chica con la pantalla ya en negro; las pruebas
  comprueban que no se ve en la despedida.
- Las pruebas (y `test_mvp_screens`, `test_gender_select`) buscan `NameInputScreen` y
  `PksChoiceBox` como **hijos directos** de la presentación: `ask_name` y `ask` los añaden así.
- `speed` acelera todo (las pruebas usan 3–4 en las vueltas que no miden tiempos).

Prueba: `tests/test_new_game_intro.tscn` (sonda `tests/data/new_game_intro_probe.gd.txt`).
