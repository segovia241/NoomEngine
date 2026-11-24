# Presentación de nueva partida (la escena del profesor)

Tras **NUEVA PARTIDA** el menú de inicio va a `scenes/system/new_game_intro.tscn` (`NewGameIntro`,
`scripts/system/new_game_intro.gd`). Es la escena del profesor: se presenta, saca a su Pokémon de
la Poké Ball, pregunta si eres chico o chica (`GenderSelect`), tu nombre (`NameInputScreen`), se
despide y entra al mapa de inicio. Escribe `PlayerData.current.appearance` (0 chico, 1 chica) y
`PlayerData.current.player_name`.

El mapa de inicio es `next_scene` de la presentación (en el inspector de `new_game_intro.tscn`; el
paso `IntroStepFinish` puede llevar el suyo). Por defecto es **Ciudad Hiún en 3D**
(`res://scenes/maps3d/aspertia_city.tscn`, `docs/MAPA_3D_BW2.md`): el jugador aparece delante de la
puerta de su casa (casilla 47,762) mirando al sur, con el aspecto (Nate o Rosa) elegido. Para
empezar en un mapa 2D, pon ahí su escena (p. ej. `res://scenes/maps/map_test.tscn`).

La presentación tiene los mismos efectos, sonidos y ritmo que la de Black 2 / White 2 (cómo es allí:
[`guia_claude/12_presentacion_profesor.md`](guia_claude/12_presentacion_profesor.md)), pero el
contenido es de la plantilla y se cambia entero: no hay nada del profesor de B2W2 (ni su arte, ni
su nombre, ni sus textos, ni su música).

## Una secuencia de pasos

En el inspector de `new_game_intro.tscn`, **Steps** es la lista de pasos. Cada uno es un recurso
con sus parámetros; la presentación los hace en orden y espera a que acabe cada uno. Se pueden:

- **quitar** (botón de borrar del elemento) o **desactivar** (`enabled` = false);
- **reordenar** (arrastrar en la lista);
- **añadir** (Añadir elemento → Nuevo IntroStep…);
- **sustituir por una escena propia** (`IntroStepScene`) o por un paso con tu propio script.

`note` es una nota libre para reconocer cada paso en la lista.

| Paso | Qué hace | Parámetros |
|---|---|---|
| `IntroStepFade` | Fundido de toda la pantalla desde o hacia un color | `mode` (aparecer / fundir), `color`, `frames` (48 en B2W2) |
| `IntroStepMusic` | Pone la música subiendo, la baja o la para (`RpgMusic`, sigue al cambiar de escena) | `action`, `track` (un `RpgMusicTrack`: `data/music/*.tres` o uno tuyo), `fade_frames` (90 en B2W2), `wait` |
| `IntroStepWait` | Espera | `frames` |
| `IntroStepMessage` | El profesor habla: letra a letra, A/B/dedo mantenido lo escribe de golpe, A/B/toque pasa | `lines` (`{nombre}` = el del jugador), `talk` (mover la boca), `wait_last`, `clear_after` |
| `IntroStepProfessor` | El profesor aparece o se va con fundido (16 fotogramas), se mueve (40), o se pone / quita sin efecto | `action`, `frames`, `offset_x` (píxeles desde su sitio) |
| `IntroStepPokemon` | Saca a su Pokémon de la Ball (o lo retira con fundido) | `species`, `shiny`, `ball`, `offset`, `flip`, `cry`; tiempos (`windup_frames` 52, `flight_frames` 60, `open_frames` 26, `flash_frames` 112, `drop_*`, `wait_cry`, `idle_replay`); `show_ball`, `burst`, `professor_throw_frame` y los cuatro sonidos |
| `IntroStepSound` | Un sonido suelto | `sound`, `bus`, `wait` |
| `IntroStepGender` | Chico o chica (la pantalla de B2W2, `GenderSelect`) con «¿seguro?» y vuelta atrás | `question`, `confirm_questions`, `confirm`, `scene` (vacía = lista «Chico / Chica»), `close_after` |
| `IntroStepName` | Pide el nombre, fundido a negro, pantalla de nombres, fundido de vuelta y «¿Te llamas X?» | `lines`, `question`, `max_length`, `default_name`, `confirm_question` (vacía = no pregunta), `fade_frames`, `close_gender_select`, `show_professor` |
| `IntroStepStarter` | Elegir el Pokémon inicial: la caja de B2W2 con los tres (`EleccionInicial`), «¡X eligió a Y!» con la fanfarria y el mote (`docs/ELEGIR_INICIAL.md`) | `config` (vacío = `data/inicial/inicial.tres`), `lines`, `fade_frames`, `scene` |
| `IntroStepScene` | Una escena tuya en ese sitio | `scene`, `method` (`run_intro_step`), `finished_signal` (`finished`), `free_after`, `above_text` |
| `IntroStepFinish` | La música baja (60) mientras la pantalla se funde (112) y va a la escena siguiente | `music_fade_frames`, `fade_frames`, `color`, `next_scene` (vacía = la de la presentación) |

