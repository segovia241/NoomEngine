# Escenario de combate

El escenario es la plantilla visual y sonora de todos los combates, individuales, dobles y
triples: fondo, suelos, música y cámara. Viaja en cada proyecto que crea Nova. En el proyecto
se pueden editar los escenarios que trae y crear otros nuevos.

## Clases (addons/nova_battle/stage/)

| Clase | Qué es |
|---|---|
| `BattleBackdrop` (Resource) | Los 3 sprites: `background` (fondo), `player_base` (suelo del jugador) y `enemy_base` (suelo del rival), con desplazamientos opcionales y `mirror_edges` |
| `BattleStage` (Resource) | El escenario: `backdrop` (un `BattleBackdrop`), `music`, `music_volume_db`, `camera_enabled` y `camera` (ajustes) |
| `BattleCameraSettings` (Resource) | Ajuste fino de la cámara: zooms de cada encuadre, tiempos, curva y balanceo en reposo |
| `BattleStageView` (Node2D, `@tool`) | Dibuja un `BattleStage`, coloca a los Pokémon por puesto, toca la música y mueve la cámara. En el editor se ve al momento |
| `BattleCamera` (Node) | La cámara dinámica; la crea `BattleStageView` (`view.camera`) |
| `Bw2EffectPlayer` (Node) | Un efecto de B2W2 (clima al empezar, subida/bajada de características) con sus comandos de pokebw2 |
| `SplEmitter` (Node2D) | Emisor de partículas SPL de la DS (traducción de pokebw2 `lib/spl`) |

## En el proyecto generado

| Ruta | Qué es |
|---|---|
| `data/battle_stages/<id>.tres` | Los escenarios (51 de Essentials). El id es el nombre del archivo |
| `data/battle_backdrops/<id>.tres` | Fondo + suelos de cada escenario (se pueden reutilizar en varios) |
| `graphics/battlebacks/` | `<n>_bg.png` (512×288), `<n>_base0.png` (jugador, 512×64), `<n>_base1.png` (rival, 256×128) |
| `audio/bgm/battle_wild.ogg`, `battle_trainer.ogg` | Música de combate (los del Alto Mando y Campeón usan la de entrenador) |
| `graphics/pokemon/front/`, `back/` | Sprites por id de Showdown (`pikachu.png`). La plantilla trae 6 de muestra; sin sprite se dibuja una silueta con el nombre |
| `data/battle/pokemon_metrics.json` | Desplazamientos de los sprites (`PBS/pokemon_metrics.txt` de Essentials) |
| `scenes/battle/battle_stage_preview.tscn` | Vista previa sin combate (F6) |
| `scenes/battle/battle_scene.tscn` | El combate de la plantilla, ya dibujado sobre el escenario |

### Ver un escenario sin combate
Abrir `scenes/battle/battle_stage_preview.tscn` y pulsar F6. Controles:
- ←/→: cambiar de escenario.
- ↑/↓: individual, dobles o triples.
- A: ataque de ejemplo.
- B: plano general.
- Select: activar o desactivar la cámara.
- Start: música.

En el editor, el nodo `Stage` enseña el escenario sin ejecutar nada.

### Mover elementos con el editor
Todo lo visual del combate son nodos de `scenes/battle/battle_scene.tscn` (y del escenario en
`battle_stage_preview.tscn`). Se seleccionan en el árbol de la escena y se mueven con el ratón o
con el inspector, sin tocar código.

| Nodo | Qué mueve |
|---|---|
| `Stage/World/PlayerSpot` (Marker2D) | El suelo del jugador y sus Pokémon (centro de abajo) |
| `Stage/World/FoeSpot` (Marker2D) | El suelo del rival y sus Pokémon (centro) |
| `Stage/World/Background` | El fondo (su textura la pone el escenario) |
| `Hud/FoeHud`, `Hud/PlayerHud` | Cuadros de PS de B2W2 (`scenes/battle/battle_hud_foe.tscn` / `battle_hud_player.tscn`, ver *Cuadro de PS*) |
| `Hud/BottomBar` | La franja de abajo: una columna del fondo de la Poké Ball de la pantalla táctil de B2W2 (`graphics/ui/battle/touch/fondo_barra.png`) estirada |
| `Hud/MessageBox` / `Escala/Marco` / `MessageLabel` | Caja de mensajes **del combate** de B2W2 (no la del mapa): `btlv_scu.c`, ventana de 30×4 piezas en (1, 19) con el marco 0x164 y la paleta 0x165, letra blanca con sombra gris (`GFL_TextRndUpdateColorIndexLUT(1, 9, 12)`) y fondo negro mezclado con lo de detrás (ev1 31, ev2 7); a ×2 en `Escala`, de borde a borde mientras salen mensajes |
| `Hud/CommandPanel` | Pantalla táctil de B2W2 a ×1 (`btlv_input.c`; gráficos de `tools/battle/build_b2w2_battle_ui.py`). `MainCommands`: LUCHAR, MOCHILA, POKéMON y HUIR (`BattleCommandButton`, placa + texto con los colores de B2W2), colocados a mano; las flechas van al vecino en pantalla. `CommandItems`: cuadrícula de los movimientos (`BattleMoveButton`: casilla con la paleta del tipo, insignia, PP con los colores de `BtlvInput_GetPPColor`), de los objetivos y del sí / no. `MenuCursor`: el cursor de cuatro esquinas que late (`BattleMenuCursor`). Se pulsan también con el ratón o el dedo |
| `Hud/PartyPanel` / `PartyItems` | Elegir Pokémon del equipo |

- **Siluetas en el editor:** en cada puesto se ven siluetas de ejemplo
  (`BattleStageView.editor_preview`). Siguen a los marcadores al moverlos, y
  `player_side_size`/`foe_side_size` enseñan los puestos de dobles y triples.
- **Suelos:** si se mueve un suelo (`PlayerBase`, `EnemyBase`) en vez de su marcador, la
  posición vuelve a calcularse al cambiar de escenario. Para ajustar un suelo concreto, usa los
  offsets del `BattleBackdrop`.
