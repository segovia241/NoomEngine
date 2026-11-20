# Eventos de mapa (cinemáticas): cómo son en B2W2 y cómo se replican

Los momentos en los que, en el mapa, «pasa algo»: se bloquea el control, la cámara deja de seguir
al jugador y va a enfocar a otro personaje, sale un globo «!», el PNJ viene hasta ti, hablan, suena
una música de evento, la pantalla se funde, aparecen o desaparecen personajes y al final la cámara
vuelve y se devuelve el control. Esta guía cuenta de dónde sale cada pieza en pokebw2, qué patrones
usan los scripts del juego y cómo se escriben en `.pks`.

Uso de los comandos: [`docs/SCRIPTING.md`](../SCRIPTING.md) (sección «Cinemáticas») y la referencia
completa en [`docs/SCRIPTING_REFERENCIA.md`](../SCRIPTING_REFERENCIA.md). Cómo se amplía el sistema de
scripts en general: [`05_scripting.md`](05_scripting.md).

## Dónde mirar en pokebw2

| Qué | Dónde |
|---|---|
| Scripts de cada zona (desensamblados, legibles) | `res/field/scripts/<zona>.s`; los de entrada al mapa, `init_<zona>.s` |
| Macros de los comandos | `include/asm/field_script.inc` |
| Número → comando → función C | `tools/script/field_commands.json` (660 comandos: `handler`, `args`) |
| Cámara de evento | `src/ov036/scrcmd_camera.c` (comandos) y `field_camera_anime.c` (la interpolación) |
| Movimientos de los personajes (`Move N` de los scripts) | `src/ov036/field_actor_movedata.c`: `ACTOR_ACTION_COMMAND_TABLES` (el índice es el `N`); nombres en `include/field/field_acmd.h` |
| Globos de emoción | `src/ov036/fldeff_emotion_bubble.c` («fldeff_gyoe.c» en la ROM); gráficos, `res/field/effects/field_effect/050`–`053/sisen_ef.png` |
| Andar hasta una casilla | `src/ov036/scrcmd_field_actor.c`: `Scrcmd_FieldActor_ActorWalkRoute` (con rodeos) |
| Música | `src/ov036/scrcmd_sound.c` (`BGMPlay`, `BGMChangeMap`, `MEPlay`) |
| Disparadores de casillas y scripts de entrada | `res/field/events/<zona>.json`: `triggers` (script, var, value, rectángulo) e `init_scripts` |

**Cuidado:** `res/` de pokebw2 es de **solo lectura** y los textos de los scripts son del juego: se
leen para saber qué comandos se usan, no se copian.

## Los comandos de B2W2 que importan

Cuántas veces sale cada uno en los 1.289 `.s` de `res/field/scripts` (un `grep` y `uniq -c`):

