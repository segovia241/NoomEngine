# Hacia un MVP jugable

Qué tiene ya Nova, qué tiene Black 2 / White 2 (`../pokebw2`) y qué falta para un **MVP
bastante jugable**: un juego corto, de principio a fin, hecho con un proyecto que genera Nova.

Estado al 19/11/2026, rama `claude-mvp-fase2`. **Al cerrar un punto**, márcalo aquí y quítalo de
`PENDIENTES.md` si estaba allí.

## Qué es «MVP jugable»

Un jugador puede, sin el menú DEBUG:

1. **Empezar:** título → nueva partida → una presentación corta → elegir nombre (y aspecto) →
   recibir un Pokémon inicial.
2. **Recorrer** 3–5 mapas (pueblo, ruta, ciudad, cueva o edificio) con NPC que hablan, objetos en
   el suelo, Centro Pokémon y tienda.
3. **Combatir y capturar:**
   - capturar Pokémon salvajes y formar un equipo;
   - luchar contra entrenadores que le ven y vienen;
   - subir de nivel, aprender y olvidar movimientos, evolucionar.
4. **Gestionar** el equipo (orden, datos de cada Pokémon, objetos, curar), la mochila, el PC y la
   Pokédex. **Guardar** desde el menú y **continuar**.
5. **Perder** sin romper el juego: vuelve al último Centro Pokémon con la mitad del dinero.
6. **Ganar** un gimnasio con su medalla y llegar a un final (créditos o pantalla de fin).

Todo con contenido de ejemplo **en la plantilla**, para que cada proyecto nuevo lo tenga y lo
pueda cambiar.

## Nova como generador: plantilla y juego

| Va en la plantilla (cada proyecto nuevo) | Lo pone cada juego |
|---|---|
| Sistemas (`addons/nova_rpg`, `nova_battle`, `nova_script`) | Sus mapas, tilesets y música |
| Escenas y pantallas (combate, mochila, PC, Pokédex, menús) | Sus entrenadores (`data/trainers`), tablas de encuentros, tiendas |
| Contenido de ejemplo que se puede copiar (el Pueblo de prueba, `map_test.pks`, un entrenador) | Su historia: scripts `.pks`, flags, vars |
| Datos completos (Dex de 1.518 especies y formas, 790 objetos, movimientos, evoluciones) | Qué especies y objetos usa |
| Herramientas de Nova (editor de layouts, recursos, Battle Lab, escenas, sandbox) | — |

**Criterio para el MVP:** todo sistema del bucle de arriba tiene que estar en la plantilla y
funcionar con datos editables (recursos `.tres`, `.pks`, metadatos del inspector), sin tocar
código. Lo propio de cada juego (sus mapas y su historia) no lo pone Nova, pero sí uno de ejemplo.

---

## 1. Lo que ya está (comparado con B2W2)

**Leyenda:**
- ✅ completo para el MVP;
- 🟡 funciona pero le falta algo;
- ❌ no está.

La columna «pokebw2» dice de dónde sale cada sistema en B2W2.

