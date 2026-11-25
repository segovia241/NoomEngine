# Ramas hechas y SIN fusionar (pendientes de decidir)

Trabajo ya hecho en ramas propias, subidas a origin, que **no** está en `claude-summary-bw2` / `master`.
El usuario decidió (25/11/2026) dejarlas aparte: se integran solo cuando él lo pida, y solo si
quedan **validadas al 100 %** (sus pruebas pasan y las del sistema tocado fallan igual que antes).

**Regla para Claude**: antes de empezar cualquier petición, mira esta lista. Si lo pedido (o parte)
ya está en una de estas ramas, **avisa antes de hacer nada**: di qué rama lo tiene, qué trae, cómo
verificarlo (abajo) y pregunta si fusionarla o rehacerlo. No lo vuelvas a programar sin preguntar.
Al fusionar una, quítala de aquí y actualiza `INTEGRACIONES.md` y `docs/FALTA_FANGAME.md`.

Ver una rama sin tocar la de trabajo: sus worktrees en `.claude/worktrees/` (columna *Worktree*), o
`git log claude-summary-bw2..<rama>` y `git diff claude-summary-bw2...<rama>`. Prueba rápida de
fusión sin tocar nada: `git merge-tree --write-tree --name-only claude-summary-bw2 <rama>`.

---

## `claude-entrenadores-gimnasio`
- **Trae**: entrenadores que te ven como B2W2 (`event_trainer_eye.c`: línea de visión, «!», se acercan,
  en mapas 2D y 3D); gimnasio de ejemplo con líder, `setbadge` y medallas; ficha de entrenador
  (`trainer_card.c`, `badge_view.c`) en el menú del mapa.
- **Palabras clave** (avisar si se piden): visión, te ven, «!», acercarse, gimnasio, líder, medallas,
  `setbadge`, ficha de entrenador, trainer card, caja de medallas.
- **Commits**: 6e1fd993 (visión), b2ad6c9a (gimnasio, medallas y ficha).
- **Docs**: `docs/ENTRENADORES.md`. **Prueba**: `tests/test_entrenadores.gd`.
- **Worktree**: `.claude/worktrees/agent-a859143e0201d74b5`.
- **Al fusionar**: conflictos en `docs/FALTA_FANGAME.md`, `seguimiento_claude/INTEGRACIONES.md` y
  `tests/run_all.sh` (solo documentos y la lista de pruebas). Comparte `TrainerData`
  (`intro_text` / `after_text`) con `claude-nova-datos`: fusionarlas juntas y unificar esos campos.

## `claude-nova-datos`
- **Trae**: pestaña **Datos** de Nova para editar sin el inspector de Godot: entrenadores (equipo,
  clase de B2W2, sprite, IA, dificultad, premio, música, frases), tablas de encuentros, tiendas,
  objetos y regalos (FALTA_FANGAME B3).
- **Palabras clave**: pestaña Datos, editor de entrenadores, editor de encuentros, tiendas, objetos,
  regalos, editar datos sin Godot.
- **Commits**: 2fe606da (entrenadores y encuentros), b7ed243c (tiendas, objetos, regalos y docs).
- **Docs**: `docs/NOVA_DATOS.md`. **Prueba**: `tests/test_nova_datos.gd`.
- **Worktree**: `.claude/worktrees/agent-a537050132291d096`.
- **Al fusionar**: conflicto solo en `tests/run_all.sh`; ver `TrainerData` con la rama de arriba.

## `claude-editor-3d-fase2`  ⚠ incompleta
- **Trae** (editor de mapas 3D desde Nova): 2.1 warps (poner, mover, borrar, destino 3D o 2D, tipo
  borde, transición); 2.2 carteles, scripts `.pks` de NPC y carteles, casillas disparadoras; 2.3
  editar, borrar e importar tiles 3D (autotiles de 47, Tiled 16 y RPG Maker A2); 2.5 cabecera del
  mapa 3D («Mapa…»: nombre, cartel, música, clima, tipo, encuentros, cámara, fondo).
  **2.4 (saltos de salientes, puentes y estructuras) en WIP sin verificar** (e06cffef).
- **Palabras clave**: warps en 3D, carteles en 3D, scripts en 3D, disparadores 3D, editar o importar
  tiles 3D, autotile de RPG Maker, cabecera del mapa 3D, saltos de salientes, puentes, estructuras.
- **Commits**: b676bfa4 (2.1), 13a68624 (2.5), 8f907bbc (2.2), bccc72ee (2.3), e06cffef (2.4 WIP).
- **Docs**: `docs/EDITOR_MAPAS_3D_TILES.md` §12. **Pruebas**: `test_warps_editor_3d`,
  `test_cabecera_3d`, `test_scripts_3d`, `test_tiles3d_editar`, `test_estructuras_3d` (la de 2.4).
- **Worktree**: `.claude/worktrees/agent-a133685124c9c2b9c`.
- **Al fusionar**: sin conflictos (`merge-tree` limpio el 24/11). Falta verificar 2.4 y la
  «prueba de fuego» (un mapa completo solo con el editor) antes de darla por validada.