Si la lista no tiene `IntroStepFinish`, al acabar el último paso la presentación termina igual
(señal `finished` y cambio a `next_scene`).

### La secuencia por defecto

| # | Paso | Como en B2W2 |
|---|---|---|
| 0 | profesor en su sitio (aún en negro) | `INTRO_CMD_ADD_SPRITE` |
| 1 | fundido desde negro, 48 fotogramas | `FADE 16→0, slowness 2` |
| 2 | música (`nuvema_town.tres`) subiendo en 90 | `BGM_PLAY` + `BGM_FADE_IN 90` |
| 3 | esperar 90 | `WAIT 90` |
| 4 | saludo (2 páginas) | `TALK` ×2 |
| 5 | el profesor se aparta 96 px a la derecha en 40 fotogramas | `MOVE_SPRITE_X 0,2 → 8` |
| 6 | saca a Eevee: lanza (52), vuela (60, sonido de lanzar), golpe (26, sonido), se abre (sonido, destello de la Ball, destello blanco de 112), cae, sonido de aparecer, grito | `sScriptPokemon` + `IntroCmd_PokemonAppear` |
| 7 | habla de los POKéMON (2 páginas) | `TALK` ×2 |
| 8 | el Pokémon se desvanece (16) | `FADE_SPRITE` |
| 9 | el profesor vuelve al centro (40) | `MOVE_SPRITE_X -0,2 → 0` |
| 10 | «ahora quiero saber cosas de ti» | `TALK` |
| 11 | el profesor se desvanece (16) | `FADE_SPRITE` |
| 12 | chico o chica | `sScriptGender` |
| 13 | nombre (con fundidos a negro de 48) | `sScriptAskName` / `sScriptPlayerNamed` |
| 14 | el inicial: «¡Ta-chán!...», fundido a negro, la caja con los tres, fundido desde blanco, «¡X eligió a Y!» y el mote | el evento de `aspertia_city.s` (`callPoke3Select`) |
| 15 | despedida (2 páginas) | `sScriptFarewell` |
| 16 | el profesor se desvanece (16) | `FADE_SPRITE` |
| 17 | la música baja en 60 y la pantalla a negro en 112; al mapa | `sScriptFinish` |

Los tiempos van en fotogramas de la DS (60 por segundo). `speed` de la presentación los acelera
todos (2 = el doble de rápido).

## El profesor, el fondo y la caja

En el inspector de la presentación (grupos **Profesor**, **Fondo**, **Caja de texto**):

- `professor_texture`: el sprite del profesor. **La plantilla trae un hueco** (el personaje de
  prueba, `graphics/characters/pokedestiny/test_player_ow_b.png`): pon el tuyo. Puede ser una
  imagen suelta (`professor_hframes` = `professor_vframes` = 1) o una hoja de fotogramas.
  `professor_frame` es el quieto y `professor_talk_frame` el que alterna con él cada 6 fotogramas
  mientras habla (-1 = no mueve la boca). `professor_scale` y `professor_position` (dónde caen sus
  pies, en la pantalla de 640×360).
- `background`: el fondo (por defecto el de la presentación de B2W2, el mismo que el de la elección
  de chico o chica); `background_color` si lo dejas vacío. `scroll_texture` + `scroll_speed`: una
  capa que se desplaza en horizontal (en B2W2 una capa del fondo va 1 píxel a la derecha cada
  fotograma).