- **Camera:** solo desplaza `World`; los nodos de `Hud` no se mueven.
- **Si la escena no tiene `World`:** se crea por código en las posiciones de Essentials.
- **Menús en el inspector:** fuente, colores y marca del cursor se cambian en `BattleScene`,
  grupo *Menús*.

### Crear un escenario nuevo
1. Poner las imágenes en `graphics/battlebacks/`.
2. En el FileSystem, en `data/battle_stages/`, hacer clic derecho > Create New > Resource >
   **BattleStage**.
3. En el inspector, en `Backdrop`, elegir New BattleBackdrop y arrastrar el fondo y los dos
   suelos. Para reutilizar uno, cargar un `.tres` de `data/battle_backdrops/`.
4. Elegir la música.

Para usarlo en un combate, hay tres formas: `GameState.battle_stage_id = "mi_escenario"` antes
de abrir el combate (por ejemplo, desde el mapa), la propiedad `stage` de la escena de combate o
`BattleStage.load_id("mi_escenario")` desde código.

### Desactivar la cámara
Basta con que una de estas tres opciones esté apagada:
- **Todo el proyecto:** Project Settings > `nova_battle/camera/enabled`.
- **Un escenario:** `BattleStage.camera_enabled`.
- **Una escena:** `BattleStageView.camera_enabled`.

Con la cámara apagada, el encuadre se queda siempre en el normal.

## Sprites animados de las especies
Las especies se ven animadas (combate, vista previa de escenarios, evolución, Pokédex, ficha) si
tienen hoja en `graphics/pokemon/animated/<id>/`: `front.png`, `back.png`, `front_shiny.png`,
`back_shiny.png` y las de hembra (`front_female.png`, `front_female_shiny.png`…). Si no, se usa el
sprite estático `graphics/pokemon/front|back/<id>.png` (la plantilla ya no trae ninguno).
- **Origen: B2W2.** Las animaciones de pokebw2 (marionetas MCSS) horneadas a hojas por
  `tools/extract/bw2_pokemon.py` (proceso: `docs/guia_claude/15_sprites_especies.md`).
  - La plantilla trae de momento solo **Charizard, Lucario, Eevee y Pikachu** (`SPECIES` de
    `tools/rpg/build_bw2_pokemon_sprites.py`); el resto sale como silueta con su nombre.
  - **Otras en un proyecto:** `python3 tools/extract/extract_bw2.py pokemon --sprites rotomwash,snivy
    --destino RUTA_DEL_PROYECTO`; sin `--sprites`, las 732 especies y formas (~63 MB).
  - **Las formas** llevan su id de Showdown: `rotomwash`, `deoxysattack`, `unownb`, `kyuremblack`…
  - Solo hay lo que existe en B2W2 (hasta la 5.ª generación; sin Mega, Gigamax ni formas regionales).
- **Iconos:** `graphics/pokemon/icons/<id>.png`, el icono de B2W2 a ×2 (dos fotogramas de 64×64).

**Cómo se animan:**
- **Hojas de B2W2** (con `front.json` / `back.json` al lado, comunes a todas sus variantes):
  - celdas iguales de `frame_size` (cada especie la suya, no cuadradas), `columns` por fila, y
    el Pokémon en el mismo sitio en todas (no salta);
  - la **línea de tiempo de B2W2**: `sequences[0].frames` = `[fotograma, ticks]` a 60 por segundo,
    en bucle desde `loop_start`. `SpeciesSprites.frame_at(info, segundos)` dice qué fotograma toca
    y `cycle_time(info)` cuánto dura una vuelta.
- **Hojas sin .json** (las de PokemonGodotPersonal que importe el usuario): fotogramas de
  **160×160** (propiedad del proyecto `nova_battle/sprites/animated_frame_size`) de izquierda a
  derecha y de arriba abajo, uno cada **0,12 s** (`SpeciesSprites.frame_time`).
- **Además, en Nova**, `SpeciesSprites.sheet_info` mira la imagen una vez por hoja:
  - qué fotogramas tienen algo (la última fila puede venir a medias);
  - dónde está el Pokémon dentro del fotograma (la unión de los píxeles usados).

  Con eso los pies se ponen en el suelo y, en la interfaz, se recorta el hueco del fotograma.
- **Escala:** los animados son de píxel ×1 (de la DS) y se muestran a ×2
  (`SpeciesSprites.animated_scale`).

**Clases:**
- `AnimatedSpeciesSprite` (`Sprite2D`): para el combate. Pone los pies en el origen. Al
  debilitarse se congela en su fotograma para recortarlo. `loops` cuenta las vueltas y
  `restart()` vuelve a empezar (la presentación lo usa para esperar entre animaciones).
- `AnimatedSpeciesRect` (`TextureRect` con `AtlasTexture`): para la evolución y la Pokédex.
- `SpeciesSprites.texture(especie, espalda, variocolor)`: la hoja o el estático.
- **Variocolor:** el Pokémon variocolor usa su hoja `_shiny` (`BattleStageView.shiny_slots`).

## Sombras
Cada Pokémon lleva una sombra (`SpeciesShadow`, nodo `Shadow` del combatiente).
- **Cómo es (como B2W2, `mcss.c`):** B2W2 dibuja el mismo sprite con la paleta 355 (negra) a la mitad
  de su opacidad, tumbado hacia el fondo desde los pies (giro en X de `0xc400`). Con la cámara de
  combate de B2W2 (`btlv_camera.c`) eso se ve como una copia del sprite que sale de los pies **hacia
  arriba y a la derecha**: aplastada (0,65 del alto en el jugador, 0,36 en el rival) e inclinada (42° y
  38°), valores sacados de proyectar el sprite tumbado en las posiciones de `DEFAULT_POS_SINGLE`.
  Negra al 48 %.