### Mundo (mapa)
| Sistema | Estado | pokebw2 | En Nova |
|---|---|---|---|
| Movimiento y colisiones por casillas, elevación, salientes | ✅ | `field_player*.c`, `field_actor*.c` (ov036) | Port de pokeemerald (`RpgMap`, `ObjectEvent`, `PlayerAvatar`); `RPG_BASE.md` |
| NPC con tipos de movimiento (deambular, girar, rutas, copiar) | ✅ | `field_actor_movecode.c` | Los tipos de movimiento de pokeemerald |
| Bicis (carreras y acrobática), correr | ✅ | `field_player_grid.c` | |
| Surf | 🟡 | `hm_event.c`, `fldeff_surf_pokemon.c` | Funciona; no pide el movimiento ni la medalla |
| Cámara de B2W2 | ✅ | `field_camera.c` | `FIELD_CAMERA.md` |
| Puertas, warps, conexiones sin cortes, cartel del lugar, música por mapa | ✅ | `event_mapchange.c`, `field_place_name.c`, `entrance_camera.c` | `MAPS_TRAVEL.md` |
| Clima (11 de B2W2) con sonidos y volumen propio | ✅ | `weather*.c` (ov074–078) | `WEATHER.md` |
| Estaciones (por mes): tiles por estación, cartel con sus tiempos, Deerling/Sawsbuck, encuentros por estación | 🟡 | `season.c`, `event_season_banner.c`, `season_form.c` | `SEASONS.md`; sin luz, música ni hierba por estación |
| Día/noche y acabado moderno (shaders) | ✅ | `ev_time.c`, `field_light.c` | `SHADERS.md` (por shaders, no por paletas) |
| Encuentros salvajes: hierba, hierba oscura (dobles), fenómenos, surf, pesca | ✅ | `field_encount.c`, `enc_pokeset.c`, `effect_encount.c`, `event_fishing.c` | `WILD_ENCOUNTERS.md` |
| Transición al combate según terreno | 🟡 | `enceff.c`, ov148–154 | Faltan los cut-ins 3D 25 y 26 y los especiales de legendarios (`ENCOUNTER.md`) |
| Seguidores (equipo y NPC acompañante) | 🟡 | `pair_sys.c` | El acompañante no lucha a tu lado |
| Repelente, Cuerda Huida | ✅ | `itemuse_event.c` | |
| Scripts de eventos (NPC, mapscripts, flags, vars) | ✅ | `script_sys.c`, `scrcmd_*.c` | `.pks` (Poryscript), 90 comandos; `SCRIPTING.md` |
| Mapas de ejemplo | 🟡 | — | 3: Pueblo de prueba (con tendera y objetos en el suelo), Ruta 1, Centro Pokémon (enfermera, PC y dos NPC) |
| Centro Pokémon: enfermera, máquina con las Balls, PC | ✅ | `event_pokemon_center.c`, `scrcmd_buildmodel.c`, `global_2100` | `scripts/maps/pokecenter.pks`, `FLDEFF_POKECENTER_HEAL` (`PERDER_CENTRO.md`) |

### Combate
| Sistema | Estado | pokebw2 | En Nova |
|---|---|---|---|
| Reglas del combate (todas las generaciones) | ✅ | `btl_server_flow.c`, handlers (ov167, ov169) | Simulador de Showdown portado (`BATTLE_SIMULATOR.md`) |
| IA de los rivales | ✅ | `tr_ai.c` | La del simulador |
| Escena individual: presentación, cámara, animaciones, PS, mensajes | ✅ | `btlv_*.c` (ov168) | `BATTLE_STAGE.md` |
| Combate doble | 🟡 | `btlv_*`, `btl_client.c` | Sale bien; el menú solo elige por el primer Pokémon, sin objetivos ni un cuadro de PS por puesto |
| Triples y rotación | ❌ | | Fuera del MVP |
| Ventana de habilidad | ✅ | `btlv_scu.c` | `ABILITY_POPUP.md` |
| Megaevolución, Z, Dinamax, Tera | ✅ | — | `BATTLE_MECHANICS.md` (extra sobre B2W2) |
| Poké Balls al sacar Pokémon | ✅ | — | De Essentials, 26 Balls |
| Experiencia, EV, subir de nivel | ✅ | `btl_server_flow.c` | `EXPERIENCE.md` |
| Aprender movimientos al subir | ✅ | `waza_oboe` / `btl_client.c` | Con 4: olvidar uno en la ficha (modo olvidar) o desistir (`AprenderMovimiento`, `FICHA_POKEMON.md`); también caramelos, MT, evolución y tutor (`teachmove`) |
| Evolución (escena, cancelar, métodos) | 🟡 | `evolution_demo*.c` (ov284) | Faltan movimientos de evolución y métodos de contador (`EVOLUTION.md`) |
| Mochila en combate | ✅ | `b_bag*.c` (ov286) | |
| Cambiar de Pokémon, huir | ✅ | `b_plist*.c` (ov287) | |
| Captura | ✅ | `btl_server_flow_sub.c` (`ThrowBall`, `CheckBallCapture`), `btl_client.c` (`ScBallThrow`) | Fórmula de B2W2 (`CaptureCalc`), animación de Essentials, mote, equipo o PC (`BATTLE_STAGE.md`, *Captura*) |
| Final: mensajes, premio, música de victoria, fundido | ✅ | `btl_client.c` (`ExitTrainerBattle`...) | |
| Perder (volver al Centro Pokémon) | ✅ | `event_battle_lose.c`, `battle_lose_message.c`, `respawn_zone.c` | `Blackout`: texto sobre negro, curar, al último Centro (o a casa) y la frase de la enfermera; también desde un mapa 3D (`PERDER_CENTRO.md`) |
| Sprites de entrenador (rival y jugador) | ✅ | `btlv_effect.c`, `mcss.c`, `btl_client.c` | El rival aparece, se aparta y vuelve al vencerle; el jugador lanza; dos rivales; sombra |

