# Pendientes por revisar

Cosas que faltan o que quedaron a medias. Al resolver una, se borra de aquí.

## Motor de combate (Showdown transpilado)
- **`test_battle_native` no pasa entero** (visto el 2026-11-25, con el código generado igual que en HEAD):
  580/586. Fallan `fmt_gen91v1factory_001/002` (línea 15: el equipo de 1v1 Factory sale distinto;
  `PSPRNG.sample` recibe un String en vez de un Array en `random1v1FactorySet`) y
  `fmt_gen9superstaffbrosultimate_001/002` (línea 20). `fmt_gen9trademarked_*` entra en una recursión
  infinita (`_pokemon_getAbility_2` de `mod_trademarked_scripts.gd`) hasta que el tope de RAM mata la
  prueba, así que la batería entera no llega al final: hay que pasarla por grupos con el filtro.
  Son formatos de equipos aleatorios y mods; la exportación del combate (`export/combate`) no los lleva.

## Evolución
- **Movimientos de evolución exclusivos:** no se enseñan; solo los de su nivel.
- **Métodos de contador y evento:** el juego tiene que darles valor; hasta entonces no se cumplen
  (`LevelWalk`, `LevelCoins`, `LevelUseMoveCount`, `BattleDealCriticalHit`, `Event`…, con
  `Evolutions.register_check`).

## Seguidores
- **Aliado en combate del NPC acompañante:** `pair_trainer()` da su entrenador, pero el combate
  todavía no lo pone a tu lado en dobles.
- **Variocolor de mapa que falta en la fuente:** unas 40 especies de PokemonGodotPersonal no traen
  `overworld_shiny.png`; se copia la normal, así que en el mapa no se ven variocolores.

## Estaciones
- **Cartel al empezar la partida:** `RpgSeasonBanner` tiene el tipo `STANDALONE` (el de
  `EventGameOpening`), pero la plantilla no lo enseña al empezar.
- **Por portar:** luz y horas del día por estación (`rtc.c` `LIGHT_CHANGE_HOURS`), música por
  estación (`DecideZoneHeaderBGMID`), hierba que se mueve por estación (`fldeff_grass.c`), clima del
  calendario (`zone_weather.c`), Shaymin, registrar en la Pokédex la forma nueva de Deerling/Sawsbuck,
  cambiar la estación con Cuerda Huida/Excavar.
- **Tilesets:** las variantes salen de recolorear la vegetación con los colores de B2W2; no hay nieve
  dibujada en invierno ni árboles naranjas del todo en otoño (`docs/guia_claude/09_estaciones.md`).
- **Sprites de las formas:** Deerling/Sawsbuck cambian de especie (`Deerling-Summer`…); la plantilla
  no trae sprites de esas formas.

## Entrada al combate
- **Cut-ins 25 y 26 de B2W2** (Pokémon salvajes en suelo, cueva o arena): usan partículas y modelos
  3D de `fld3d_ci`, que no están portados; esos terrenos usan efectos de cuadros
  (`docs/ENCOUNTER.md`).
- **Efectos especiales sin portar:** el de Zoroark (modelo 11), los cut-ins de Reshiram, Zekrom y
  Kyurem, de las fuerzas de la naturaleza y de los espadachines místicos, y la onda negra de
  cambio de mapa.
- **Música:** B2W2 empieza la música de combate con la transición; aquí empieza al cargar el
  combate.

## NPC de combate
- **Entrenadores:** luchan al hablarles; falta que te vean y vengan (línea de visión de B2W2,
  `trainer_type`/`trainer_range` del ObjectEvent) y su sprite en el combate.

## Scripts (.pks)
- **Comandos por portar:** `trainerbattle_double` y los demás tipos de trainerbattle, `setmetatile`
  (los tiles de Nova no tienen número de metatile: habría que decidir qué es el id) y `giveegg`
  (el equipo aún no tiene huevos). `warp` no acepta un número de warp (los de Nova tienen nombre) y
  `addobject` solo hace salir a los objetos que no salieron por su `event_flag` (no a los que quitó
  `removeobject` en esa misma visita).