- **Qué sigue:** copia el sprite en cada fotograma: animación, recorte al debilitarse y Dinamax.
- **Al debilitarse:** se borra en cuanto el Pokémon empieza a hundirse.
- **Ajustes** (grupo «Sombras» del inspector de `BattleStageView`): `shadows`, `shadow_color`,
  `shadow_squash_player` / `shadow_squash_foe` (alto), `shadow_lean_player_degrees` /
  `shadow_lean_foe_degrees` (inclinación), `shadow_offset_player` y `shadow_offset_foe`.

## Barra inferior y cursor de movimientos
- **Barra inferior:** mientras corren los mensajes del turno, después de elegir, la parte de abajo
  es solo la caja de mensajes a lo ancho, como en pokeemerald. Al elegir acción o movimiento se
  vuelve a partir en mensaje + menú; la caja recupera el tamaño que tiene en el editor.
- **Ajustes** (grupo «Barra inferior» de la escena de combate): `compact_messages`,
  `message_full_left`, `message_full_right`, `hide_bottom_bar_in_messages` y
  `bottom_layout_time`.
- **Cursor de movimientos:** se recuerda por Pokémon, como `gMoveSelectionCursor` de pokeemerald.
  Al volver a LUCHAR (con B o en el turno siguiente) sigue en el último movimiento elegido o
  mirado.

## Presentación (de la transición al menú de acción)
Como `BtlvScu_EncountWildSingle` y `BtlvScu_EncountTrainerSingle` de pokebw2
(`src/ov167/btlv_scu.c`), con los efectos `res/battle/animations/effects/000`, `001` y `003`. El
lanzamiento de la Poké Ball es el de Essentials (`PokeballPlayerSendOut`).

**Salvaje** (`encounter = WILD`; el combate del mapa de prueba). Unos 6 s:
1. La pantalla se destapa del blanco en 48 fotogramas. El rival está en silueta oscura y la cámara
   se abre desde él.
2. A los 20 fotogramas recupera el color (12 fotogramas) y grita.
3. Cuando han acabado la cámara **y el grito** (B2W2: `Wait EFFVM_WAIT_CRY`), «¡Un X salvaje
   apareció!» (80 fotogramas, A lo adelanta) y su cuadro de PS.
4. La cámara va al lado del jugador (32 fotogramas) con «¡Adelante, X!».
5. Tras el gesto de lanzar (34 fotogramas), la Poké Ball vuela en arco girando, se aplasta, se
   abre con el destello de esa Ball y el Pokémon crece del color de la Ball y lo pierde (ver
   *Poké Balls*).
6. La cámara vuelve al encuadre normal, sale su cuadro de PS y empieza la selección de acción.

**Entrenador** (`encounter = TRAINER`): en el paso 3, «¡El rival quiere luchar!» y «¡El rival envió
a X!». Su Poké Ball aparece en el sitio y se abre.

**Personalizar** (grupo «Presentación» del inspector de la escena de combate):
- `encounter` y `trainer_name`;
- los textos;
- `intro_message_frames`, `intro_silhouette`, `intro_reveal_delay` y `intro_reveal_time`;
- `intro_player_camera_time`, `intro_throw_delay` e `intro_after_send_out`;
- `sound_throw`.

`BattleStageView.send_out()`, `set_silhouette()` y `reveal()` se pueden usar fuera de la
presentación.

## Poké Balls
Al sacar a un Pokémon, en la presentación y en los relevos, sale de su Poké Ball como en
Essentials (`PokeballPlayerSendOut`, `PokeballTrainerSendOut` y `ballBurst` de
`BallAnimationMixin`, a 20 fotogramas por segundo):
- **El jugador la lanza:** vuela 12 fotogramas desde abajo a la izquierda. Avanza en línea recta en
  horizontal y sube en una parábola que pasa por la cima, 144 px sobre el puesto. Mientras, da
  3 vueltas y recorre su hoja de giro.
- **El entrenador rival:** su Ball aparece ya en el puesto. Los Pokémon salvajes no salen de Ball:
  aparecen en silueta.
- **Se abre:** se aplasta y se desvanece, y suena al abrirse. Sale el destello: dos destellos que
  crecen, 10 rayos girados que se estiran y 15 parejas de partículas que vuelan hacia fuera,
  cambian de tono y se apagan.
- **El Pokémon:** crece de 0 a su tamaño en 5 fotogramas, del color de su Ball, y lo pierde
  en 10.
- **En los relevos:** «¡Adelante, X!» (o «¡X envió a Y!») y la misma salida.

**Cada Pokémon tiene su Ball:** `PartyPokemon.poke_ball` (`&"pokeball"` por defecto; se guarda con
la partida). Los del rival usan la Poké Ball.

**Cambian con la Ball:** el gráfico, las piezas del destello (burbujas en la Buceo Ball, telaraña en
la Malla Ball, remolino en la Ocaso Ball...), sus tonos y el color del Pokémon.

**Archivos** (todos los genera `tools/battle/build_battle_anims.py`):
- `data/battle/ball_burst.json`: lo que cambia con cada Ball, leído de
  `008_Battle_Scene_BaseAnimation.rb`. No se edita a mano.
- `graphics/battle/ball_<id>.png` y `ball_<id>_open.png`: las 26 Balls de Essentials, con el id de
  `GameItem`.
- `graphics/battle/ball_burst_*.png`: las piezas del destello.

**Una Ball sin gráfico** usa la Poké Ball.

**Desde código:** `BallBurst.play(world, posición, &"ultraball")` hace el destello y
`BallBurst.battler_color(&"ultraball")` da el color.

## Captura
Contra un Pokémon salvaje, una Poké Ball de la mochila del combate intenta atraparlo como en B2W2.

**La fórmula** es la de pokebw2 (`src/ov167/btl_server_flow_sub.c`: `ThrowBall`, `CheckBallCapture`,
`GetBallCaptureMod`, `GetDarkGrassCaptureMod`, `CheckCriticalCapture`), en `CaptureCalc`
(`addons/nova_rpg/game/capture_calc.gd`), con la aritmética de punto fijo de la DS:
- valor = (3·PS máx − 2·PS) × ratio de captura × Ball / (3·PS máx); ×2,5 dormido o congelado, ×1,5
  paralizado, quemado o envenenado; ×0,3-1 en hierba oscura según las especies capturadas;
