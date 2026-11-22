# Integraciones de Nova (árbol de avance)

Todo lo integrado en NoomEngine (Nova y la plantilla de los juegos), como un árbol: cada integración
tiene sus detalles y cada detalle su porcentaje. **El porcentaje de una rama es la media de sus
hijos** (redondeada); al cambiar un detalle, recalcula hacia arriba hasta la raíz.

- 100 %: hecho y con prueba en `tests/`.
- 1–99 %: funciona en parte; el detalle dice qué falta.
- 0 %: no está.

Fuentes al crearlo (21/11/2026): `docs/MVP.md`, `docs/PENDIENTES.md`, `docs/EDITOR_MAPAS_DISENO.md` y
los commits de `master`. Cómo mantenerlo: `seguimiento_claude/README.md`.

**Nova en total: 71 %**

---

## 1. Mundo (mapa) — 71 %
- **Movimiento y colisiones por casillas, elevación, salientes** — 100 % (`docs/RPG_BASE.md`)
- **NPC con tipos de movimiento** (deambular, girar, rutas, copiar) — 100 %
- **Bicis y correr** — 100 %
- **Surf** — 33 %
  - Surfear — 100 %
  - Pedir el movimiento — 0 %
  - Pedir la medalla — 0 %
- **Cámara del mapa de B2W2 (2D, zoom ×2)** — 100 % (`docs/FIELD_CAMERA.md`)
- **Puertas, warps, conexiones sin cortes, cartel del lugar, música por mapa** — 100 % (`docs/MAPS_TRAVEL.md`)
- **Clima (11 de B2W2) con sonidos y volumen propio** — 100 % (`docs/WEATHER.md`)
- **Estaciones** — 50 % (`docs/SEASONS.md`)
  - Tiles por estación — 100 %
  - Cartel de la estación — 100 %
  - Encuentros por estación — 100 %
  - Formas de Deerling/Sawsbuck — 50 % (cambian de especie; sin sprites de las formas)
  - Luz y horas del día por estación — 0 %
  - Música por estación — 0 %
  - Hierba que se mueve por estación — 0 %
- **Día/noche y shaders** — 100 % (`docs/SHADERS.md`)
- **Encuentros salvajes** (hierba, hierba oscura, fenómenos, surf, pesca) — 100 % (`docs/WILD_ENCOUNTERS.md`)
- **Transición al combate** — 25 % (`docs/ENCOUNTER.md`)
  - Transiciones por terreno (efectos de cuadros) — 100 %
  - Cut-ins 3D 25 y 26 — 0 %
  - Especiales (legendarios, Zoroark, onda negra) — 0 %
  - Música que empieza con la transición — 0 %
- **Seguidores** — 62 % (`docs/FOLLOWERS.md`)
  - El equipo te sigue — 100 %
  - NPC acompañante — 100 %
  - El acompañante lucha a tu lado — 0 %
  - Variocolores en el mapa — 50 % (faltan ~40 en la fuente)
- **Repelente y Cuerda Huida** — 100 %
- **Eventos de mapa** (cámara de evento, globos, disparadores) — 100 % (`docs/guia_claude/11_eventos_mapa.md`)
- **Entrenadores en el mapa** — 50 %
  - Luchar al hablarles — 100 %
  - Música de «te ha visto» — 100 %
  - Línea de visión — 0 %
  - «!» y acercarse — 0 %
- **Movimientos de campo con requisito** (Corte, Fuerza, Golpe Roca) — 0 %
- **Centro Pokémon** — 0 %
  - Enfermera que cura (`setrespawn`) — 0 %
  - NPC en `pokecenter.tscn` — 0 %
  - PC del Centro — 0 %
- **Mapas de ejemplo** — 60 % (Pueblo de prueba, Ruta 1, Centro Pokémon, Pueblo Esmeralda; falta un gimnasio)
- **Mapa 3D de B2W2** (Ciudad Hiún, recreado con sus recursos; `docs/MAPA_3D_BW2.md`) — 71 %
  - Modelos y texturas de los trozos (repetición, espejo y recorte por eje) — 100 %
  - Edificios y objetos del mapa (props) — 100 %
  - Terreno: alturas y colisiones — 90 % (falta la capa 2 de los trozos con puentes)
  - Cámara del campo de B2W2 — 100 %
  - Jugador (billboard) andando y corriendo — 90 % (sin saltos de salientes)
  - Sprite del jugador a píxeles enteros y por delante de lo que tiene detrás — 100 %
  - Resolución (ventana con antialiasing, juego o DS) y fondo — 100 %
  - Acceso desde DEBUG — 100 %
  - Empezar la partida nueva en el mapa 3D (delante de la casa), Esc solo desde DEBUG — 100 %
  - Menú de Start, guardar y continuar en el mapa 3D — 100 %
  - NPC de prueba (quieto, mirar alrededor, deambular) que ocupan su casilla y hablan — 100 %
  - Sombras de los actores (kage de fldeff_shadow.c) — 100 %
  - Agua y Surf (flag de agua, orillas, Sí / No, saltos de entrada y salida) — 100 %
  - Encuentros salvajes en la hierba alta del 3D — 0 %
  - Luces de los actores y bordes — 0 %
  - Animaciones de texturas (agua, flores) — 0 %
  - Música de la zona — 0 %
  - Warps, carteles y scripts — 0 %