### Pantallas y datos de la partida
| Sistema | Estado | pokebw2 | En Nova |
|---|---|---|---|
| Título, menú de inicio, Opciones (volúmenes, idioma) | ✅ | `title.c`, `startmenu.c` (ov162), `config_panel.c` (ov140) | `START_MENU.md` |
| Guardar / cargar (Continuar) | ✅ | `event_save.c`, `report.c` | GUARDAR en el menú del mapa (`SaveScreen`: resumen y «¿Quieres guardar?») y Continuar |
| Menú del mapa (Start) | 🟡 | `field_menu.c` | Pokédex, Mochila, PC, GUARDAR, Opciones (y DEBUG). Faltan POKéMON y Ficha de entrenador |
| Mochila en el mapa | ✅ | `itemmenu.c` (ov142) | `BAG.md` |
| PC (cajas) | ✅ | `box2*.c` (ov255) | `STORAGE.md` |
| Pokédex | ✅ | `pokedex*.c` (ov296–304) | `POKEDEX.md` |
| **Lista del equipo en el mapa** (ordenar, usar objeto, ver datos) | 🟡 | `pokelist.c`, `plist_*.c` (ov165) | `PartyScreen` (`docs/EQUIPO.md`): ordenar, dar y quitar objetos; falta la ficha (DATOS) |
| **Ficha de un Pokémon** (stats, movimientos, habilidad) | ❌ | `p_status.c`, `p_sta_*.c` (ov207) | |
| Ficha de entrenador, medallas | ❌ | `trainer_card.c`, `badge_view.c` (ov186) | `PlayerData.badges` existe |
| Escribir un nombre (jugador, mote) | ✅ | `name_input*.c` (ov280) | `NameInputScreen` con los gráficos, teclados, táctil y sonidos de B2W2 (`docs/NAME_INPUT.md`); `open_pokemon` para el mote al capturar |
| Nueva partida: presentación, profesor, inicial | ✅ | `new_game.c` (ov279), `intro*.c` (ov294) | `NewGameIntro` (secuencia de pasos, `NEW_GAME_INTRO.md`): el profesor se presenta y saca a su Pokémon, chico o chica con la pantalla de B2W2 (`GenderSelect`, cruceta o toque) y nombre; el inicial con la caja de B2W2 (`EleccionInicial`, `docs/ELEGIR_INICIAL.md`) |
| Mapa de la región / Vuelo | ❌ | `townmap*.c` (ov144), `event_fly.c` | |
| Datos de la partida: dinero, tiempo, flags, vars, Dex | ✅ | `savedata` | `PlayerData` |

### Herramientas de Nova
| Herramienta | Estado |
|---|---|
| Crear proyectos (plantilla `.novatpl`), sandbox | ✅ |
| Editor de layouts y tilesets, lista de mapas | 🟡 (crear mapas nuevos sigue pasando por el editor de Godot) |
| Recursos (sprites, iconos, gritos por lotes) | ✅ |
| Battle Lab, simulador, escenas sueltas | ✅ |
| Scripts: compilador, coloreado VS Code | ✅ |
| Editores de entrenadores, tablas de encuentros, tiendas | 🟡 (son recursos que se editan en el inspector de Godot; sin pestaña propia) |

---

## 2. Lo que falta para el MVP

Por orden: cada fase deja el juego más jugable que la anterior. Cada punto dice de dónde portarlo
en pokebw2 (y en pokeemerald si allí es más simple).