- si llega a 255 se atrapa; si no, tres comprobaciones con 65536 / ⁴√(255 / valor) sobre 65536:
  cada una que pasa es una sacudida y a la primera que falla se escapa (0, 1 o 2 sacudidas);
- **captura crítica** (5.ª generación): con más de 30 especies capturadas puede salir; entonces
  hay una sola comprobación y una sacudida;
- **Balls:** Master siempre; Super ×1,5; Ultra ×2; Malla ×3 contra Agua o Bicho; Buceo ×3,5 pescando;
  Nido (41 − nivel) / 10 por debajo del nivel 30; Acopio ×3 si ya está en la Pokédex; Turno
  1 + 0,3 por turno (hasta ×4); Ocaso ×3,5 de noche (hora real y estación) o en cuevas; Veloz ×5 en
  el primer turno. Las demás (Bonguri, Ensueño, Ente...) ×1, como en B2W2. La Sana Ball lo cura y la
  Amigo Ball le pone 200 de amistad.
- El ratio de captura de cada especie es el de B2W2 (`data/pokemon/catch_rates.json`, generado por
  `tools/rpg/build_catch_rates.py` desde `../pokebw2/res/pokemon/*/data.json`; las especies
  posteriores, de Essentials).
- El azar es el PRNG del simulador (como `BattleRandom`): con la misma semilla, el mismo resultado.
- `dark_grass`, `fishing` y `dark_place` (grupo «Captura» del combate) dicen lo que el combate no sabe.

**La animación** es la de Essentials (`PokeballThrowCapture`, `ballBurstCapture`,
`ballCaptureSuccess`; `BattleStageView.capture` y `BallBurst.play_capture` / `play_capture_stars`):
la Ball vuela y choca, se abre, el Pokémon se mete encogiendo entre su destello, se cierra, cae
botando y se sacude; si se atrapa, «clic», se oscurece, salen tres estrellas y se queda en el suelo;
si no, se abre y el Pokémon vuelve a salir del color de la Ball. Sonidos `sound_ball_*`,
`sound_catch_click`, `sound_jump_to_ball`, `sound_critical_throw` (de Essentials,
`tools/battle/build_battle_audio.py`).

**Mensajes** (`BattleClient_ScBallThrow` de `btl_client.c`; se cambian en el inspector):
«¡X ha usado Poké Ball!»; al escaparse, uno según las sacudidas (`capture_fail_texts`) y el turno
sigue (el rival actúa); al atraparlo, «¡Ya está! ¡X atrapado!» con la fanfarria (`sound_capture`) y
la música de victoria, «Los datos de X se han añadido a la Pokédex.» si es una especie nueva, «¿Quieres
ponerle un mote a X?» (sí: `NameInputScreen.open_pokemon`; `ask_nickname` lo quita) y, si el equipo
está lleno, «¡X se ha enviado a la Caja N del PC!». Va al equipo o al PC con `PlayerData.receive`
(que lo marca como capturado en la Pokédex), con la Ball en `PartyPokemon.poke_ball`, y el combate
termina con `B_OUTCOME_CAUGHT` (7) para los scripts y la señal `pokemon_caught(pokemon, where)`.

**Contra un entrenador** (`SC_BALL_THROW_TRAINER`, `BattleClient_ScBallThrowTrainer` de pokebw2): «¡X ha
usado Poké Ball!», la Ball vuela hacia su Pokémon y sale rebotada (`BattleStageView.deflect_ball`, el
efecto 0x23d, `res/battle/animations/effects/012.s`: 27 fotogramas de ida con `sound_throw`, el golpe
con `sound_ball_hit` y 16 de rebote, a 30 por segundo) y «¡El Entrenador ha bloqueado la Poké Ball!
¡No seas ladrón!» (0x43, `BattleBagBridge.BALL_DEFLECTED`). Se gasta el turno y la Ball **no se
gasta** (en pokebw2 solo se resta si `ThrowBall` devuelve TRUE). El puente lo dice con
`deflected: true` en lo que devuelve `use_item`.

**Desde código:** `BattleBagBridge.throw_ball(item)` hace el intento; `catch_handler` lo cambia por
uno propio; `capture_context` añade datos a la fórmula y `wild_party` da los PartyPokemon de los
salvajes (si no, el atrapado se crea con lo que tiene en el combate: `caught_pokemon`).

Prueba: `tests/test_capture.tscn` (fórmula, Master Ball desde la mochila, equipo lleno → PC, se escapa
con la semilla del combate, la Ball contra un entrenador).

## Final del combate
Como B2W2 (`BattleClient_ExitWildBattleWin`, `ExitWildBattleLose` y `ExitTrainerBattle` de
`src/ov167/btl_client.c`): al acabar **no se espera a ninguna tecla**. Salen los mensajes del
final, que avanzan solos o con A, y se vuelve al mapa.
- **Salvaje ganado:** la música de victoria (`SEQ_BGM_WIN1`) suena cuando se debilita el último
  salvaje, antes de la experiencia. Después no hay más mensajes.
- **Entrenador ganado:** suena su música de victoria (`SEQ_BGM_WIN2`) con «¡Has vencido a X!». Sigue
  lo que dice el entrenador al perder (`trainer_lose_text`) y, si `prize_money` > 0, «¡Y ha
  ganado N $ por la victoria!». El dinero se suma.
- **Perdido:** «¡A Y no le quedan Pokémon que puedan luchar!» y luego el dinero perdido.
  - **El dinero perdido:** nivel más alto del equipo × 4 × un multiplicador según las medallas
    (`CalcLossMoney`), sin pasar de lo que se tiene.
  - **El mensaje del dinero:** contra salvajes, «Y dejó caer N $ presa del pánico...»; contra
    entrenadores, «Y pagó N $ al ganador...».
  - **Al final:** «¡Y se ha desmayado!».