## 2. Combate — 78 %
- **Reglas (simulador de Showdown portado)** — 100 % (`docs/BATTLE_SIMULATOR.md`)
- **IA de los rivales** — 100 %
- **Escena individual** (presentación, cámara, animaciones, PS, mensajes) — 100 % (`docs/BATTLE_STAGE.md`)
- **Combate doble** — 60 %
  - Presentación de dobles — 100 %
  - Elegir por cada Pokémon (una mecánica por turno, mochila, atrapados) — 100 %
  - Objetivos de los movimientos — 100 %
  - Cuadro de PS por puesto — 0 %
  - Compañero del jugador (multi) — 0 %
- **Ventana de habilidad** — 100 % (`docs/ABILITY_POPUP.md`)
- **Megaevolución, Z, Dinamax, Tera** — 100 % (`docs/BATTLE_MECHANICS.md`)
- **Poké Balls al sacar Pokémon** (26 de Essentials) — 100 %
- **Experiencia, EV, subir de nivel** — 100 % (`docs/EXPERIENCE.md`)
- **Aprender movimientos** — 50 %
  - Aprender con hueco libre — 100 %
  - Olvidar uno con cuatro — 0 %
- **Evolución** — 50 % (`docs/EVOLUTION.md`)
  - Escena y cancelar — 100 %
  - Métodos de nivel, objeto e intercambio — 100 %
  - Métodos de contador y evento — 0 %
  - Movimientos de evolución — 0 %
- **Mochila en combate** — 100 %
- **Cambiar de Pokémon y huir** — 75 %
  - Cambiar de Pokémon — 100 %
  - Contra entrenadores no se puede huir (aviso de B2W2, otra vez el menú) — 100 %
  - Objetos de huida bloqueados contra entrenadores — 100 %
  - Huida de salvajes con la fórmula de velocidad, Humo/Fuga y atrapamiento (Sombra Trampa, Trampa Arena) — 0 % (siempre escapa)
- **Captura** — 0 %
  - Fórmula — 0 %
  - Sacudidas y animación — 0 %
  - Mensaje y mote — 0 %
  - Al equipo o al PC, y a la Pokédex — 0 %
- **Final del combate** (mensajes, premio, música de victoria, fundido) — 100 %
- **Perder** — 25 %
  - Dinero perdido — 100 %
  - Volver al último Centro Pokémon — 0 %
  - Curar al llegar — 0 %
  - Fundido y mensaje — 0 %
- **Sprites de entrenador** (rival y jugador) — 90 % (la entrada al vencerle es aproximada)

## 3. Pantallas y datos de la partida — 56 %
- **Título, menú de inicio, Opciones** — 100 % (`docs/START_MENU.md`)
- **Guardar y continuar** — 100 %
- **Menú del mapa** — 70 % (faltan POKéMON y la ficha de entrenador)
- **Mochila** — 100 % (`docs/BAG.md`)
- **PC (cajas)** — 100 % (`docs/STORAGE.md`)
- **Pokédex** — 100 % (`docs/POKEDEX.md`)
- **Lista del equipo en el mapa** — 0 %
- **Ficha de un Pokémon** — 0 %
- **Ficha de entrenador y medallas** — 0 %
- **Escribir un nombre** — 90 % (`docs/NAME_INPUT.md`; falta el mote al capturar)
- **Nueva partida** — 75 % (`docs/NEW_GAME_INTRO.md`)
  - Presentación del profesor — 100 %
  - Chico o chica — 100 %
  - Nombre — 100 %
  - Elegir el inicial — 0 %
- **Gimnasio y medallas** (`setbadge`, líder de ejemplo) — 0 %
- **Mapa de la región y Vuelo** — 0 %
- **Final del juego (créditos)** — 0 %
- **Datos de la partida** (dinero, tiempo, flags, vars, Dex) — 100 %

