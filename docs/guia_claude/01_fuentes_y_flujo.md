# Fuentes y flujo de trabajo

## Repositorios de origen (carpeta de arriba: `~/Documents/GitHub/`)

| Carpeta | Qué es | Qué se saca |
|---|---|---|
| `pokebw2/` | Descompilación de Pokémon Black 2 / White 2 (C + `res/` en JSON, PNG, WAV y texto) | **Lógica** (`src/ovNNN/*.c`), **datos** (`res/field/encounters/*.json`, …), **música y sonidos** (`res/sound/`), gráficos de UI, modelos y animaciones 3D |
| `pokeemerald/` | Descompilación de Emerald | Movimiento del jugador, comportamientos de tile (`MB_*`), hojas de personaje (bici, surf, **pesca**), efectos de campo («!») |
| `LA BASE DE SKY/` | Pokémon Essentials | **Gritos** (`Audio/SE/Cries`), sonidos de combate, PBS (Pokédex, objetos, experiencia) |
| `PokemonGodotPersonal-main/` | Proyecto Godot anterior del usuario | Hojas de mapa de los Pokémon (los sprites de combate ya salen de B2W2: `tools/rpg/build_bw2_pokemon_sprites.py`) |
| `pokemon-showdown/` | Simulador | Lógica de combate (ya portada en `addons/`), ids de especie (`basculinbluestriped`) |
| `PokeDestiny/` | Proyecto de Essentials | El `Outside` de pokeemerald (hierba alta) |
| PNG sueltos (`Outside.png`, `pokecenter.png`, `doors_b.png`) | Los dejó el usuario | Tilesets del pueblo, Centro y puertas |

`pokebw2` tiene su propio `CLAUDE.md` y `docs/`: es de solo lectura para NoomEngine, **no se
modifica**.

### Dónde mirar en pokebw2

| Busco… | Dónde |
|---|---|
| Lógica de un sistema | `grep -rn "NombreDeFuncion\|CONSTANTE" ../pokebw2/src` — los overlays de campo son `src/ov036` (encuentros, transiciones), `src/ov033` (pesca), `src/ov076` (clima)… |
| Qué música suena | `grep -rn "SEQ_BGM_" ../pokebw2/src/<overlay>` (p. ej. `enceff.c` elige `SEQ_BGM_VS_NORAPOKE` para el combate salvaje) |
| La música en sí | `res/sound/sequences/bgm/<nombre en minúscula sin SEQ_BGM_>/` (`sequence.s` + `data.json` con su banco) |
| Un efecto de sonido | `res/sound/sequences/se/<nombre>/` (`SEQ_SE_FLD_19` → `fld_19`) |
| Tablas de encuentros | `res/field/encounters/<zona>.json` (por estación, con variantes `black2`/`white2`) |
| Gráficos de UI | `res/graphics/<pantalla>/` (PNG indexados + paletas JASC `.pal` + pantallas `.nscr`) |
| Sprites de mapa | `res/field/actors/...` (`sprite.png` + `sprite.pal`) |
| Modelos/animaciones 3D | `res/field/effects/...` (`.glb` exportados con Apicula + `.nsbca`) |

## Dónde acaba cada cosa en NoomEngine

```
addons/nova_rpg/…                 código del motor RPG (va a cada proyecto dentro de la plantilla)
_templates/project_base/          contenido de un proyecto nuevo:
  audio/bgm/…  audio/sfx/…  audio/cries/
  data/music/*.tres               RpgMusicTrack (stream + loop_offset + title)
  data/encounters/*.tres          EncounterTable
  data/tilesets/*.tres            TileSets (con custom data "behavior" = MB_*)
  graphics/…                      sprites, UI, efectos
  scenes/maps/*.tscn              mapas (generados por tools/rpg/build_town_maps.gd)
  scripts/maps/map_test.gd        el mapa de prueba: conecta las señales del motor (combate, menú…)
_templates/nova_template.novatpl  TODO lo anterior empaquetado (Zstandard). Es lo que usa Nova.
tools/rpg/, tools/battle/         scripts que generan lo de _templates (Python puro + ffmpeg, o GDScript)
tests/                            pruebas headless
docs/                             documentación funcional en español
```

## Ciclo de trabajo

1. **Leer el C de pokebw2** de lo que se va a portar y anotar funciones/constantes.
2. **Script de extracción** en `tools/rpg/build_<algo>.py` con un docstring largo que diga *de
   dónde sale cada archivo y a dónde va* (ver `build_encounters.py` como modelo). Reutiliza los
   helpers:
   - `nds_sseq.render(snd, nombre, salida.ogg)` → música con bucle (devuelve `loop_offset`);
   - `nds_sequence.render(snd, nombre, salida.ogg)` → efecto de sonido;
   - `png_rgba.read_png_rgba / write_png_rgba` → PNG sin dependencias (ahora también paleta de 1/2/4 bits);
   - `nitro_screen.render`, `nitro_bca.read_bca`, `build_b2w2_hud.read_jasc / read_png_indexed`;
   - `build_bw2_pokemon_sprites.py` (sprites de combate e iconos de B2W2), `import_overworld_sprites.py` (hojas de mapa).
3. **Código del motor** en `addons/nova_rpg/<sistema>/` (`class_name`, comentarios con la función
   de pokebw2 que porta, `.gd.uid` incluido).
4. **Integración en la plantilla**: propiedades exportadas en `RpgMap`, señales que escucha
   `map_test.gd`; mapas retocados desde `tools/rpg/town_builder.gd` (no a mano).
5. **Regenerar la plantilla** y **probar**.
6. **Documentar** en `docs/<SISTEMA>.md` y enlazar desde `docs/RPG_BASE.md`.

## Comandos

```bash
cd ~/Documents/GitHub/NoomEngine

# Extraer recursos (Python 3 + ffmpeg en el PATH)
python3 tools/rpg/build_encounters.py            # tablas + música + sonidos + especies
python3 tools/rpg/build_encounters.py --no-species
python3 tools/rpg/build_seasons.py               # carteles y tilesets por estación (09_estaciones.md)

# Mapas (si cambia town_builder.gd: Ruta 1, pueblo, Centro)
godot --headless --editor --path . --script res://tools/rpg/build_town_maps.gd

# Regenerar la plantilla (OBLIGATORIO tras tocar addons/ o _templates/project_base/)
godot --headless --editor --path . --script res://tools/battle/build_template.gd

# Ver qué lleva la plantilla
godot --headless --path . --script res://tools/template_archive_tool.gd -- list encounters

# Una prueba
godot --headless --path . res://tests/test_wild_encounters.tscn 2>&1 | grep -E "FAIL|RESULTADO"
# Todas (largo; mejor en segundo plano)
tests/run_all.sh
```

Las pruebas crean un proyecto temporal con `NovaProjectManager.create_project` (es decir, desde el
`.novatpl`), así que **si no regeneras la plantilla, la prueba usa el código viejo**.

Las pruebas que necesitan ejecutarse *dentro* del proyecto generado escriben un script sonda
(`tests/data/<algo>_probe.gd.txt`) en el proyecto y lo lanzan con Godot ahí; es el patrón de
`test_wild_encounters.gd`.