- **Huir:** «¡Escapaste sin problemas!» y se sale (ver «Huir de un salvaje»).
- **Empate:** «¡El combate contra X ha terminado en empate!» y se sale.

### Huir de un salvaje
Como B2W2 (`BattleEscape`, `addons/nova_rpg/game/battle_escape.gd`; pokebw2 `btl_client.c`
`CheckEscapeBlocked` / `IsMonTrapped` y `btl_server_flow.c` `ServerControl_EscapeSub`):
- **Atrapado** (al elegir HUIR, sin gastar el turno; vuelve el menú con el cursor en HUIR):
  Sombra Trampa de un rival adyacente (salvo si el propio también la tiene), Trampa Arena si toca el
  suelo (Gravedad, Antiaéreo, Arraigo y Bola Férrea atan; Levitación, tipo Volador, Levitón,
  Telequinesis y Globo libran), Imán si es de tipo Acero: ventana de la habilidad y «¡X impide la
  huida con Y!» (0x365). Mal de Ojo / Bloqueo / Telaraña, los ataques que atrapan (Atadura, Giro
  Fuego, Torbellino, Bucle Arena...) y Arraigo: «¡No puedes escapar!» (0x4a). Los fantasma **no** se
  libran (eso es de la 6.ª generación).
- **Bola de Humo o Fuga** en un Pokémon propio en el campo: se huye siempre, incluso atrapado.
  Fuga saca su ventana y «¡Escapaste sin problemas!»; la Bola de Humo, «¡X ha huido gracias a su
  Bola de Humo!» (0x3ec).
- **La tirada:** si el Pokémon es más rápido que el primer rival, huye. Si no, huye si
  `BattleRandom(256)` < (vel × 128 / vel_rival) + 30 × intentos fallidos. Las velocidades son las
  de la ficha, sin cambios de características. Cada fallo suma un intento (hasta 30): «¡No has
  podido escapar!» (0x49) y se gasta el turno (el rival actúa).
- El azar es el del simulador: con la misma semilla, el mismo resultado.
- Contra entrenadores, «¡No! ¡No puedes huir de un combate contra un Entrenador!» (0x4c) y otra vez
  el menú. El Poké Muñeco y la Cola Skitty huyen siempre.

**Desde código:** `BattleBagBridge.try_escape(puesto)` hace el intento (y cuenta los fallos en
`escape_attempts`); `BattleEscape.check_blocked`, `trapped_by`, `sure_escape` y `chance` sirven por
separado. Prueba: `tests/test_huida.tscn`.

**La salida** (`BtlMain_ProcExit` y `EventBattleCall`):
- La música baja en 30 fotogramas (`exit_music_fade`).
- La pantalla se funde a negro en 16 (`exit_fade_time`).
- Ya en negro se cambia al mapa, que se aclara en 8 (`return_fade_time`, con
  `RpgMapTravel.next_arrival_fade`). Su música vuelve con su fundido.

**Personalizar** (grupo «Final del combate» del inspector): las dos músicas (`win_wild_music` y
`win_trainer_music`; vacías, las de `data/music/battle_win_*.tres`), `prize_money`,
`trainer_lose_text`, los textos y los tiempos.

**Las músicas** salen de `tools/rpg/build_battle_music.py`.

**Combate salvaje:** el rival es `wild_team` (texto de equipo de Showdown) o, si está vacío, los
primeros de un equipo aleatorio del formato: uno, o dos en dobles.

**Dobles** (`battle_format` con `doubles`; también triples):
- el escenario se coloca para 2 contra 2;
- salen los dos salvajes en silueta y sus gritos suenan a la vez; el mensaje
  «¡Aparecieron X y Y salvajes!» espera a los dos;
- el jugador lanza las dos Poké Balls escalonadas (`send_out_stagger`, 0,5 s) y se espera a sus
  gritos.

**Varios gritos a la vez:** si ya suena uno, el siguiente usa otro reproductor y no lo corta.

## Secuencia del combate
`scripts/battle/battle_scene.gd` convierte el registro de Showdown en una cola de pasos (mensajes y
animaciones) y espera a que acabe cada uno antes del siguiente. El orden sale de pokeemerald
(`BattleScript_HitFromAtkAnimation`, `BattleScript_FaintTarget`), Essentials
(`pbHitAndHPLossAnimation`, `Animation::BattlerDamage` y `BattlerFaint`) y B2W2
(`btlv_scu.c`, `btlv_effect.c`, `effects/010.s`).

**Ataque que hace daño:**
1. «¡X usó Y!» (el nombre del movimiento sale de `data/text/moves_es.json`).
2. La cámara sigue los encuadres del movimiento en B2W2 (ver *Cámara de B2W2*). Si es físico, el
   atacante hace una embestida. Después la cámara vuelve al encuadre normal.
3. **Golpe:** suena el golpe según la eficacia (normal, supereficaz o poco eficaz) y el objetivo
   parpadea. El color del parpadeo depende del ataque, como en B2W2: oscuro si es físico y claro
   si es especial.
4. A la vez baja la barra de PS: unos 0,8 s para la barra entera, con un mínimo de 0,25 s y un
   máximo de 1 s. Se espera a que acaben el golpe y la barra.
6. «¡Un golpe crítico!», y después «¡Es supereficaz!» o «Es poco eficaz...». Showdown escribe
   estas líneas antes del daño; la escena las guarda y las enseña después de la barra.

**Debilitado:**
1. El grito de la especie, más grave (75 %) si no tiene uno propio `_faint`.
2. El sonido de debilitado.
3. El Pokémon se hunde bajo su suelo, recortado y desvaneciéndose, y su cuadro de PS se va.
4. «¡X se debilitó!».

**Otros pasos:**
- **Daño residual** (veneno, retroceso…): parpadeo corto y barra.
- **Curación:** sonido y barra que sube.
- **Características:** sonido de subir o bajar.
- **Cambio de Pokémon:** el anterior se retira con sonido, sale el nuevo y se oye su grito.