| Comando de B2W2 | Usos | Qué hace | En `.pks` |
|---|---|---|---|
| `ActorsPauseAll` / `ActorsUnpauseAll` | 3.404 | Para a todos (y al jugador) / los suelta | `lockall` / `releaseall` |
| `ActorSetEyeToEye` | 1.928 | El PNJ con quien hablas te mira | `faceplayer` |
| `ActorMsg` + `LastKeyWait` + `MsgWinCloseAll` | 2.864 | Mensaje del PNJ, esperar A, cerrar | `msgbox(...)` + `closemessage` |
| `ActorCmdExec` + `ActorCmdWait` | 3.571 / 2.497 | Lista de movimientos (`Move N, veces`) y esperar | `applymovement` + `waitmovement` |
| `Move 75` (`ACMD_MARK_WAIT_EXCL`) | 224 | Globo «!» con su sonido; espera a que se vaya | `moves(emote_exclamation_mark)` o `emote(ID, EMOTE_EXCLAMATION)` |
| `Move 159` / `160` / `161` | 85 / – / – | Globos «?», nota, «...» | `emote_question_mark`, `emote_note`, `emote_ellipsis` |
| `ActorWalkRoute id, x, z, eje, fotogramas, flags` | 536 | Andar hasta una casilla (primero un eje) | `walkto(ID, X, Y[, EJE[, VELOCIDAD]])`; hasta el jugador, `approachplayer(ID)` |
| `PlayerGetGPos` + `ActorWalkRoute` | | Venir hasta donde está el jugador | `approachplayer(ID)` |
| `EvCameraInit` + `EvCameraUnbind` | 136 | La cámara se suelta del jugador | `camerafree` |
| `EvCameraMoveTo pitch, yaw, dist, x, y, z, fotogramas` | 240 | Mover la cámara a un punto | `cameramoveto(ID, F)`, `cameramovetoxy(X, Y, F)`, `cameramoveby(DX, DY, F)` |
| `EvCameraWait` | 264 | Esperar a la cámara | `camerawait` |
| `EvCameraMoveToDefault f` / `EvCameraReturn f` | 67 / 25 | Volver a la posición de siempre | `camerareturn(F)` |
| `EvCameraRebind` + `EvCameraEnd` | 108 / 118 | Volver a seguir al jugador | `camerabind` (o lo hace `camerareturn` al llegar) |
| `EvCameraShake` | 9 | Temblor | `camerashake(AX, AY, F)` |
| `BGMPlay SEQ_BGM_E_*` | 51 | Música de evento (Hugh, Bianca, «acompáñame»...) | `playbgm(MUS_X, FALSE)` |
| `BGMChangeMap` | 48 | Vuelve a la música de la zona (fundido de 90/60) | `fadedefaultbgm` |
| `MEPlay SEQ_ME_*` + `MEWait` | 113 / 104 | Fanfarria | `playfanfare(x)` + `waitfanfare` |
| `FadeOutBlackQ` / `FadeInBlackQ` + `FadeWait`; `FadeEx` + `FadeExWait` | 93 / 103 / 293 | Fundidos | `fadescreen(FADE_TO_BLACK)` / `fadescreen(FADE_FROM_BLACK)` |
| `FlagReset EVENT_FLAG_x` + `ActorAdd id` | 165 | Aparece un PNJ oculto por su flag | `clearflag` + `addobject(ID)` |
| `ActorDelete id` + `FlagSet EVENT_FLAG_x` | 445 | Se va para siempre | `removeobject(ID)` |
| `Move 69` / `Move 70` (`ACMD_SET_HIDDEN_FLAG`...) | 101 / 56 | Ocultar / mostrar sin quitarlo | `moves(set_invisible)` / `hideobject(ID)` / `showobject(ID)` |
| `ActorSetGPos id, x, y, z, dir` | 495 | Poner a alguien en una casilla (tras un fundido) | `setobjectxy(ID, X, Y)` + `turnobject` |
| `VMSleep n` | | Esperar n fotogramas | `delay(n)` (×2: Nova va a 60 por segundo, B2W2 a 30) |

## Los patrones

Siete combinaciones que se repiten en los scripts de pokebw2 (se cita dónde verlas; los textos son
del juego y no se copian):

1. **Hablar con un PNJ** (casi todos los PNJ): `ActorsPauseAll`, `ActorSetEyeToEye`, `ActorMsg`,
   `LastKeyWait`, `MsgWinCloseAll`, `ActorsUnpauseAll`, `VMHalt`. En `.pks`: `lock`, `faceplayer`,
   `msgbox`, `release`, `end` (o `msgbox(..., MSGBOX_NPC)`).
2. **Disparador de casillas** (`triggers` de `res/field/events/aspertia_city.json`: 9 rectángulos,
   todos con `EVENT_WORK_0x40a1` y un valor): al pisar, corre el script si la var vale lo suyo, y el
   script la cambia al acabar (`aspertia_city.s`, `Script_18`, acaba con `WorkSetConst
   EVENT_WORK_0x40a1, 1` y `FlagSet`). Así la historia avanza: el siguiente disparador espera el 1.
   En Nova: un nodo `RpgCoordEvent` con `trigger_var`/`trigger_value` o `done_flag`.
3. **Te ven y vienen** (el rival en `aspertia_city.s`, líneas 750–755): `ActorCmdExec` con `Move 75` («!»)
   y `ActorCmdWait`; `BGMPlay SEQ_BGM_E_HUE`; `PlayerGetGPos 0x8021, 0x8022` y `ActorWalkRoute 0,
   0x8021, z, 1, 8, 0` (va a la columna del jugador); `ActorCmdWait`; mensajes; al final
   `BGMChangeMap`.
