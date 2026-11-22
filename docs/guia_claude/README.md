# Guía para Claude Code: portar cosas de B2W2 (pokebw2) a NoomEngine

Esta carpeta explica **cómo se hizo** la integración de los encuentros salvajes de Black 2 / White 2
(commit `6fd0a808`, rama `claude-wild-encounters`) y, en general, cómo se sacan recursos (música,
sonidos, gráficos, datos) de los repositorios vecinos y se meten en la plantilla de proyecto de
Nova. Úsala como receta antes de tocar encuentros, música o cualquier otro port de B2W2.

| Archivo | Qué cuenta |
|---|---|
| [01_fuentes_y_flujo.md](01_fuentes_y_flujo.md) | Los repositorios de origen, dónde vive cada cosa, la plantilla `.novatpl`, cómo regenerarla y cómo probar |
| [02_audio_pokebw2.md](02_audio_pokebw2.md) | Cómo se convierte música (SSEQ) y efectos de sonido de la DS a `.ogg` con punto de bucle |
| [03_encuentros_salvajes.md](03_encuentros_salvajes.md) | El proceso completo de los encuentros salvajes, paso a paso, y recetas para modificarlos |
| [04_checklist_nuevo_port.md](04_checklist_nuevo_port.md) | Lista de comprobación para el próximo port desde pokebw2 |
| [05_scripting.md](05_scripting.md) | Los scripts `.pks` (Poryscript portado): cómo está hecho, dónde se engancha, cómo añadir comandos y mantener el compilador igual que Poryscript |
| [06_sprites_entrenadores.md](06_sprites_entrenadores.md) | Cómo se hornean los sprites de entrenador de B2W2 (MCSS) a fotogramas, la trampa de las unidades y la música de entrenadores |
| [07_eleccion_genero.md](07_eleccion_genero.md) | La elección de chico o chica de la presentación: el modelo 3D de B2W2 horneado a sprites y tabla por fotograma (`build_gender_select.py`), botones y toque |
| [08_pantalla_nombres.md](08_pantalla_nombres.md) | La pantalla de escribir nombres (overlay 280): de dónde sale cada gráfico, el truco de los bancos de paleta del cursor, la disposición de las dos pantallas en 640×360 y qué se portó del C |
| [09_estaciones.md](09_estaciones.md) | Las estaciones de B2W2: qué se portó de `season.c` y `event_season_banner.c` (30 fps), los carteles y cómo se sacan los tilesets por estación de las texturas 3D (y la trampa de los JSON de áreas) |
| [10_tilesets_emerald.md](10_tilesets_emerald.md) | El convertidor de tilesets y mapas de pokeemerald (`tools/emerald`): formato de pokeemerald, capas del GBA → capas de Nova, animaciones, puertas, trampas, tabla de comportamientos y el Pueblo Esmeralda |
| [11_eventos_mapa.md](11_eventos_mapa.md) | Los eventos de mapa (cinemáticas) de B2W2: comandos de cámara, globos, movimientos, música, fundidos y disparadores en pokebw2, los patrones que usan sus scripts y cómo se replican en `.pks` (con los eventos de ejemplo del Pueblo de prueba) |
| [12_presentacion_profesor.md](12_presentacion_profesor.md) | La escena del profesor de la nueva partida: los guiones de ov294 (`intro_script.c`, `intro_cmd.c`), sus tiempos, música y sonidos, el encadenado con ov162/ov280, y la secuencia de pasos de `NewGameIntro` que lo replica (`build_intro_sounds.py`) |
| [13_sprites_overworld.md](13_sprites_overworld.md) | Los sprites del mapa de B2W2 (personas, jugador, Pokémon): formato de pokebw2 (tira + juegos de animaciones), el orden de fotogramas de Nova y la tabla de conversión; los de la plantilla |
| [15_sprites_especies.md](15_sprites_especies.md) | Los sprites de combate e iconos de las especies desde pokebw2: archivos de cada especie y forma, horneado de MCSS a hojas de celdas iguales con línea de tiempo, el .json, formas → ids de Showdown y cómo lo anima `SpeciesSprites` |
| [14_tema_juego.md](14_tema_juego.md) | El tema del juego (`themes/juego.tres`, menú de depuración, tienda, guardar): el generador `build_game_theme.py`, la letra sin suavizado por código, `CanvasLayer` y otras trampas, y el fondo del PC que faltaba |

Para **probar jugando** sin salir de Nova está la pestaña **Jugar** (el juego entero dentro de la
ventana de Nova, con el sandbox si está activado): [`docs/JUGAR_EN_NOVA.md`](../JUGAR_EN_NOVA.md).
Si un addon nuevo necesita un autoload en los proyectos, va en `NovaProjectManager.ADDON_AUTOLOADS`
(como `NovaEmbed`).

La documentación funcional (qué hace el sistema, para el usuario) está en
[`docs/WILD_ENCOUNTERS.md`](../WILD_ENCOUNTERS.md). Esta carpeta es la de **proceso** (cómo se
construyó y cómo cambiarlo sin romper nada).

## Lo más importante en 6 líneas

1. **Nunca se edita a mano lo generado**: los `.tres`, `.ogg` y `.png` de
   `_templates/project_base/` salen de scripts en `tools/`. Cambia el script y vuelve a lanzarlo.
2. **Las fuentes están al lado** de NoomEngine: `../pokebw2`, `../pokeemerald`,
   `../LA BASE DE SKY` (Essentials), `../PokemonGodotPersonal-main`.
3. **La lógica se porta del C de pokebw2** (nombres de función y constantes citados en los
   comentarios), no se inventa.
4. **Tras cambiar `addons/` o `_templates/project_base/` hay que regenerar
   `_templates/nova_template.novatpl`**; si no, los proyectos nuevos no ven el cambio.
5. **Cada sistema tiene su prueba** en `tests/` que crea un proyecto nuevo desde la plantilla y lo
   ejercita; se añade a `tests/run_all.sh`.
6. **Todo (código, comentarios, docs, commits) va en español**, con el estilo de los existentes.
