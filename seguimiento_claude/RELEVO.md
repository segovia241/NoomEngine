# Relevo entre sesiones de Claude Code (22/11/2026)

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
