# NoomEngine (Nova)

**Al empezar cada sesión** lee `seguimiento_claude/README.md` (y `seguimiento_claude/RELEVO.md` si existe) y sigue sus reglas: apunta cada prompt
en `seguimiento_claude/HISTORIAL_PROMPTS.md` (fecha, hora y estado `pendiente` / `resuelto` /
`fallido`) y mantén al día el árbol de avance de `seguimiento_claude/INTEGRACIONES.md`.
**Antes de empezar una petición** mira `seguimiento_claude/RAMAS_PENDIENTES.md`: trabajo ya hecho en ramas
sin fusionar (visión de entrenadores, gimnasio y medallas, pestaña Datos, editor 3D fase 2). Si lo pedido
ya está en una, **avisa antes de programar nada** (qué rama, qué trae, cómo verificarlo) y pregunta si
fusionarla o rehacerlo. Solo se fusionan ramas validadas al 100 %.
Cuando se vaya a acabar el uso de la sesión, el usuario llama a `/relevo` (`.claude/skills/relevo/SKILL.md`),
que guarda el trabajo de los agentes y deja `RELEVO.md` listo para la siguiente sesión.

Antes de portar o modificar sistemas o recursos de Black 2 / White 2 (encuentros, música, sonidos,
gráficos, mapas), lee `docs/guia_claude/README.md`: explica de dónde sale cada recurso
(`../pokebw2`, `../pokeemerald`, `../LA BASE DE SKY`, `../PokemonGodotPersonal-main`), qué scripts
de `tools/` lo extraen y el orden para regenerar y probar.

Scripts de eventos (`.pks`, el lenguaje de Poryscript; `addons/nova_script`): uso en
`docs/SCRIPTING.md` y `docs/SCRIPTING_REFERENCIA.md`, proceso y cómo ampliarlo en `docs/guia_claude/05_scripting.md`. Eventos de mapa / cinemáticas
(cámara de evento, globos, disparadores de casillas) como en B2W2: `docs/guia_claude/11_eventos_mapa.md`.

Qué falta para un juego jugable (comparado con B2W2, por fases): `docs/MVP.md`.

Flags de las mecánicas de combate (Mega, Ultraexplosión, Z, Dinamax, Tera: 0 no, 1 normal con objeto
clave / zona Dinamax / Teraorbe con carga, 2 forzada; DEBUG > Combate y `VAR_MECANICA_*` en los .pks):
`MecanicasCombate` (`addons/nova_rpg/game/mecanicas_combate.gd`), `docs/BATTLE_MECHANICS.md`. Prueba:
`tests/test_mecanicas_combate.gd`. Pruebas más rápidas en paralelo con poca RAM: `tests/run_paralelo.sh`.

Extractor general de recursos de B2W2 a `extraido/bw2/` (PNG, OGG, JSON; no se versiona):
`tools/extract/extract_bw2.py` (`docs/EXTRACTOR_BW2.md`). De momento: sprites de entrenador animados y
su música, y los sprites del mapa (overworld) en el orden de Nova (`docs/guia_claude/13_sprites_overworld.md`;
los de la plantilla, en `graphics/characters/bw2/` y `data/characters/bw2/`).
Sprites de combate animados e iconos de las especies (y formas) de B2W2: categoría `pokemon` del
extractor (`tools/extract/bw2_pokemon.py`: MCSS horneado a hojas + `.json` con la línea de tiempo); los de la
plantilla, `tools/rpg/build_bw2_pokemon_sprites.py` (`docs/guia_claude/15_sprites_especies.md`). Iconos de los
objetos: categoría `objetos` (`tools/extract/bw2_items.py`; los de la plantilla en `graphics/items/`).

Mapas 3D de B2W2 recreados con sus recursos (modelos, texturas, props, terreno y cámara del campo;
Ciudad Hiún, su acceso a la Ruta 19 y la Ruta 19, DEBUG > Mapas 3D): `tools/rpg/build_bw2_mapa3d.py`,
`docs/MAPA_3D_BW2.md`. Prueba: `tests/test_mapa3d_bw2.gd`. Entrar y salir de interiores y accesos por
los warps de B2W2 (`Warps3DBW2`, transiciones `TransicionBW2`): prueba `tests/test_warps3d_bw2.gd`. Se editan en Nova (pestaña Mapas > casilla «Vista 3D»: colocar,
mover, girar y borrar props, pincel y goma para árboles y hierba, contacto con el suelo, importar .glb,
deshacer, probar; vegetación de B2W2 sacada de los trozos con `tools/rpg/build_bw2_naturaleza.py`): `docs/EDITOR_MAPAS_3D.md`
(`main/Tool/editor_mapas/tres_d/`): pincel de árboles y hierba, terreno editable (elevaciones,
acantilados, tipo de suelo). Pruebas: `tests/test_editor_mapas_3d.gd`, `tests/test_terreno_editable_3d.gd`.
Mapas 3D **por tiles como el 2D** (paleta de tiles 3D con autotile, alturas, colisión del tile, creador de tiles desde PNG,
sin trozos ni Blender; addon `addons/nova_tiles3d`, mismo código en editor y juego): `docs/EDITOR_MAPAS_3D_TILES.md`.
Prueba: `tests/test_tiles3d.gd`. Biblioteca de todos
los recursos de mapas de B2W2 por carpetas: `tools/rpg/extraer_bw2_mapas.py` (+ `bw2_biblioteca.py`).