4. **Cámara de evento** (`aspertia_city.s`, alrededor de las líneas 1143–1173 y 1882–1898):
   `EvCameraInit`, `EvCameraUnbind`, `EvCameraMoveTo 9688, 0, 0xed000, x, 0x1000f, z, 24` (la
   inclinación y la distancia son las de siempre; solo cambia el punto, en `fx32`: `0x308000` = 776
   unidades = la casilla 48 y media), `EvCameraWait`, la escena, `EvCameraMoveToDefault 24`,
   `EvCameraWait`, `EvCameraRebind`, `EvCameraEnd`. A veces la cámara y los personajes se mueven a la
   vez (`EvCameraMoveTo` y luego `ActorWalkRoute` sin esperar entre medias).
5. **Fundido para recolocar** (línea 943 y muchas `FadeOutBlackQ`): fundir a negro, `ActorSetGPos`
   de varios personajes y de la cámara, y volver del negro: así se cambia de plano sin ver el salto.
6. **Aparecer y desaparecer**: `FlagReset EVENT_FLAG_0x02e5` + `ActorAdd 7` (el PNJ estaba oculto por
   su flag y sale, línea 1147); al irse, `ActorWalkRoute` hasta el borde, `ActorDelete` y `FlagSet`
   para que no vuelva (líneas 956 y 963).
7. **Al entrar en el mapa** (`init_aspertia_city.s` y su `init_scripts` del JSON): una tabla de
   condiciones `MapScriptCondition var, valor, script` (tipo 1) que corre el script que toque al
   llegar, y scripts de carga (tipos 2 y 4: los de tipo 4 colocan a los PNJ según la historia con
   `ActorSetGPos`). Es lo mismo que `MAP_SCRIPT_ON_FRAME_TABLE` y `ON_TRANSITION`/`ON_LOAD` de
   pokeemerald (los tipos se deducen de su uso; el C que los lee, `src/ov012/eventdata_system.c`,
   no los nombra aún).

Detalles que se han portado tal cual:
- **La cámara se mueve en línea recta y a velocidad constante** (`FieldCameraCalc_LerpScalar`:
  `inicio + diferencia · fotograma / fotogramas`). Nova permite además suavizado (`CAMERA_SMOOTH`,
  `CAMERA_EASE_IN`, `CAMERA_EASE_OUT`); `CAMERA_LINEAR` es la de B2W2.
- **El globo** (`FldeffEmotionBubble_StepAnimation`): sube con velocidad 6 que baja de 2 en 2
  (alturas 6, 10, 12, 12, 10, 6, 0), se queda 30 fotogramas y se va; está 22 unidades sobre los pies.
  Suena `SEQ_SE_FLD_07` el «!», `SEQ_SE_SYS_62` el «?», `SEQ_SE_SYS_63` la nota; el «...» no suena.
  Los `ACMD_MARK_WAIT_*` **esperan a que el globo se vaya**: en Nova `emote_*` también (en pokeemerald
  la acción acababa al momento).
- **Al acabar el script la cámara no se queda suelta** (`FieldScriptSubEventFinish_EvCamera`): en
  Nova, `PksScriptContext.finish` la vuelve a enganchar.
- **`ActorWalkRoute`** anda primero por un eje y luego por el otro, a 32/16/8/4/2 fotogramas por
  casilla, y rodea lo que estorba. **No portado:** los rodeos (`WalkRoute_Detour`): `walkto` va en L,
  atravesando, como los movimientos de script de pokeemerald.

## Cómo se replica en Nova

```
addons/nova_rpg/rpg_event_camera.gd   RpgEventCamera: la EvCamera (soltar, mover, volver, temblar)
addons/nova_rpg/rpg_coord_event.gd    RpgCoordEvent: disparador de casillas (nodo de la escena)
addons/nova_rpg/rpg_field_effects.gd  start_emotion_bubble: los globos
addons/nova_rpg/object_event.gd       emote_* (y emote_ellipsis / emote_note, acciones 158 y 159 de Nova)
addons/nova_rpg/rpg_map.gd            coord_events, try_coord_event, event_cam()
addons/nova_script/runtime/pks_commands.gd   _register_cutscene_commands: los comandos
tools/rpg/build_field_events.py       globos, sonidos y músicas de evento desde pokebw2
_templates/project_base/scripts/maps/map_test.pks   los 3 eventos de ejemplo
tests/test_field_events.gd (+ tests/data/field_events_probe.gd.txt)
```

