# Qué falta para un fangame completo hecho solo con Nova

Revisión del 23/11/2026 (la primera fue el 22/11): (A) lo que tiene Black 2 / White 2 (`../pokebw2`) y aún no tiene NoomEngine (la
plantilla de los juegos) y (B) lo que le falta a Nova para no tener que abrir Godot en ningún momento.
El detalle con porcentajes está en `seguimiento_claude/INTEGRACIONES.md`; el orden para el MVP, en
`docs/MVP.md`. Prioridad: **P1** sin esto no hay juego de principio a fin; **P2** hace falta para un
juego completo; **P3** extras de B2W2.

**Hecho desde la primera revisión**: captura completa (fórmula de B2W2, sacudidas, «¡Ya está!», mote,
equipo o PC, Pokédex, rechazos de la mochila y `FLAG_NO_BALLS`), perder (texto sobre negro, curar y
al último Centro o a casa), Centro Pokémon (enfermera con `setrespawn`, PC), bordes automáticos del
terreno 3D y Pokédex rápida. **Entrenadores que te ven** en 2D y 3D (línea de visión, «!», música,
acercarse; `event_trainer_eye.c`), **gimnasio y medallas** (`setbadge` / `checkbadge`, líder de ejemplo
con medalla y MT) y **ficha de entrenador** con las medallas en el reverso (`docs/ENTRENADORES.md`).
Queda de ellos: dos entrenadores que te ven a la vez (combate doble), el escondido que salta del
suelo y la caja de medallas en 3D (las medallas son iconos planos).

## A. Lo de pokebw2 que falta en NoomEngine

### Bucle básico (P1)
| Falta | De dónde en pokebw2 |
|---|---|
| **Olvidar un movimiento** al aprender con cuatro (combate, MT, tutor) | `btl_client.c` (`waza_oboe`) |
| **Elegir el inicial** en la partida nueva | `new_game.c` (ov279) |
| **Final del juego** (créditos) | `staff_roll` |

### Mundo (P2)
- **Movimientos de campo**: Corte, Fuerza, Golpe Roca, Cascada, Buceo, Vuelo, Excavar/Teletransporte
  (`hm_event.c`); el Surf aún no pide el movimiento ni la medalla.
- **Mapa de la región y Vuelo** (`townmap*.c` ov144, `event_fly.c`).
- **Objetos ocultos con el Zahorí/Buscaobjetos** (hoy son un evento sin gráfico).
- **Guardería y huevos** (poner, recoger, eclosión por pasos), **intercambio** con NPC.
- **Estaciones**: luz y horas del día, música y hierba por estación; sprites de las formas de Deerling/Sawsbuck.
- **Entrada al combate**: cut-ins 3D 25 y 26, especiales (legendarios, Zoroark, onda negra) y la música
  que empieza con la transición.
- **Acompañante que lucha a tu lado** (combate multi, `pair_sys.c`).
- **Mapas 3D**: puentes (capa 2 de los trozos), saltos de salientes, animación de puertas y cámara de
  entrada, carteles y scripts sobre el 3D, luces de los actores; solo hay 4 zonas generadas
  (Ciudad Hiún, su acceso, Ruta 19 y Floccesy): faltan el resto de Teselia.

### Combate (P2)
- Huida de salvajes con la fórmula de velocidad (hoy siempre escapa), Humo y atrapamiento.
- El entrenador que desvía la Ball con su animación (`SC_BALL_THROW_TRAINER`; hoy solo el mensaje).
- Perder sin volver al Centro (combates de evento) y la reverencia de la enfermera.
- Evolución: métodos de contador y de evento, movimientos de evolución.
- Combates triples y rotación (el cuadro de PS ya sirve para triples).
- Músicas de victoria de líderes, Alto Mando y Campeón; músicas de entrenador que faltan en la plantilla.
- Entrada del entrenador al vencerle (hoy aproximada).

### Extras propios de B2W2 (P3)
C-Gear, Pokéstar Studios, Avenida Unión, Torneo Mundial Pokémon (PWT), Caja de Medallas, Claros
Ocultos, Musical, Ciudad Negra / Bosque Blanco, Reto Mundial, Pokérus, tutores y recordador de
movimientos.

### Recursos (extractor de B2W2)
- Sprites de especie: nodos «idle» y secuencias 1-2 del MCSS.
- Resto de gráficos, audio y animaciones (~40 %): músicas de zonas y entrenadores, efectos de movimientos.
- Mapas 3D del resto de zonas (`build_bw2_mapa3d.py --zona`), más vegetación (setos, vallas, otros juegos de texturas).

## B. Lo que le falta a Nova para no necesitar Godot

| # | Falta | Hoy se hace… |
|---|---|---|
| 1 | **Mapas 2D completos** (fases 3-8 del editor): crear mapas nuevos, cabecera (música, clima, tipo, cartel), conexiones, borde y tamaño, encuentros por mapa, pintura avanzada | en el editor de Godot |
| 2 | **Editor de tilesets** (metatiles, comportamientos, animaciones, estaciones) | en Godot o con los conversores |
| 3 | **Editores de datos con pestaña propia**: entrenadores (equipo, IA, premio, sprite, música), tablas de encuentros, tiendas, objetos, regalos e iniciales | en el inspector de Godot |
| 4 | **Scripts `.pks` dentro de Nova**: editor con coloreado y errores, compilar al guardar o importar, y los comandos que faltan (`trainerbattle_double` y demás, `setmetatile`, `giveegg`) | en VS Code |
| 5 | **Editor 3D**, lo que queda: saltos de salientes, editar warps (destino) y carteles/scripts, poner o cambiar trozos, cabecera del mapa 3D (nombre, música, clima, cámara), miniaturas en la paleta | — |
| 6 | **Panel del proyecto**: nombre e icono del juego, resolución, pantalla de título, presentación del profesor, estilos de mensajes, tema del juego, Pokédex regional | en el inspector de Godot o en `project.godot` |
| 7 | **Música y sonidos**: importar audio, puntos de bucle y asignarlo a mapas y combates | creando `.tres` en Godot |
| 8 | **Pantallas personalizables** (ficha, equipo, menús) sin editar escenas | «Editar la plantilla en Godot» |
| 9 | **Flags, vars y textos**: lista con nombres y dónde se usan, traducciones | a mano en los scripts |
| 10 | **Exportar el juego** (Windows, Linux, Android, web) desde Nova, con los `.pks` incluidos solos | con el exportador de Godot |
| 11 | **Validar el proyecto**: warps sin destino, scripts que no compilan, recursos que faltan | — |
| 12 | **Limpiar pestañas antiguas** («Regions», «Layout Map», «Maps») y dejar una sola de mapas | — |

**Orden propuesto**: A-P1 (el bucle jugable) → B1, B3 y B4 (crear contenido sin Godot) → B5 y A-Mundo
(mapas completos en 2D y 3D) → B6, B7 y B10 (configurar y publicar) → el resto.