**Bloques `|split|`:** Showdown manda una línea privada (PS exactos) y otra pública (%). Solo se
usa la privada, para no aplicar dos veces cada salida o golpe.

**Sonidos:** en `audio/sfx/battle/` y asignados en el inspector de `BattleScene` (grupo
*Sonidos*). Los gritos van en `audio/cries/<id>.ogg` y `<id>_faint.ogg`. Los tiempos se cambian en
el grupo *Secuencia*. Para regenerarlos desde Essentials:
`python3 tools/battle/build_battle_audio.py`; con `--all`, copia todos los gritos (~19 MB).

## Cuadro de PS (gráficos de B2W2)
`tools/battle/build_b2w2_hud.py` monta los gráficos del cuadro de PS de B2W2 desde pokebw2. No
necesita PIL. Cada pieza de la DS (tiles de 8×8 colocados por celdas `.ncer`) se compone con su
paleta real (`431.pal`, la de Black 2) y se guarda como PNG en `graphics/ui/battle/hud/`:

| Pieza | Archivo de B2W2 |
|---|---|
| Cuadro del jugador y del rival | 0x1b6 / 0x1b3 |
| Barra con «PS» | 0x1bf |
| Relleno verde, amarillo y rojo | hoja 0x1b2 |
| Barra de experiencia | 0x1c5 |
| Marco de los PS en números y dígitos | 0x1c8 y 0x520 |
| Símbolos de sexo | — |
| Iconos de estado (PAR, FRZ, SLP, PSN, BRN, FNT) | `app_menu_common` |

`layout.json` guarda las posiciones de `BtlvGauge_SetPos`.

`BattleHud` (`scripts/battle/battle_hud.gd`) tiene dos escenas plantilla, a escala de la DS
(1×). La escena de combate las amplía ×2.
- **`battle_hud_player.tscn`:** nombre, sexo, nivel, estado, barra de PS, PS en números
  (actuales a la derecha, máximos a la izquierda, como `BtlvGauge_DrawHpNumbers`) y barra de
  experiencia.
- **`battle_hud_foe.tscn`:** nombre, sexo, nivel, estado y barra de PS.

**Detalles de B2W2:**
- **Barra de PS:** 48 px que se redondean a píxeles enteros, al menos 1 si quedan PS. Es verde por
  encima de la mitad, amarilla por encima de 1/5 y roja por debajo (`HPGauge_GetColor`).
- **Nombre:** si pasa de 48 px se escribe 6 px más a la izquierda (`BtlvGauge_DrawName`).
- **Entrada:** el cuadro se desliza desde su lado al salir un Pokémon nuevo (`slide_in`).
- **Texto:** fuente «Power Clear» de Essentials (`fonts/power_clear.ttf`), sin suavizado.

Todas las piezas son nodos normales y se mueven en el editor. La API es la misma que la del
cuadro anterior (`setup`, `animate_hp`, `set_status`, `hide_box`, `set_mechanic_icon`,
`set_tera`). `scenes/battle/battle_databox.tscn` sigue en la plantilla como alternativa sencilla.

**Insignias de tipo:** `types_ico.png` de Essentials (19 de 32×13, en el orden de `IconPosition`
de `PBS/types.txt`), en `%TypeIcons`. Se ven a la derecha de la barra del rival y encima del nivel
en el del jugador, cambian con la Mega o la forma y con la Teracristalización muestran el tipo
Tera.

**Interfaz de abajo** (como la imagen de referencia):
- **Caja de mensajes:** oscura y algo inclinada, con borde azul.
- **Menú:** 2×2 con LUCHAR, MOCHILA, POKéMON y HUIR, con iconos en pixel art de
  `tools/battle/build_battle_ui_icons.py`. Arriba/abajo cambian de fila e izquierda/derecha de
  columna.
- **Personalizar:** los colores y estilos están en el inspector (`StyleMessage`, y
  `normal_style`/`selected_style` del botón); los iconos, en `BattleScene.command_icons`.

**Iconos de estado:** son los de la ROM americana (PAR, FRZ, SLP, PSN, BRN). Para otros, cambia
`status_icons` en el inspector.

## Animaciones comunes (Essentials)
`tools/battle/build_battle_anims.py` lee `Data/PkmnAnimations.rxdata` de Essentials con un lector
de Marshal de Ruby (`tools/battle/ruby_marshal.py`, no hace falta Ruby) y exporta las 81
animaciones `Common:*` a la plantilla:
- **Datos:** `data/battle/animations/<id>.json`.
- **Hojas:** `graphics/battle_anims/`, en celdas de 192×192.
- **Sonidos:** `audio/sfx/anim/`.

Hay animaciones de características, estados, clima, terrenos, Mega, Primigenia, Ultraexplosión,
Poder Z, objetos, bayas, Protección y más.

`BattleAnimPlayer` (`addons/nova_battle/stage/battle_anim_player.gd`) las reproduce como
`PBAnimationPlayerX`:
- **Tiempo:** 20 fotogramas por segundo.
- **Foco de cada celda:** usuario, objetivo, la línea entre los dos (con reflejo si se invierte)
  o la pantalla.
- **Las celdas 0 y 1 mueven y tiñen a los propios Pokémon.** Por ejemplo, la parálisis los tiñe
  de amarillo con `tone`. Al acabar, los Pokémon vuelven a su sitio.
- **Efectos de cada celda:** prioridad (detrás o delante), zoom, ángulo, espejo, opacidad, modo de
  fusión (normal, suma, resta), `color`, `tone` y el giro de tono de la hoja. Los dos últimos se
  aplican con los shaders `battle_anim_mix/add/sub.gdshader`.
- **Tiempos:** sonidos (con nombre vacío suena el grito del usuario) y fondo o frente de color o
  de imagen, que cambian poco a poco.

```gdscript
var p := view.play_animation("stat_up", slot)        # común: el objetivo es el mismo Pokémon
await p.finished
```