### Fase 1 · El bucle básico (imprescindible)
1. ✅ **Captura** (`btl_server_flow_sub.c`: `ThrowBall`, `CheckBallCapture`; `btl_client.c`:
   `BattleClient_ScBallThrow`): hecha. La fórmula de B2W2 con su punto fijo, Balls, estados,
   hierba oscura y captura crítica (`CaptureCalc`), las sacudidas con la animación de Essentials
   (`PokeballThrowCapture`), «¡Ya está! ¡X atrapado!», la Pokédex, el mote (`NameInputScreen`), al
   equipo o al PC con su Ball y `B_OUTCOME_CAUGHT` (`docs/BATTLE_STAGE.md`, *Captura*).
2. ✅ **Olvidar un movimiento** al aprender uno con cuatro (`btl_client.c`, la secuencia de
   `waza_oboe`): «¿Olvidar uno?», elegir y «1, 2 y… ¡ya está!». Sirve también en el mapa (MT,
   tutor).
3. ✅ **Perder** (`event_battle_lose.c`, `battle_lose_message.c`, `respawn_zone.c`): hecho con
   `Blackout` (`scripts/system/blackout.gd`; `docs/PERDER_CENTRO.md`): tras el dinero perdido, el
   texto de B2W2 sobre negro, el equipo curado y al sitio de `setrespawn` (el último Centro donde
   curó la enfermera, o la llegada del mapa donde empezó la partida), y allí la enfermera dice su
   frase y cura con su máquina. Vale también si el combate empezó en un mapa 3D o lo pidió un script
   (que no sigue).
4. ✅ **Centro Pokémon** (`event_pokemon_center.c`, `global_2100`): la enfermera
   (`scripts/maps/pokecenter.pks`) pregunta, pone una Ball por Pokémon en la máquina con la
   fanfarria de B2W2 (`dofieldeffect(FLDEFF_POKECENTER_HEAL)`), cura y hace `setrespawn`; en
   `pokecenter.tscn` hay dos NPC y el PC abre `StorageScreen` (`special(ShowPokemonStorageSystemPC)`).
5. ✅ **GUARDAR en el menú del mapa** (`event_save.c`): hecho con `SaveScreen`
   (`scripts/ui/save/save_screen.gd`): resumen (nombre, medallas, Dex, tiempo), «¿Quieres
   guardar?» y `GameState.save_game`.
6. 🟡 **Lista del equipo en el mapa** (ov165 `pokelist.c`): hecha con `PartyScreen`
   (`docs/EQUIPO.md`):
   - ✅ ordenar (cambiar de posición, con el deslizamiento de B2W2);
   - ✅ dar y quitar objetos;
   - usar objetos (ya está en la mochila);
   - abrir la ficha: DATOS emite `datos_pedidos`; falta la ficha (punto 7).
7. **Ficha de un Pokémon** (ov207 `p_status.c`): datos, stats, movimientos y habilidad. La usan la
   lista del equipo, el PC y la captura.

### Fase 2 · Un mundo con algo que hacer
8. **Entrenadores que te ven** (`event_trainer_eye.c`, `scrcmd_trainer.c`):
   - mirar en línea recta (`trainer_type` y `trainer_range` del `ObjectEvent` ya están);
   - «!»;
   - acercarse;
   - correr su script (`trainerbattle_single`);
   - su música desde que te ve.
9. ✅ **Sprites de entrenador en el combate** (`btlv_effect.c`, `mcss.c`): hecho.
   - Los 219 sprites de B2W2 (frente y espalda) con sus animaciones horneadas a fotogramas:
     `tools/extract/extract_bw2.py entrenadores` (`docs/EXTRACTOR_BW2.md`); la plantilla lleva los
     suyos (`tools/battle/build_trainer_sprites.py`) y los dibuja `BattleTrainerSprite`.
   - El rival (`TrainerData.sprite`) aparece en negro, recupera el color, hace su animación y se
     aparta al sacar a su Pokémon; el jugador (Nate o Rosa según `PlayerData.appearance`) lanza la
     Poké Ball y se desvanece (efectos `BTLV_EFFECT_FIRST` + 1, 3, 6, 7 y 8).
   - Música de «te ha visto» (`TrainerData.encounter_music`, `SEQ_BGM_EYE_*`) desde su texto.
   - Al vencerle vuelve a entrar con su frase (efectos + 63 y + 64); con
     `trainerbattle_two_trainers`, dos rivales (uno por Pokémon); sombra como la de los Pokémon.
   - Por clase (`TrainerData.class_id`): sprite y músicas de «te ha visto», combate y victoria.