- **Música guardada:** `savebgm` y `playbgm(X, TRUE)` la apuntan (`NovaScript.saved_music`), pero el
  mapa no la usa al salir de un warp (`Overworld_PlaySpecialMapMusic`).
- **Exportar:** los `.pks` hay que incluirlos a mano en el filtro de exportación (`*.pks`). Un
  `EditorImportPlugin` que los compile al importar lo evitaría.

## Pantallas nuevas
- **Objetos ocultos:** son un ObjectEvent sin gráfico con `finditem`; no hay el aviso del «Buscaobjetos».
- **Tienda:** sin objetos de decoración y sin precios distintos por tienda.
- **Nueva partida:** sin elegir el inicial; el profesor y el jugador usan los sprites de mapa
  (no hay gráficos de presentación).

## Final del combate
- **Combates que se pueden perder** (los del rival de B2W2, que siguen tras perder): solo con
  `blackout_on_loss = false` en la escena de combate; `trainerbattle` no tiene aún la opción.
- **Perder:** la enfermera no hace la reverencia de B2W2 (el sprite no la tiene; mira abajo un
  momento) y en casa no hay madre que hable (la plantilla no tiene casa: se aparece en la llegada
  del mapa donde empezó la partida).
- **Músicas de victoria de líderes, Alto Mando y Campeón** (`SEQ_BGM_WIN3` a `WIN6`): ya las elige
  la clase (`TrainerData.class_id`), pero la plantilla no las lleva: hay que copiarlas del extractor
  a `audio/bgm/trainer/`.

## Poké Balls
- **Retirada:** la animación de Essentials (`ballBurstRecall`) no está portada: al retirarse, el
  Pokémon se desvanece.
- **Captura:** en dobles salvajes la Ball va al primer rival en pie (como `ThrowBall`), sin elegir;
  la Buceo Ball no mira el terreno de agua (solo `fishing`); no hay pases de poder ni la pantalla de
  registro de la Pokédex de B2W2 (solo su mensaje); la fanfarria y los sonidos son los de Essentials.
- **Dos Pokémon iguales sin mote:** el registro del combate los identifica por nombre, así que los
  dos usan la Ball (y la experiencia) del primero.

## Combate doble
- **Elegir por cada Pokémon:** la presentación de dobles funciona (salen los dos de cada lado),
  pero el menú solo elige por el primer Pokémon activo. Faltan la elección para el segundo, los
  objetivos de los movimientos y el cuadro de PS de cada puesto (ahora hay uno por lado).
- **Compañero del jugador en dobles** (multi con aliado): hay dos rivales
  (`trainerbattle_two_trainers`), pero no un segundo entrenador en el lado del jugador.

## Sprites y música de entrenadores (B2W2)
- **Entrada al vencerle aproximada:** el efecto + 63 coloca al entrenador y mueve la cámara con
  `TrainerMove` / `CameraMove` en coordenadas del mundo 3D (el intérprete de efectos no está
  decompilado); aquí entra en su sitio de la presentación deslizándose desde la izquierda.
- **Música de la plantilla:** solo lleva `eye_01` y `eye_02`; las demás (líderes, rival, Plasma…)
  salen solas por clase si se copian del extractor a `audio/bgm/trainer/`.
- **Prueba con el mapa cargado:** si una sonda que ha cargado `map_test` contiene una llamada a
  `NovaScript.trainer_data` (aunque no se ejecute), Godot 4.7 aborta al cerrar («corrupted size vs.
  prev_size»); `tests/data/trainer_sprites_probe.gd.txt` usa `load` por eso. Solo se ha visto al
  cerrar el proceso de la prueba, pero apunta a algo que se libera mal al salir; sin investigar.