**En el combate:**
| Línea de Showdown | Animación |
|---|---|
| `-boost` / `-unboost` | `stat_up` / `stat_down` de B2W2 (ver abajo); sin ellos, los de Essentials |
| `-status` | `burn`, `paralysis`, `poison`, `toxic`, `sleep`, `frozen` |
| `cant` por parálisis, sueño o congelación | La de su estado |
| Daño de veneno o quemadura al final del turno | La de su estado, antes del daño |
| Confusión | `confusion` |
| Drenadoras | `leech_seed` |
| `-heal` | `health_up`, o `use_item` si es un objeto |
| Baya comida | `eat_berry` |
| Protección | `protect` |
| Lluvia, sol, arena y granizo (`-weather`) | `rain`, `sun`, `sandstorm`, `hail` de B2W2 (ver abajo) |
| Otros climas y terrenos | La suya (Essentials) |
| Mecánicas especiales | Ver `docs/BATTLE_MECHANICS.md` |

## Efectos de B2W2: clima y características
El clima al empezar y la subida y bajada de características son los de Black 2 / White 2, con los
mismos gráficos, movimiento, sonidos y tiempos. `tools/battle/build_bw2_effects.py` los saca de
pokebw2:
- **Guiones:** `res/battle/animations/effects/NNN.s` (efecto `0x231 + NNN`): 048 subida
  (`BtlvCore_StartRankUpEffect`), 049 bajada, 055 lluvia, 056 granizo, 057 arena, 058 sol
  (`sWeatherStartTable` de `btl_client.c`). Quedan en `data/battle/bw2_effects.json` como lista de
  comandos: fundido del escenario (`PaletteFade`) y de los Pokémon (`McssPalFade`), cámara
  (`CameraMovePreset` 15 al Pokémon, 17 de vuelta), sonido (`PlaySE`), partículas
  (`EmitterAddOrtho`) y esperas.
- **Partículas:** `graphics/battle/particles/<N>/` (`particles.json` y texturas, tal cual): 155, 156,
  371, 411, 412 y 428.
- **Sonidos:** `audio/sfx/battle/effects/be_se_*.ogg` (`SEQ_SE_BE_SE_12/13/017-020`, con
  `tools/rpg/nds_sseq.py`).
- **Posiciones:** el script proyecta los puestos de B2W2 (`btlv_mcss.c`) con la cámara de
  combate (`btlv_camera.c`) como `BtlvEffvm_ProjectToScreen`. La subida y bajada se colocan
  respecto a los pies del Pokémon de Nova; el clima, respecto al centro del encuadre normal.

`Bw2EffectPlayer` hace los comandos a 60 pasos por segundo. `SplEmitter` es la traducción de
`lib/spl` de pokebw2 (emisión, generador aleatorio, animaciones de tamaño, color, opacidad y
textura, partículas hijas, billboards y polígonos). Las partículas no crecen con el acercamiento
de la cámara, como las ortográficas de la DS. Las escalas de `EmitterAddOrtho` solo valen para el
lado rival, como en `BtlvEffvm_InitEmitter`.

```gdscript
var p := view.play_bw2_effect("stat_up", slot)   # null sin animaciones o sin el efecto
if p: await p.finished
```

**Varias características a la vez** (Avivar, Paz Mental, Danza Dragón, Rapidez Corpo...):
Showdown escribe un `-boost` por característica y en B2W2 el servidor también pide un efecto por
cada una (`ServerDisplay_StatChange` → `SC_STAT_UP_EFFECT`). Como el guion del efecto acerca la
cámara al Pokémon y la devuelve, eso eran dos acercamientos seguidos. La escena de combate agrupa
los `-boost` (o `-unboost`) seguidos del mismo Pokémon (`_boost_group` en `battle_scene.gd`): un
solo efecto, un solo encuadre, y después un mensaje por característica. Cualquier otra línea entre
medias (otro movimiento, otro Pokémon, una subida tras una bajada como en Rompecoraza) empieza un
grupo nuevo.

Si un proyecto borra `data/battle/bw2_effects.json` o un efecto, el combate usa la animación de
Essentials del mismo nombre. Prueba: `tests/test_bw2_effects.tscn` (con Avivar: un efecto y dos mensajes).

### Mensajes y daño del clima
Como en pokebw2 (`btl_client.c` `BattleClient_ScWeatherStart`/`ScWeatherEnd`, `btl_server_flow.c`
`ServerControl_TurnCheckWeather`/`ServerControl_WeatherDamage`; textos de `res/text/system/0019.txt`
y `0018.txt`):