Caja de mensajes de B2W2 (marcos, cola hacia quien habla, fuente, flecha, carteles; estilos
personalizables en `data/mensajes/`, `msgstyle` en los scripts): `docs/MENSAJES.md`,
`tools/rpg/build_bw2_mensajes.py`. Prueba: `tests/test_mensajes_bw2.gd`.

Lista del equipo de B2W2 (POKéMON en el menú del mapa: placas con sus estados, menú, cambiar de
posición, objetos; escenas personalizables con callbacks): `docs/EQUIPO.md`,
`tools/rpg/build_bw2_equipo.py`. Prueba: `tests/test_party_screen.gd`.

Ficha del Pokémon (Summary: cuatro páginas Información, Estadísticas, Movimientos y Origen con
los gráficos de la ficha de B2W2; un componente por escena en `scenes/ui/summary/`, callbacks de acciones
y de datos, perfil de juego): `docs/FICHA_POKEMON.md`, `tools/rpg/build_bw2_resumen.py`. Prueba:
`tests/test_summary_screen.gd`.

Cartel del nombre del lugar de B2W2 (dos bandas: escudo y nombre arriba, estación abajo; animación
fotograma a fotograma, interrupción, `place_display`): `docs/NOMBRE_LUGAR.md`, `tools/rpg/build_place_name.py`.
Prueba: `tests/test_nombre_lugar.gd`.

Tilesets y mapas de Pokémon Esmeralda (pokeemerald) a mapas de Nova: `tools/emerald/convert_emerald_tileset.py`
(`docs/CONVERTIR_EMERALD.md`; proceso, formato y trampas en `docs/guia_claude/10_tilesets_emerald.md`).

Presentación de nueva partida (la escena del profesor, secuencia de pasos editable en el inspector):
`docs/NEW_GAME_INTRO.md`; cómo es en B2W2 y qué se replicó: `docs/guia_claude/12_presentacion_profesor.md`.
Prueba: `tests/test_new_game_intro.gd`. Elegir el Pokémon inicial (la caja de B2W2, configurable en
`data/inicial/inicial.tres`, paso `IntroStepStarter` y comando `choosestarter`): `docs/ELEGIR_INICIAL.md`,
`tools/rpg/build_bw2_inicial.py`. Prueba: `tests/test_eleccion_inicial.gd`.

Jugar el juego dentro de la ventana de Nova (pestaña «Jugar», addon `addons/nova_embed`, transmisión
de fotogramas por TCP local): `docs/JUGAR_EN_NOVA.md` (uso, protocolo, cómo se esconde la ventana real,
limitaciones por plataforma y rendimiento). Prueba: `tests/test_play_tab.gd`.

Estilo de la app Nova (no del juego): tema global `themes/nova_theme.tres` generado por
`tools/ui/build_nova_theme.gd` desde la paleta de `main/components/nova_estilo.gd`, variantes
(`BotonPrimario`, `Titulo`, `PanelTarjeta`…) y componentes en `main/components/`; nada de `theme` por
nodo ni overrides de estilo sueltos. Uso, paleta y cómo añadir una pantalla: `docs/ESTILO_NOVA.md`.
Prueba: `tests/test_nova_theme.gd`; capturas: `tools/ui/capture_nova_ui.tscn`.
Tema del juego (menú de depuración F6, tienda, guardar; `themes/juego.tres` de la plantilla, lo genera
`tools/rpg/build_game_theme.py`): `docs/TEMA_JUEGO.md` (variantes, cómo cambiarlo en un fangame) y
`docs/guia_claude/14_tema_juego.md`. Prueba: `tests/test_game_theme.gd`.

Reglas básicas:
- Lo de `_templates/project_base/` que genera `tools/` (gráficos, sonidos, datos) se cambia en su
  script, no en el resultado. Las escenas y scripts de la plantilla se editan a mano o en el editor
  de Godot sobre el sandbox (pestaña Escenas > «Editar la plantilla en Godot»; `docs/SANDBOX.md`):
  al sincronizar vuelven a `_templates/project_base`.
- Tras tocar `addons/` o `_templates/project_base/`, regenera la plantilla:
  `godot --headless --editor --path . --script res://tools/battle/build_template.gd`.
- Cada sistema tiene su prueba en `tests/` (y en `tests/run_all.sh`).
- Los proyectos de usar y tirar de las pruebas y herramientas van en `NovaTemp.dir()`
  (`scripts/nova_temp.gd`): `~/.cache/nova_pruebas`, en disco, u otra con `NOVA_TEMP_DIR`. **Nunca en
  `/tmp` ni con `OS.get_temp_dir()`**: aquí `/tmp` es un tmpfs (RAM) y los proyectos que dejan las pruebas
  (40-50 MB cada uno) llenaban la memoria y el swap. `~/.cache/nova_pruebas` se puede vaciar cuando no
  corra ninguna prueba.
- Código, comentarios, docs y commits en español. `../pokebw2` es de solo lectura.