## 4. Herramientas de Nova — 80 %
- **Crear proyectos, plantilla `.novatpl` y sandbox** — 100 % (`docs/SANDBOX.md`)
- **Jugar dentro de Nova (pestaña Jugar)** — 100 % (`docs/JUGAR_EN_NOVA.md`)
- **Estilo de la app y tema del juego** — 100 % (`docs/ESTILO_NOVA.md`, `docs/TEMA_JUEGO.md`)
- **Recursos por lotes** (sprites, iconos, gritos) — 100 %
- **Battle Lab y escenas sueltas** — 100 %
- **Scripts `.pks`** — 72 % (`docs/SCRIPTING.md`)
  - Compilador — 100 %
  - Coloreado en VS Code — 100 %
  - Comandos — 90 % (faltan `trainerbattle_double`, `setmetatile`, `giveegg`)
  - Compilar al importar (`EditorImportPlugin`) — 0 %
- **Extractor de B2W2** — 75 % (`docs/EXTRACTOR_BW2.md`)
  - Sprites de entrenador y su música — 100 %
  - Sprites del mapa (overworld) — 100 %
  - Mapas 3D (terreno, props, texturas; `tools/rpg/build_bw2_mapa3d.py`) — 60 % (probado en Ciudad Hiún)
  - Resto de gráficos, audio y animaciones — 40 %
- **Convertidor de pokeemerald** — 100 % (`docs/CONVERTIR_EMERALD.md`)
- **Editor de mapas (como Porymap)** — 33 % (`docs/EDITOR_MAPAS_DISENO.md`)
  - Fase 0: cimientos — 100 %
  - Fase 1: pintar — 100 %
  - Fase 2: eventos y probar — 100 %
  - Fase 3: cabecera, conexiones, borde y tamaño — 0 %
  - Fase 4: encuentros, proyecto y pintura avanzada — 0 %
  - Fase 5: Esmeralda y eventos nuevos del motor — 0 %
  - Fase 6: editor de tilesets — 0 %
  - Fase 7: mapa de región — 0 %
  - Fase 8: extras — 0 %
- **Editor de mapas 3D** (pestaña Mapas > Vista 3D; `docs/EDITOR_MAPAS_3D.md`) — 73 %
  - Vista con el material de la DS y cámara (orbital y la de B2W2) — 100 %
  - Elegir, mover con rejilla, girar, subir, duplicar y borrar props — 100 %
  - Deshacer y rehacer (byte a byte) y guardar — 100 %
  - Paleta de modelos e importar .glb con sus texturas — 100 %
  - Inspector del prop — 100 %
  - Ver colisiones — 100 %
  - Contacto con el suelo (huella y línea de color, «Sobre el suelo» en el inspector, «Al suelo» con el punto de apoyo) — 100 %
  - Pincel y goma (por celdas, saltando las ocupadas, un trazo = un paso de deshacer) — 100 %
  - Modelos de Naturaleza sacados de los trozos (árbol, árbol de monte, hierba alta, flores, jardinera; `tools/rpg/build_bw2_naturaleza.py`) — 100 %
  - Más vegetación (setos, vallas, otras zonas y juegos de texturas) — 0 %
  - Probar aquí (pestaña Jugar o ventana) — 100 %
  - Terreno editable (capa por casillas en la escena; pinceles en la fila «Terreno») — 88 %
    - Subir, bajar y aplanar con pincel 1, 3 o 5 y un paso de deshacer por trazo — 100 %
    - Acantilados con las texturas de B2W2 (pared y borde de hierba) — 100 %
    - Rampas y escaleras — 100 %
    - Tipo de suelo (hierba, hierba alta, camino, arena, baldosa, agua, roca) con su tipo de B2W2 — 100 %
    - En el juego: alturas, desniveles que no se cruzan y tipo (surf, encuentros) — 100 %
    - Ampliar el mapa en celdas vacías de la matriz — 100 %
    - Ver la capa y sus bordes en «Colisiones» — 100 %
    - Transiciones entre materiales, orillas y saltos de salientes — 0 %
  - Eventos sobre el mapa 3D (NPC, warps, carteles) — 0 %
  - Miniaturas en la paleta — 0 %
  - Crear mapas 3D nuevos y cambiar trozos desde el editor — 0 %
- **Editores de entrenadores, encuentros y tiendas** — 30 % (se editan en el inspector de Godot; sin pestaña propia)
