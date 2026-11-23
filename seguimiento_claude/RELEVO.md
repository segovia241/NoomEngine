# Relevo entre sesiones de Claude Code (22/11/2026, noche)

Léelo junto con `seguimiento_claude/README.md` al empezar.

## LO PRIMERO: trabajo de agentes sin fusionar (prompt 194)
El usuario pidió repartir el trabajo en agentes, cada uno en su rama y su worktree, y que cada parte se
pueda commitear y pushear por separado. Si dos ramas tocan lo mismo, se fusionan juntas, se prueba y se
sube. Estado:

| Rama | Qué | Estado |
|---|---|---|
| `claude-pokedex-rapida` | Pokédex: índice ligero, lista virtual (8 filas recicladas), iconos en hilo | **Fusionada y subida** (2253b624) |
| `claude-bordes-3d` | Bordes automáticos de la capa de terreno 3D (orilla, pie de acantilado, transiciones) | **Fusionada y subida** (cce5b65f) |
| `claude-captura` | Captura: fórmula de B2W2, sacudidas, mensajes, mote, equipo/PC, Pokédex | **SIN FUSIONAR**: estaba a medias cuando se acabó la sesión |
| `claude-perder-centro` | Perder → último Centro Pokémon, `setrespawn`, enfermera que cura, PC del Centro | **SIN FUSIONAR**: estaba a medias |

Cómo seguir con las dos que faltan:
1. Mira si llegaron a subir algo: `git log --oneline claude-captura -5` y `git log --oneline claude-perder-centro -5`
   (o `origin/…`). Si no hay commits nuevos, su trabajo sin commitear puede estar en sus worktrees:
   `.claude/worktrees/agent-af4a5f0b4c91a35ec` (captura) y `.claude/worktrees/agent-a538d01ecdd2f4977`
   (perder/centro). Mira `git -C <worktree> status` y `git -C <worktree> diff`, termínalo allí (o cópialo).
   Archivos que tenían cambiados:
   - captura: `addons/nova_battle/stage/ball_burst.gd`, `addons/nova_battle/stage/battle_stage_view.gd`,
     `addons/nova_rpg/game/battle_bag_bridge.gd`, `scripts/battle/battle_scene.gd`, `scenes/battle/battle_scene.tscn`,
     `scripts/ui/bag/bag_screen.gd`, `data/battle/ball_burst.json`, `docs/BAG.md`.
   - perder/centro: `addons/nova_rpg/game/player_data.gd`, `addons/nova_rpg/rpg_field_effects.gd`,
     `scripts/battle/battle_scene.gd`, `scripts/maps/map_test.gd`, `scenes/maps/pokecenter.tscn`,
     `data/tilesets/unova_pokecenter.tres`, `scripts/system/new_game_intro.gd`.
   **Las dos tocan `scripts/battle/battle_scene.gd`**: fusiónalas una detrás de otra y resuelve ese choque a mano.
2. Lo que pedían (lo detallado está en `docs/MVP.md`, Fase 1, puntos 1, 3 y 4, y en `docs/PENDIENTES.md`):
   - Captura: fórmula de pokebw2 (`btl_server_flow.c` / `btl_calc.c`) o, si no está, `Cmd_handleballthrow` de
     pokeemerald; sacudidas con `BallBurst`; «¡Ya está!»; mote con `NameInputScreen.open_pokemon`; al equipo o al
     PC; marcado en la Pokédex; resultado capturado para los scripts. Contra entrenadores no se captura. Va
     enganchada en `BattleBagBridge.catch_handler`.
   - Perder: dinero, mensaje, fundido, aparecer en el respawn y curar (`event_battle_lose.c`). La enfermera
     (`data/characters/bw2/nurse.tres`) cura, hace `setrespawn` y el jingle; hay NPC y PC en `pokecenter.tscn`.
3. Cada una necesita su prueba en `tests/` (con su sonda dentro de un proyecto creado desde la plantilla) y estar en
   `tests/run_all.sh`. Luego: fusionar en `claude-summary-bw2`, regenerar la plantilla
   (`godot --headless --editor --path . --script res://tools/battle/build_template.gd`), pasar SOLO sus pruebas
   (y `test_bag` / `test_battle_end`, que ya fallaban antes en algunas comprobaciones) y hacer push.