- `text_font_size`, `text_color`, `box_color`, `box_border_color`.

El Pokémon del profesor es el sprite animado de la especie (`graphics/pokemon/animated/<id>/`) o el
de Essentials, y su grito `audio/cries/<id>.ogg`. La Ball, su vuelo y su destello son los del
combate (`BallBurst`, `graphics/battle/ball_<id>.png`).

## Música y sonidos

| Qué | Archivo | De dónde |
|---|---|---|
| Música | el `track` de `IntroStepMusic` (`data/music/nuvema_town.tres`) | de la plantilla; pon la tuya (un `RpgMusicTrack` con tu `.ogg` y su `loop_offset`) |
| Lanzar la Ball | `audio/sfx/ui/intro_throw.ogg` | `SEQ_SE_NAGERU` (`tools/rpg/build_intro_sounds.py`) |
| La Ball toca el suelo | `audio/sfx/ui/intro_land.ogg` | `SEQ_SE_KON` |
| La Ball se abre | `audio/sfx/ui/intro_burst.ogg` | `SEQ_SE_BOWA2` |
| El Pokémon aparece | `audio/sfx/ui/intro_appear.ogg` | `SEQ_SE_TOUJOU_INTRO` |
| Abrir la elección / elegir | `intro_open.ogg`, `intro_decide.ogg` | los de `GenderSelect` (`build_gender_select.py`) |

Son efectos genéricos de sistema; la música del profesor de B2W2 (`SEQ_BGM_STARTING2`) no se copia.

## Un paso propio

**Con una escena** (`IntroStepScene`): la escena se pone encima del escenario y, si su nodo raíz
tiene `run_intro_step(intro)`, se espera a que acabe (si no, a su señal `finished`):

```gdscript
extends Node
func run_intro_step(intro: NewGameIntro) -> void:
	await intro.say("¡Elige a tu compañero!")
	# ... tu pantalla ...
	PlayerData.current.appearance = 1
```

**Con un script de paso**: hereda de `NewGameIntroStep`, sobrescribe `run(intro)` (corrutina) y
`describe()`; ponle `@tool` y `class_name` para que salga en «Nuevo…» del inspector.

Lo que la presentación da a los pasos: `say(texto)`, `show_text(texto)`, `ask(texto, opciones)`,
`clear_text()`, `format_text(texto)`, `wait_frames(n)`, `animate_frames(n, fn)`,
`fade_screen(alfa, color, n)`, `flash(color, fuerza, n)`, `fade_node(nodo, ver, n)`,
`move_node_x(nodo, x, n)`, `play_sound(stream)`, `play_cry(especie)`, `wait_sound(reproductor)`,
`play_music(track, n)`, `fade_out_music(n)`, `choose_appearance()`, `ask_name(...)`,
`reset_professor()`, `setup_pokemon(especie)`, `add_step_node(nodo)`, `log_event(texto)`,
`finish(escena)`; y los nodos `professor`, `pokemon`, `world`, `gender_select`, más `vars` (un
diccionario libre).

## Señales y registro

`finished`, `step_started(i, paso)`, `step_finished(i, paso)`, `sound_played(stream)`,
`music_changed(track, accion)`, `event_logged(texto)`. Todo queda apuntado en `events` en orden
(«paso 6: sacar Pokémon», «sonido intro_throw», «destello blanco», «grito eevee»…), lo que usa la
prueba.

## Pruebas

`tests/test_new_game_intro.tscn` (sonda `tests/data/new_game_intro_probe.gd.txt`): la secuencia por
defecto con botones y con toques, el orden de música, sonidos y efectos, los tiempos del lanzamiento
(60 y 26 fotogramas), pasos quitados / desactivados / reordenados guardados en una escena y
cargados, un paso sustituido por una escena propia, y el nombre, el aspecto y la escena siguiente.
Con `INTRO_CAPTURE=/carpeta` (y una pantalla) guarda capturas de los momentos clave.
La nueva partida también la recorren `tests/test_mvp_screens.tscn` y `tests/test_gender_select.tscn`.