| Caso | pokebw2 | Escena (`BattleScene`) |
|---|---|---|
| Empieza el sol / lluvia / arena / granizo (`-weather\|X`) | animación y luego «The sunlight turned harsh!», «It started to rain!», «A sandstorm kicked up!», «It started to hail!» | «¡El sol pega fuerte!», «¡Ha empezado a llover!», «¡Se ha desatado una tormenta de arena!», «¡Ha empezado a granizar!» |
| El clima sigue (`-weather\|X\|[upkeep]`) | nada: ni mensaje ni animación («The sandstorm rages.» / «The hail crashes down.» están en el banco pero ningún código los usa) | nada; con `weather_upkeep_messages` (como desde Gen 6), la animación y «El sol pega fuerte.», «Sigue lloviendo.», «La tormenta de arena arrecia.», «Sigue granizando.» |
| Daño (`-damage\|…\|[from] Sandstorm/Hail`) | «{0} is buffeted by the sandstorm!» / «…by the hail!» (y «The wild…», «The foe's…»), antes del golpe | «¡La tormenta de arena zarandea a X!» / «¡El granizo golpea a X!» (X, «X salvaje», «X enemigo»), luego el golpe y la barra |
| Acaba (`-weather\|none`) | «The sunlight faded.», «The rain stopped.», «The sandstorm subsided.», «The hail stopped.» | «El sol vuelve a brillar como siempre.», «Ha dejado de llover.», «La tormenta de arena ha amainado.», «Ha dejado de granizar.» |
| Un clima sustituye a otro | solo el nuevo (`ServerControl_ChangeWeatherCore`) | igual |
| Bucle Aire / Aclimatación | «The effects of weather disappeared.» | «Los efectos del tiempo atmosférico han desaparecido.» |

Los textos están en los `@export` del grupo «Clima» (`weather_start_texts`, `weather_end_texts`,
`weather_damage_texts`, `weather_upkeep_texts`, `weather_suppressed_text`), por id de Showdown
(también Nevada y los climas primigenios). `-weather|none` no dice qué clima acaba: la escena lo
guarda en `_weather`. En todos los mensajes, el Pokémon rival es «X salvaje» contra salvajes y
«X enemigo» contra entrenadores (`_who`).

El daño lo decide el simulador (Showdown), que coincide con B2W2 (`BtlCalc_GetWeatherDamage`,
manejadores de `BTL_EVENT_CHECK_WEATHER_DAMAGE`): 1/16 de los PS máximos (mínimo 1) a cada uno
por orden de velocidad; el granizo no daña a los de tipo Hielo ni a Funda, Muro Mágico, Gélido
(cura) o Manto Níveo; la arena, a los de tipo Roca, Tierra o Acero ni a Funda, Muro Mágico, Velo
Arena, Ímpetu Arena o Poder Arena; Excavar y Buceo libran (Vuelo, Bote y Golpe Umbrío no); el
turno en que el clima acaba no daña. Prueba: `tests/test_climas_combate.tscn`.

## Cámara de B2W2
`tools/battle/build_b2w2_camera.py` saca de los guiones de animación de pokebw2
(`res/battle/animations/moves/*.s`) lo que hace la cámara en cada uno de los 560 movimientos:
- los encuadres en orden (`CameraMovePreset`): al atacante, al objetivo o al campo;
- su duración en fotogramas y su «frenado»;
- los temblores (`CameraShake`).

Se escriben en `data/battle/move_camera.json`.

`BattleCamera` lo reproduce (`btlv_camera.c`, `btlv_effvm.c`):
- **Encuadres** (`BattleCameraSettings`, grupo *B2W2*). Al rival, la cámara avanza y lo ve
  **×1,5** (`foe_zoom`); al lado del jugador retrocede un poco, **×0,91** (`player_zoom`). Salen de
  las posiciones 3D de `sCamPosSingle`/`sCamTargetSingle` y `DEFAULT_POS_SINGLE`.
- **Frenado** (`BtlvCamera_Update`): el recorrido es lineal y, tras `brake` pasos, el paso se
  reduce a la mitad. Así, 16 fotogramas con frenado a los 8 duran 24.
- **Plano general en individuales:** no mueve la cámara, como en B2W2.
- **Temblor** (`BtlvCamera_Shake`): horizontal o vertical. La amplitud está en unidades 3D
  (`shake_px_per_unit` = 41 px) y cada vuelta son 4 pasos. Terremoto, por ejemplo, tiembla en
  horizontal.

**Orden de un movimiento**, como en B2W2:
1. Se recorren los encuadres del movimiento (`move_shots`), con la embestida si es físico y el
   temblor si lo tiene.
2. La cámara **vuelve** al encuadre normal (`reset_b2w2`: 16 fotogramas con frenado 8).
3. Después llegan el golpe y la barra de PS.

**Debilitado:** en individuales la cámara no se mueve.

## Posiciones (las de Essentials)
Las coordenadas son las de la escena de combate de Essentials: fondo de 512×288, punto del
jugador en (128, 304) y del rival en (384, 176). Son las posiciones por defecto de los
marcadores `PlayerSpot` y `FoeSpot`; los puestos de dobles y triples se suman a ellos.
- El suelo del jugador se coloca por su borde de abajo; el del rival, por su centro.
- Cada Pokémon se coloca por su centro de abajo, más sus métricas ×2.
- Puestos: los pares son del jugador y los impares del rival. Desplazamientos:
  - dobles: `[-48,0] [48,0] [32,16] [-32,-16]`
  - triples: `[-80,0] [80,0] [0,8] [0,-8] [80,16] [-80,-16]`
- Orden de dibujo: el de `BattlerSprite.pbSetPosition`.

## La cámara (estilo Black 2 / White 2)
No es una cámara libre: trabaja con encuadres y transiciones que lanzan los eventos del combate.
- **Encuadre normal**, al elegir acción:
  - escala 1:1, con los píxeles exactos;
  - el borde de abajo del fondo queda justo encima de la caja de mensajes;
  - los lados se completan con el fondo reflejado.
  - Con `base_zoom = 1.25` el fondo ocupa los 640 px de ancho, pero corta el cielo.
- **Presentación** (`intro()`): empieza cerca del rival y se abre al encuadre normal.
- **Ataque** (`attack(usuario, objetivo, spread)`): se acerca al atacante, mantiene, pasa al
  objetivo y vuelve. Si el ataque es a varios (`[spread]`) o no tiene objetivo, pasa al plano
  general.
- **Plano general** (`wide()`) y **acercarse a un puesto** (`focus(puesto)`).
- Al abrir el menú de acción o el de equipo, vuelve al encuadre normal (`reset()`).
- Nunca enseña nada fuera del fondo ni de sus reflejos (`clamp_center`).

Solo mueve el contenido del escenario (`view.world`); los menús no se mueven. El balanceo en
reposo viene apagado (`idle_sway = 0`), porque no está confirmado que B2W2 lo tenga.

## Regenerar desde Essentials
`python3 tools/battle/build_battle_stages.py [ruta de Essentials]` (por defecto
`../LA BASE DE SKY`). Después, volver a generar la plantilla:
`godot --headless --editor --path . --script res://tools/battle/build_template.gd`.

Prueba: `tests/test_battle_stage.tscn`. Crea un proyecto nuevo y comprueba:
- los escenarios, las posiciones y la vista previa;
- la cámara: que se mueve, que vuelve al encuadre normal y que se puede desactivar;
- crear un escenario nuevo y usarlo en el combate.