4. Después, sube los porcentajes en `INTEGRACIONES.md` (Captura, Perder, Centro Pokémon) y marca el prompt 194
   como `resuelto` en `HISTORIAL_PROMPTS.md`.

## Avisos importantes
- **Cambios del usuario sin commitear en el sandbox. NO los commitees ni los borres**: un NPC «tt» y una capa de
  terreno distinta en `_templates/project_base/scenes/maps3d/aspertia_city.tscn`, y
  `_templates/project_base/scenes/maps3d/mapa_nuevo_1.tscn` (no tiene JSON, así que no sale en la lista).
  Por ese NPC, `test_mapa3d_bw2` falla en «4 personajes» (cuenta 5); no es un error del código.
- **`_templates/nova_template.novatpl`**: se regenera con build_template, pero ahora incluiría los cambios del
  usuario. Antes de commitearlo, aparta esas dos escenas
  (`git stash push -u -- _templates/project_base/scenes/maps3d/aspertia_city.tscn _templates/project_base/scenes/maps3d/mapa_nuevo_1.tscn`),
  regenera, commitea el `.novatpl`, y vuelve a ponerlas con `git stash pop`. O pregunta al usuario.
- `git fetch` falla por una referencia rota (`refs/remotes/origin/claude-sistema-batalla`). Fusiona desde las ramas
  locales (los worktrees comparten repositorio). Para arreglarlo habría que borrar esa referencia: pregunta antes.
- Pruebas que ya fallaban antes: `test_battle_sequence`, `test_battle_end` (8), `test_bag` (Poké Ball / Poké Muñeco
  contra entrenador), `test_followers` (2), `test_mapa3d_bw2` (cierre con código 139).

## Hecho en esta sesión (prompts 192-194), todo subido a `claude-summary-bw2`
- Editor 3D: Bloquear / Liberar colisión; Recortar / Restaurar lo horneado en los trozos
  (`recorte_trozos_bw2.gd` en el juego es copia exacta de `nucleo/recorte_trozos_3d.gd`); personajes (NPC)
  editables y warps visibles (`Personajes3D`, `HerrEventos3D`, herramienta 5); mapas nuevos sin trozos
  (`NuevoMapa3D`, botón «Nuevo…»); bordes automáticos (rama de un agente).
- Pokédex rápida (rama de un agente): `data/pokedex/index.json` lo genera `tools/rpg/build_pokedex_index.py`.
- `docs/FALTA_FANGAME.md`: lista de lo que falta de pokebw2 y lo que le falta a Nova para no usar Godot, con el
  orden propuesto. Es la hoja de ruta para lo siguiente.
- Pruebas que pasan: test_terreno_editable_3d, test_editor_mapas_3d, test_personajes_3d, test_nuevo_mapa_3d,
  test_pokedex, test_warps3d_bw2.

## Siguiente después de lo de arriba
Según `docs/FALTA_FANGAME.md`: olvidar un movimiento, elegir el inicial, línea de visión de los entrenadores,
gimnasio y medallas, y después las pestañas de Nova para entrenadores, encuentros y tiendas, y el editor 2D (fase 3).
En el editor 3D faltan: editar warps y carteles, saltos de salientes y poner o cambiar trozos.

---

# Relevo anterior

Léelo junto con `seguimiento_claude/README.md` al empezar.

## Estado de git
- Rama: `claude-summary-bw2` (subida a origin). El último commit tiene la ficha del Pokémon de 4 páginas.
- El rediseño de la ficha (prompt 171) ya está commiteado y subido.

## Lo hecho en la última sesión (prompt 171, ya verificado)
Ficha del Pokémon (`docs/FICHA_POKEMON.md`):
- Lateral sin «POKéMON SUMMARY» ni pestañas con nombre.
- Paginador = cuadritos 1:1 (`summary_page_dots.gd`, uno solo en la pantalla, `%Paginador`).
- Columna del equipo a la izquierda: componente nuevo `scripts/ui/summary/summary_party_column.gd`
  + `scenes/ui/summary/summary_party_column.tscn` (6 casillas, icono de la especie recortado a la
  casilla, actual en cian, clic → `SummaryScreen.ir_a_pokemon`).