10. ✅ **Tienda** (`scrcmd_shop.c`): hecha.
    - `pokemart(Lista)` en los scripts; el juego registra la pantalla con
      `NovaScript.register_screen("shop", ...)`;
    - `ShopScreen` (`scripts/ui/shop/shop_screen.gd`): comprar y vender con la mochila y el dinero;
    - la Tendera del Pueblo de prueba.
11. ✅ **Objetos en el suelo y ocultos** (`hidden_item.c`, pokeemerald `finditem`): hecho.
    - comando `finditem` (da el objeto, quita el `ObjectEvent` y pone su `event_flag`);
    - Poké Ball del suelo (`data/characters/item_ball.tres`) y un objeto oculto (un ObjectEvent sin
      gráfico) en el Pueblo de prueba.
12. ✅ **Comandos de script que faltan para el contenido:** hechos (`SCRIPTING_REFERENCIA.md`,
    «Viajes y equipo»):
    - `warp` / `warpsilent` / `warpteleport` (por `RpgMapTravel`: fundido, llegada a un warp, a unas
      casillas o al centro);
    - `setrespawn` (guarda el sitio en `PlayerData.respawn_*`; lo usa el punto 3, perder);
    - `playbgm`, `savebgm`, `fadenewbgm`, `fadedefaultbgm`, `fadeoutbgm` / `fadeinbgm`, y
      `playfanfare` / `waitfanfare`;
    - `addobject`, `showobjectat` y `hideobjectat`;
    - `fadescreen` y `fadescreenspeed` (a negro o blanco);
    - `checkpartymove`.
    - Quedan fuera `setmetatile` y `giveegg` (ver `PENDIENTES.md`).

    Además, `msgbox` deja la caja abierta hasta `release`, como pokeemerald, y `finditem` y
    `giveitem` suenan con la fanfarria de objeto de B2W2.

13. **Movimientos de campo con requisito** (`hm_event.c`, `fldeff_cut.c`, `field_gimmick*`):
    - Corte (árbol);
    - Fuerza (roca que se empuja);
    - Golpe Roca;
    - Surf pidiendo el movimiento (y la medalla, si se quiere).

    Con `checkpartymove` y objetos de mapa.

### Fase 3 · Principio y final
14. ✅ **Escribir un nombre** (ov280 `name_input.c`): `NameInputScreen` (la de B2W2, `docs/NAME_INPUT.md`) usada para el
    jugador al empezar y para el mote al capturar (`NameInputScreen.open_pokemon`).
15. ✅ **Nueva partida** (ov279 `new_game.c`, ov294 `intro*.c`): hecha con `NewGameIntro`
    (`scenes/system/new_game_intro.tscn`):
    - presentación del profesor como en B2W2 (fundidos, música que sube, el profesor se aparta y
      saca a su Pokémon de la Poké Ball con su vuelo, destello, caída y grito), hecha como una
      secuencia de pasos editable en el inspector (`docs/NEW_GAME_INTRO.md`,
      `docs/guia_claude/12_presentacion_profesor.md`);
    - aspecto (`PlayerData.appearance`: chico o chica) con la pantalla de B2W2 (`GenderSelect`,
      `scenes/system/gender_select.tscn`: los dos personajes y sus bandas, cruceta + A o toque,
      «¿seguro?» y vuelta atrás; gráficos de `tools/rpg/build_gender_select.py`,
      `docs/guia_claude/07_eleccion_genero.md`) y nombre;
    - NUEVA PARTIDA va a la presentación y esta al mapa de inicio.
    - el inicial (punto 16).
16. ✅ **Elegir el inicial** (`psel.c`, ov316): la caja con las tres Balls (`EleccionInicial`), en la
    presentación (`IntroStepStarter`) o con `choosestarter`; el rival con ventaja (`docs/ELEGIR_INICIAL.md`).
