# Relevo entre sesiones de Claude Code (23/11/2026, madrugada)

Léelo junto con `seguimiento_claude/README.md` al empezar.

## Estado: todo fusionado en `claude-summary-bw2` (prompts 195-199)
- `claude-perder-centro` fusionada (76de7b41) y `claude-captura` fusionada (5959131f). No quedan ramas de
  agentes a medias. Los worktrees de `.claude/worktrees/agent-*` se pueden borrar (pregunta antes).
- El cierre con código 134 de test_capture era una lambda de `map_test.gd` guardada en un `static var` de
  NovaScript (`register_screen`): Godot 4.7 la libera dos veces al salir. **Registra siempre funciones
  estáticas** (`ShopScreen.open_for_script`, `StorageScreen.open_for_script`), nunca lambdas de escena.
- Captura como en B2W2: `BattleBagBridge.ball_error` (PC lleno, dos salvajes, rival fuera de la vista,
  `BTL_SETUP_FLAG_NO_BALLS`). Bandera para eventos: `no_balls` en la escena de combate o `FLAG_NO_BALLS`
  (setflag/clearflag). Contra entrenadores no se captura.
- Pruebas que pasan: test_capture, test_bag (ya sin sus 2 fallos antiguos), test_perder_centro,
  test_new_game_intro, test_town_travel. test_battle_end: 13 fallos, los mismos que antes de fusionar.
- El usuario probó a mano: perder en la hierba lleva al Centro Pokémon del mapa 2D.

## Lo siguiente
`docs/FALTA_FANGAME.md` (actualizado el 23/11): olvidar un movimiento al subir de nivel, elegir el inicial,
línea de visión de los entrenadores, gimnasio y medallas; después las pestañas de Nova para entrenadores,
encuentros y tiendas, y el editor 2D. Pendiente pequeño: la animación del entrenador que desvía la Ball.

## Avisos importantes
- **Cambios del usuario sin commitear en el sandbox (siguen así el 23/11). NO los commitees ni los borres**: un NPC «tt» y una capa de
  terreno distinta en `_templates/project_base/scenes/maps3d/aspertia_city.tscn`, y
  `_templates/project_base/scenes/maps3d/mapa_nuevo_1.tscn` (no tiene JSON, así que no sale en la lista).
  Por ese NPC, `test_mapa3d_bw2` falla en «4 personajes» (cuenta 5); no es un error del código.
- **`_templates/nova_template.novatpl`**: se regenera con build_template, pero ahora incluiría los cambios del
  usuario. Antes de commitearlo, aparta esas dos escenas
  (`git stash push -u -- _templates/project_base/scenes/maps3d/aspertia_city.tscn _templates/project_base/scenes/maps3d/mapa_nuevo_1.tscn`),
  regenera, commitea el `.novatpl`, y vuelve a ponerlas con `git stash pop`. O pregunta al usuario.
- `git fetch` falla por una referencia rota (`refs/remotes/origin/claude-sistema-batalla`). Fusiona desde las ramas
  locales (los worktrees comparten repositorio). Para arreglarlo habría que borrar esa referencia: pregunta antes.
- Pruebas que ya fallaban antes: `test_battle_sequence`, `test_battle_end` (13), `test_followers` (2),
  `test_mapa3d_bw2` (cierre con código 139: quizá otra lambda en un static var, como la del 134).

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