- **La cámara.** La `Camera2D` del mapa cuelga del jugador. `RpgEventCamera.unbind` la pone
  `top_level` (deja de seguirle sin moverse); `move_to` interpola su `global_position` fotograma a
  fotograma (lo llama `RpgMap.step`, así que va con el mapa a 60 por segundo y se puede probar con
  `auto_step`); `return_to_player` va al jugador (recalculado cada fotograma) y al llegar `bind`
  la vuelve a colgar en `(8, 8)`. Los límites del mapa (`RpgFieldCamera`, `keep_inside_map`)
  siguen mandando: cerca del borde se ve hasta el borde aunque el punto esté más allá.
- **La cámara de pokeemerald** (un objeto que anda): `special(SpawnCameraObject)` +
  `applymovement(OBJ_EVENT_ID_CAMERA, moves(walk_up * 3))` + `waitmovement(OBJ_EVENT_ID_CAMERA)` +
  `special(RemoveCameraObject)` también valen: los pasos se convierten en movimientos de cámara.
- **Fotogramas:** los de los comandos de Nova son de 60 por segundo. Un `EvCameraMoveTo ..., 24` de
  B2W2 (30 por segundo) es `cameramoveto(..., 48)`.
- **El disparador** (`RpgCoordEvent`) se comprueba en `RpgMap.step` tras acabar un paso
  (`try_coord_event`, antes de los warps y de los encuentros), como `TryStartCoordEventScript`.
- **Entrar en el mapa:** `MAP_SCRIPT_ON_FRAME_TABLE` con una var de historia (en el ejemplo,
  `VAR_MAPTEST_VISITA`), igual que los `MapScriptCondition` de B2W2. **Ojo con las pruebas:** un
  evento que salte siempre al cargar el mapa de prueba bloquearía las demás pruebas que lo cargan;
  por eso el de la plantilla lo arma un PNJ (la Guía) antes de llevarte a la entrada.

## Los eventos de ejemplo (Pueblo de prueba)

Al este del pueblo (todo en `map_test.pks`, sección «Eventos de mapa»):

| Evento | Cómo salta | Qué enseña |
|---|---|---|
| **La Vigilante** (`MapTest_EventScript_VigilanteTeVe`) | `RpgCoordEvent` «DisparadorVigilante» (x 62, y 28–33), una vez (`done_flag` = `FLAG_MAPTEST_VIGILANTE`) | `lockall`, cámara a ella, «!», música de evento, `approachplayer` mientras la cámara vuelve, dos mensajes, vuelve a su sitio (`walkto`), `fadedefaultbgm`, `releaseall` |
| **La visita guiada** (`MapTest_EventScript_VisitaGuiada`) | Hablar con la Guía (x 57, y 25): pone `VAR_MAPTEST_VISITA` a 1 y `warpsilent` a la entrada; al llegar, la fila de `ON_FRAME_TABLE` | Fundido, cámara de golpe al Centro Pokémon, paneo suave al estanque, fundido y vuelta, música de evento |
| **Dos vecinos** (`MapTest_EventScript_Vecinos`) | Hablar con Ana o Leo (x 63 y 65, y 25) | Cámara entre los dos, `faceeachother`, globos «...», «?», corazón y nota, salto, Leo se va y desaparece (`set_invisible`), fundido y vuelve (`setobjectxy` + `showobject`) |

## Probar

`godot --headless --path . res://tests/test_field_events.tscn` (unos 2 min, tras regenerar la
plantilla). Juega los tres eventos con teclas forzadas y comprueba: control bloqueado, la cámara
llega al PNJ y vuelve (y queda enganchada en `(8, 8)`), el globo sale sobre la cabeza y se va, el PNJ
llega a su casilla antes de hablar, los mensajes en orden, la música cambia y vuelve, el disparador
salta una vez, y el jugador recupera el control. También los pasos de la cámara de pokeemerald,
`camerashake`, `walkto` y que la cámara vuelva sola al acabar un script.

**Regenerar los recursos** (globos, sonidos, músicas; ~40 s): `python3 tools/rpg/build_field_events.py`
y después la plantilla.