17. **Medallas y gimnasio de ejemplo:**
    - `PlayerData.badges` desde los scripts (comando `setbadge` / `checkbadge`, o flags);
    - un líder (`TrainerData` + script);
    - la medalla en la ficha de entrenador (ov186 `badge_view.c`).
18. **Final del juego:**
    - una pantalla de «fin» o créditos (ov266 `staff_roll_main.c`, ov267 `the_end.c`);
    - un script que la abre (comando `special(GameClear)`).

### Fase 4 · Pulido para que se sienta completo
19. **Mapa de la región y Vuelo** (ov144 `townmap.c`, `event_fly.c`).
20. **Ficha de entrenador** (ov186 `trainer_card.c`): nombre, dinero, tiempo, Pokédex y medallas.
21. **Combate doble completo:** elegir por cada Pokémon, objetivos y un cuadro de PS por puesto.
    Los combates dobles de entrenador en los scripts (`trainerbattle_double`).
22. **Música de victoria** de líder y campeón (`SEQ_BGM_WIN3`–`WIN6`) y **música de entrenador**
    por clase (`SPECIAL_TRAINER_BGM` de `enceff.c`).
23. **Guardería y huevos** (`day_care.c`, `egg_demo*.c`, ov307), si el juego lo necesita.
24. **Intercambios con NPC** (`fld_trade.c`).
25. **Herramientas de Nova para contenido:**
    - pestaña de entrenadores, de tablas de encuentros y de tiendas;
    - crear un mapa nuevo con su `.pks` desde la herramienta de mapas;
    - un `EditorImportPlugin` que compile los `.pks` (y quitar el paso manual al exportar).

---

## 3. Fuera del MVP

Lo que B2W2 tiene y un juego hecho con Nova no necesita para ser jugable. Se puede hacer más
adelante, pero no bloquea:

| De B2W2 | Overlays de pokebw2 |
|---|---|
| Todo lo de red: Wi-Fi, GTS, Unión, infrarrojos, Global Link, vídeos de combate, regalos misteriosos | ov000–011, 028–031, 173–182, 189–201, 214, 260–263 |
| C-Gear, Pokémon Dream World, rastreo de Pasaporte, Pase Unova | ov079–088, 197–199, 332 |
| Musicales, Pokéwood, Avenida Unión, Ciudad Negra / Bosque Blanco | ov012 (musical), 062, 208–211, 322–325, 137 |
| Torre de Combate (PWT, Metro Batalla), Casa de Retos | ov050, 055–057, 134, 191, 320, 327 |
| Gimmicks de cada gimnasio y lugar de B2W2 | ov091–133 |
| Medallas de logros, Radar de Investigación, Misiones de Festival, Grutas Ocultas | ov143, 145, 187, 309–310, 024–027 |
| Combates triples y rotatorios, cámara 3D de los combates | ov168 |
| Correo, Pokédex de hábitats, Ruina Abisal, Gran Pantano… | ov215, 303, 054… |

---

## 4. Resumen

| Área | ✅ | 🟡 | ❌ para el MVP |
|---|---|---|---|
| Mundo | Movimiento, NPC, mapas y viajes, clima, día/noche, encuentros, scripts, objetos en el suelo, tienda | Surf sin requisito, transiciones 3D, acompañante en combate | Entrenadores que te ven, movimientos de campo, Centro Pokémon con enfermera |
| Combate | Simulador, IA, escena individual, mecánicas, experiencia, final | Dobles, olvidar movimientos, evolución especial | **Captura**, **perder (Centro)**, sprites de entrenador |
| Pantallas | Título, inicio, opciones, mochila, PC, Pokédex, guardar/cargar, nombre | Menú del mapa, nueva partida (sin inicial) | **Lista del equipo**, **ficha del Pokémon**, inicial, ficha de entrenador, mapa y Vuelo, fin |

**Lo más corto para un juego que se pueda terminar:** la fase 1 completa más los puntos 8, 10,
11, 12, 14, 15, 16, 17 y 18. Con eso se puede hacer un juego de un pueblo, una ruta y un gimnasio:
empezar, elegir inicial, capturar, luchar, curarse, comprar, ganar la medalla y ver el final.