- Páginas re-repartidas a 572 × 320. Movimientos: casillas 2 × 2 arriba, detalle a lo ancho debajo
  (izquierda/derecha cambian de columna dentro de la página).
- Prueba actualizada: `tests/test_summary_screen.gd` + `tests/data/summary_screen_probe.gd.txt`. PASA.
  `tests/test_party_screen.gd` PASA.

## Cómo se trabaja la ficha
- Las escenas de `_templates/project_base/scenes/ui/summary/` las genera
  `tools/ui/build_summary_scenes.gd`: cambia la disposición ahí, no en los .tscn.
- Orden: `godot --headless --editor --path . --script res://tools/battle/build_template.gd` →
  `godot --headless --path . --script res://tools/ui/build_summary_scenes_runner.gd` → otra vez
  build_template → `godot --headless --path . res://tests/test_summary_screen.tscn`.
- Solo pruebas del sistema tocado (no `tests/run_all.sh` entero).

## Sesión del prompt 192-193 (22/11/2026)
- Editor 3D: Bloquear / Liberar colisión, Recortar / Restaurar lo horneado en los trozos (juego y editor,
  `recorte_trozos_bw2.gd` = copia de `nucleo/recorte_trozos_3d.gd`), personajes (NPC) editables y warps
  visibles (`Personajes3D`, `HerrEventos3D`, herramienta 5), mapas nuevos sin trozos (`NuevoMapa3D`, «Nuevo…»).
  Pruebas: test_terreno_editable_3d, test_personajes_3d, test_nuevo_mapa_3d, test_editor_mapas_3d (pasan).
- **Queda del prompt 187**: bordes automáticos en el 3D (orilla del agua `shore01`, base y borde de las
  montañas, transiciones entre materiales) y editar warps/carteles.
- Lista de lo que falta (pokebw2 y Nova sin Godot): `docs/FALTA_FANGAME.md`.

## Pendiente / avisos
- Pruebas que ya fallaban antes de los cambios de esta sesión (comprobado con la versión anterior):
  `test_battle_sequence` (se queda en «Elige un movimiento»), `test_battle_end` (8 comprobaciones),
  `test_bag` (Poké Ball / Poké Muñeco contra entrenador). `test_mapa3d_bw2`: la sonda pasa (PROBE OK)
  pero Godot se cae al salir (código 139), también sin las animaciones de patrón.
- Ficha (prompt 183): sin columna del equipo (contenido a 624 de ancho), Origen como la memoria del
  entrenador de B2W2 (con el carácter), sprite con sombra del combate y clic = grito, marcas en columna,
  objeto con icono de B2W2 (`graphics/items`, `extract_bw2.py objetos`). Pasan summary_screen y party_screen.
- `tests/test_bag.gd` falla en «Poké Ball contra un entrenador» y «Poké Muñeco: no en combate de
  entrenador» (el texto del mensaje al usar el objeto). No parece tener que ver con los iconos; sin investigar.
- Sprites de especie (prompt 175, sin commitear): los de la plantilla salen de B2W2
  (`tools/rpg/build_bw2_pokemon_sprites.py`, `docs/guia_claude/15_sprites_especies.md`). Pasan
  battle_stage, evolution, summary_screen, party_screen y new_game_intro.
- `tests/test_followers.gd` falla en 2 comprobaciones que no dependen de los sprites: límites de la cámara
  del mapa y `ActorPairSetMoveEnable(1)`. Sin confirmar si ya fallaban antes.
- Que el usuario revise el aspecto de la ficha (en INTEGRACIONES «Aspecto revisado por el usuario» — 0 %).
- Los iconos de especie son de 64 px y la columna de 56: se recortan (Charizard pierde puntas de alas).
- Las pruebas ya no usan `/tmp` (tmpfs en RAM): sus proyectos van a `~/.cache/nova_pruebas` (`NovaTemp.dir()`,
  ver CLAUDE.md). Esa carpeta se puede vaciar cuando no corra ninguna prueba.
- La plantilla trae solo 4 especies de B2W2 (charizard, lucario, eevee, pikachu; `SPECIES`); las demás salen como silueta. Otras: `extract_bw2.py pokemon --destino`.
